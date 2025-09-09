//
//  Components.swift
//  RandomCook
//
//  Created by Jamal on 9/9/25.
//

import Foundation
import SwiftUI

extension String {
    func localized() -> String {
        NSLocalizedString(self, tableName: "Localizable", bundle: .main, value: self, comment: "")
    }
}

extension UIApplication {
    func hideKeyboard() {
        sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}

struct BackGradient: View {
    var colors: [Color] = [.orange.opacity(0.4), .pink.opacity(0.5)]
    var start: UnitPoint = .topLeading
    var end: UnitPoint   = .bottomTrailing

    var body: some View {
        LinearGradient(colors: colors, startPoint: start, endPoint: end)
            .ignoresSafeArea()
    }
}

struct TopBar: View {
    @EnvironmentObject var languageManager: LanguageManager
    var body: some View {
        HStack {
            Text("app_title".localized())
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
    }
    
    func changeLanguage(_ lang: String) {
        languageManager.selectedLanguage = lang
        //selectedFoodText = "tap_to_get".localized()
    }
}

struct RouletteWheel: View {
    let dataSource: () -> String?
    var isEnabled: Bool = true

    @State private var text: String = "tap_to_get".localized()
    @State private var isSpinning = false
    @State private var rotationAngle: Double = 0
    @State private var timer: Timer?

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.3), lineWidth: 8)
                    .frame(width: 180, height: 180)
                    .rotationEffect(.degrees(rotationAngle))
                    .opacity(isSpinning ? 1 : 0.3)

                Text(text)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.black)
                    .padding()
                    .frame(width: 220)
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                    .shadow(radius: 5)
            }
            .frame(height: 200)

            Button(action: handleSuggestTap) {
                Text("suggest_food".localized())
                    .font(.title3)
                    .bold()
                    .padding()
                    .frame(width: 240)
                    .background(LinearGradient(colors: [.blue, .purple],
                                               startPoint: .leading,
                                               endPoint: .trailing))
                    .foregroundColor(.white)
                    .cornerRadius(15)
                    .shadow(radius: 5)
            }
            .disabled(isSpinning || !isEnabled)
            .opacity(isEnabled ? 1 : 0.6)
        }
        .onDisappear { cleanup() }
    }

    private func handleSuggestTap() {
        guard isEnabled, !isSpinning else { return }
        startSpin()
    }

    // MARK: Spin control
    private func startSpin() {
        text = "choosing".localized()
        isSpinning = true
        rotationAngle = 0

        withAnimation(.linear(duration: 0.2).repeatForever(autoreverses: false)) {
            rotationAngle += 360
        }

        var count = 0
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { t in
            if let name = dataSource() { text = name }
            count += 1
            if count > 20 {
                t.invalidate()
                stopSpin(finalize: true)
            }
        }
    }

    private func stopSpin(finalize: Bool) {
        withAnimation(.none) { rotationAngle = 0 }
        isSpinning = false
        timer?.invalidate()

        if finalize, let name = dataSource() {
            let finalText = String(format: "how_about".localized(), name)
            text = finalText
        } else {
            text = "tap_to_get".localized()
        }
    }

    private func cleanup() {
        timer?.invalidate()
        timer = nil
        isSpinning = false
        rotationAngle = 0
    }
}

import PhotosUI

struct AddFoodView: View {
    @State private var name: String = ""
    @State private var selectedItem: PhotosPickerItem?
    @State private var selectedImageData: Data?

    /// Called when user taps the + button and the name is non-empty.
    let onAdd: (_ name: String, _ imageData: Data?) -> Void

    var body: some View {
        HStack(spacing: 10) {
            TextField("enter_food".localized(), text: $name)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .onSubmit(submitIfValid)

            PhotosPicker(selection: $selectedItem, matching: .images) {
                Image(systemName: selectedImageData == nil ? "photo" : "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundColor(selectedImageData == nil ? .blue : .green)
            }
            .onChange(of: selectedItem) { newItem in
                guard let newItem else { return }
                Task {
                    if let data = try? await newItem.loadTransferable(type: Data.self) {
                        // Optionally downscale/compress here before storing:
                        // selectedImageData = await downscaleIfNeeded(data)
                        selectedImageData = data
                    }
                }
            }

            Button(action: submitIfValid) {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundColor(.green)
            }
            .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(.horizontal)
    }

    private func submitIfValid() {
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        onAdd(trimmed, selectedImageData)
        // Reset internal state
        name = ""
        selectedImageData = nil
        selectedItem = nil
    }
}

import SwiftUI
import SwiftData

struct FoodListView: View {
    let foods: [Food]
    var onDelete: (Food) -> Void
    var onSelect: ((Food) -> Void)? = nil
    var height: CGFloat = 200

    var body: some View {
        Group {
            if foods.isEmpty {
                Text("no_foods".localized())
                    .foregroundColor(.gray)
                    .padding()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 15) {
                        ForEach(foods) { food in
                            ZStack(alignment: .topTrailing) {
                                Button {
                                    onSelect?(food)
                                } label: {
                                    FoodCard(
                                        id: food.id.uuidString,
                                        name: food.name,
                                        imageData: food.imageData
                                    )
                                }
                                .buttonStyle(.plain)
                                .transaction { $0.animation = nil }

                                Button {
                                    onDelete(food)
                                } label: {
                                    Image(systemName: "xmark.circle.fill")
                                        .font(.title2)
                                        .foregroundColor(.red)
                                        .background(Color.white.opacity(0.9))
                                        .clipShape(Circle())
                                }
                                .offset(x: 6, y: -6)
                            }
                        }
                    }
                    .padding(.horizontal)
                }
                .frame(height: height)
            }
        }
    }
}
