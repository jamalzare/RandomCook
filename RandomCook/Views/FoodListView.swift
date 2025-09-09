//
//  FoodListView.swift
//  RandomCook
//
//  Created by Jamal on 9/9/25.
//

import Foundation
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
                            FoodCard(
                                id: food.id.uuidString,
                                name: food.name,
                                imageData: food.imageData,
                                onDelete: { onDelete(food) }
                            )
                        }
                    }
                    .padding(.horizontal)
                }
                .frame(height: height)
            }
        }
    }
}
