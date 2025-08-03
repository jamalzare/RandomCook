//
//  ContentView.swift
//  RandomCook
//
//  Created by Jamal on 8/2/25.
//

#Preview {
    ContentView()
        .modelContainer(for: Food.self, inMemory: false)
}

import SwiftUI
import SwiftData
import PhotosUI

struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Query private var foods: [Food]
    @EnvironmentObject var languageManager: LanguageManager
    
    @State private var newFoodName = ""
    @State private var selectedItem: PhotosPickerItem? = nil
    @State private var selectedImageData: Data? = nil
    @State private var selectedFood = "tap_to_get"
    @State private var isRolling = false
    @State private var rotationAngle: Double = 0
    
    var body: some View {
        ZStack {
            LinearGradient(colors: [.orange.opacity(0.4), .pink.opacity(0.5)],
                           startPoint: .topLeading,
                           endPoint: .bottomTrailing)
            .ignoresSafeArea()
            
            VStack(spacing: 20) {
                
                // --- Top Bar ---
                HStack {
                    Text(localized("app_title"))
                        .font(.title)
                        .bold()
                        .foregroundColor(.white)
                    
                    Spacer()
                    
                    Menu {
                        Button("🇺🇸 English") { changeLanguage("en") }
                        Button("🇮🇷 فارسی") { changeLanguage("fa") }
                    } label: {
                        Image(systemName: "globe")
                            .font(.title2)
                            .padding(10)
                            .background(Color.white.opacity(0.3))
                            .clipShape(Circle())
                    }
                }
                .padding(.horizontal)
                
                Spacer()
                
                // --- Roulette Wheel ---
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.3), lineWidth: 8)
                        .frame(width: 180, height: 180)
                        .rotationEffect(.degrees(rotationAngle))
                        .opacity(isRolling ? 1 : 0.3)
                        .animation(isRolling ? .linear(duration: 0.2).repeatForever(autoreverses: false) : .default, value: rotationAngle)
                    
                    Text(selectedFood)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .multilineTextAlignment(.center)
                        .foregroundColor(.black)
                        .padding()
                        .frame(width: 200)
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                        .shadow(radius: 5)
                }
                .frame(height: 200)
                
                // --- Suggest Food Button ---
                Button(action: startRollingEffect) {
                    Text(localized("suggest_food"))
                        .font(.title3)
                        .bold()
                        .padding()
                        .frame(width: 220)
                        .background(LinearGradient(colors: [.blue, .purple],
                                                   startPoint: .leading,
                                                   endPoint: .trailing))
                        .foregroundColor(.white)
                        .cornerRadius(15)
                        .shadow(radius: 5)
                }
                .disabled(isRolling || foods.isEmpty)
                
                Divider().padding(.vertical, 10)
                
                // --- Add New Food Section ---
                HStack(spacing: 10) {
                    TextField(localized("enter_food"), text: $newFoodName)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    PhotosPicker(selection: $selectedItem, matching: .images) {
                        Image(systemName: selectedImageData == nil ? "photo" : "checkmark.circle.fill")
                            .font(.title2)
                            .foregroundColor(selectedImageData == nil ? .blue : .green)
                    }
                    .onChange(of: selectedItem) { newItem in
                        if let newItem {
                            Task {
                                if let data = try? await newItem.loadTransferable(type: Data.self) {
                                    selectedImageData = data
                                }
                            }
                        }
                    }
                    
                    Button(action: addFood) {
                        Image(systemName: "plus.circle.fill")
                            .font(.title2)
                            .foregroundColor(.green)
                    }
                    .disabled(newFoodName.isEmpty)
                }
                .padding(.horizontal)
                
                // --- Horizontal Food List ---
                if foods.isEmpty {
                    Text(localized("no_foods"))
                        .foregroundColor(.gray)
                        .padding()
                } else {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 15) {
                            ForEach(foods) { food in
                                VStack(spacing: 10) {
                                    ZStack(alignment: .topTrailing) {
                                        if let data = food.imageData,
                                           let uiImage = UIImage(data: data) {
                                            Image(uiImage: uiImage)
                                                .resizable()
                                                .scaledToFill()
                                                .frame(width: 120, height: 120)
                                                .clipShape(RoundedRectangle(cornerRadius: 15))
                                        } else {
                                            Image(systemName: "fork.knife.circle.fill")
                                                .resizable()
                                                .scaledToFit()
                                                .frame(width: 120, height: 120)
//                                                .padding()
                                                .foregroundColor(.gray.opacity(0.6))
                                                .background(Color.gray.opacity(0.2))
                                                .clipShape(RoundedRectangle(cornerRadius: 15))
                                        }
                                        
                                        Button(action: {
                                            deleteFood(food)
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .font(.title2)
                                                .foregroundColor(.red)
                                                .background(Color.white.opacity(0.8))
                                                .clipShape(Circle())
                                        }
                                        .offset(x: 6, y: -6)
                                    }
                                    
                                    Text(food.name)
                                        .font(.headline)
                                        .foregroundColor(.primary)
                                        .lineLimit(1)
                                        .padding(.top, 2)
                                }
                                .frame(width: 120)
                                .padding()
                                .background(.ultraThinMaterial)
                                .cornerRadius(20)
                                .shadow(radius: 3)
                                .padding(.vertical, 5)
                            }
                        }
                        .padding(.horizontal)
                    }
                    .frame(height: 200)
                }
                
                Spacer()
            }
            .padding(.top)
            .onAppear {
                selectedFood = localized("tap_to_get")
                addDefaultFoodsIfNeeded()
            }
            .gesture(
                TapGesture()
                    .onEnded { _ in
                        UIApplication.shared.hideKeyboard()
                    }
            )
        }
    }
    
    // MARK: - Functions
    
    func localized(_ key: String) -> String {
        NSLocalizedString(key, tableName: "Localizable", bundle: .main, value: key, comment: "")
    }
    
    func changeLanguage(_ lang: String) {
        languageManager.selectedLanguage = lang
        selectedFood = localized("tap_to_get")
    }
    
    func startRollingEffect() {
        guard !foods.isEmpty else { return }
        selectedFood = localized("choosing")
        isRolling = true
        rotationAngle = 0
        
        withAnimation(.linear(duration: 0.2).repeatForever(autoreverses: false)) {
            rotationAngle += 360
        }
        
        var count = 0
        Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { timer in
            selectedFood = foods.randomElement()?.name ?? ""
            count += 1
            if count > 20 {
                timer.invalidate()
                stopRollingEffect()
            }
        }
    }
    
    func stopRollingEffect() {
        isRolling = false
        rotationAngle = 0
        if let food = foods.randomElement()?.name {
            selectedFood = String(format: localized("how_about"), food)
        } else {
            selectedFood = localized("tap_to_get")
        }
    }
    
    func addFood() {
        let newFood = Food(name: newFoodName, imageData: selectedImageData)
        context.insert(newFood)
        try? context.save()
        newFoodName = ""
        selectedImageData = nil
        selectedItem = nil
    }
    
    func deleteFood(_ food: Food) {
        context.delete(food)
        try? context.save()
    }
    
    func addDefaultFoodsIfNeeded() {
        let defaults = UserDefaults.standard
        if !defaults.bool(forKey: "hasInsertedDefaultFoods") {
            let defaultFoods = [
                Food(name: "پیتزا"),
                Food(name: "ساندویچ"),
                Food(name: "برگر"),
                Food(name: "سالاد")
            ]
            for food in defaultFoods {
                context.insert(food)
            }
            try? context.save()
            defaults.set(true, forKey: "hasInsertedDefaultFoods")
        }
    }
}

// MARK: - Hide Keyboard Extension
extension UIApplication {
    func hideKeyboard() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
