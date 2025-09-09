//
//  FoodCard.swift
//  RandomCook
//
//  Created by Jamal on 9/9/25.
//

import Foundation
import SwiftUI

struct FoodCard: View, Equatable {
    static func == (lhs: FoodCard, rhs: FoodCard) -> Bool {
        lhs.id == rhs.id && lhs.name == rhs.name && lhs.hasImage == rhs.hasImage
    }

    let id: String
    let name: String
    let imageData: Data?

    @State private var uiImage: UIImage?
    private var hasImage: Bool { imageData != nil }

    var body: some View {
        VStack(spacing: 10) {
            Group {
                if let uiImage {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "fork.knife.circle.fill")
                        .resizable()
                        .scaledToFit()
                        .foregroundColor(.gray.opacity(0.6))
                        .background(Color.gray.opacity(0.2))
                        .padding(12)
                }
            }
            .frame(width: 120, height: 120)
            .clipShape(RoundedRectangle(cornerRadius: 15))
            .transaction { $0.animation = nil } // no cross-fade

            Text(name)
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
        .onAppear {
            if uiImage == nil {
                uiImage = ImageCache.shared.image(for: id, data: imageData)
            }
        }
    }
}
