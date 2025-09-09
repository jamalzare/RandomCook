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

    var onDelete: (() -> Void)? = nil

    @State private var uiImage: UIImage?
    private var hasImage: Bool { imageData != nil }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 10) {
                Group {
                    if let uiImage {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 120, height: 120)
                            .clipped()
                    } else {
                        ZStack {
                            // same sized background
                            RoundedRectangle(cornerRadius: 15)
                                .fill(Color.gray.opacity(0.2))

                            Image(systemName: "fork.knife.circle.fill")
                                .resizable()
                                .scaledToFit()
                                .foregroundColor(.gray.opacity(0.6))
                                .frame(width: 60, height: 60)
                        }
                        .frame(width: 120, height: 120)
                    }
                }
                .clipShape(RoundedRectangle(cornerRadius: 15))
                .transaction { $0.animation = nil }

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

            // 🔹 Delete button (only if onDelete provided)
            if let onDelete {
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundColor(.red)
                        .background(Color.white.opacity(0.9))
                        .clipShape(Circle())
                }
                .offset(x: 6, y: -6)
            }
        }
        .padding(.top, 6)
    }
}
