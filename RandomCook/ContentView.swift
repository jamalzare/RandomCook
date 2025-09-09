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

// MARK: - Content View
struct ContentView: View {
    @Environment(\.modelContext) private var context
    @Query private var foods: [Food]
    private var repo: FoodRepository { FoodRepository(context: context) }
    
    @State private var interstitial = InterstitialAdHelper(adUnitID: AdsIDs.interstitial)
    @State private var spinCount = 0
    
    var body: some View {
        ZStack {
            BackGradient()
            
            VStack(spacing: 20) {
                TopBar()
                Spacer()
                
                RouletteWheel(
                    dataSource: { foods.randomElement()?.name },
                    isEnabled: !foods.isEmpty
                )
                
                Divider().padding(.vertical, 10)
                
                
                AddFoodView { name, imageData in
                    repo.addFood(name: name, imageData: imageData)
                }
                
                FoodListView(
                    foods: foods,
                    onDelete: { food in
                        repo.deleteFood(food)
                    },
                    onSelect: { _ in }
                )
                
                Spacer(minLength: 8)
                BannerAdView(adUnitID: AdsIDs.banner)
                    .frame(height: 50)
            }
            .onAppear {
                repo.addDefaultFoodsIfNeeded()
                interstitial.load()
            }
            .task(id: foods.count) {
                for f in foods {
                    _ = ImageCache.shared.image(for: f.id.uuidString, data: f.imageData)
                }
            }
        }
    }
}

