//
//  DataManager.swift
//  RandomCook
//
//  Created by Jamal on 9/9/25.
//

import Foundation
import SwiftUI
import SwiftData

final class ImageCache {
    static let shared = ImageCache()
    private let cache = NSCache<NSString, UIImage>()
    private init() {}

    func image(for id: String, data: Data?) -> UIImage? {
        let key = id as NSString
        if let hit = cache.object(forKey: key) { return hit }
        guard let data, let img = UIImage(data: data) else { return nil }
        cache.setObject(img, forKey: key)
        return img
    }

    func remove(for id: String) {
        cache.removeObject(forKey: id as NSString)
    }
}

import SwiftUI
import SwiftData

final class FoodRepository {
    private let context: ModelContext
    init(context: ModelContext) { self.context = context }

    func addFood(name: String, imageData: Data?) {
        var finalData: Data? = nil
        if let imageData {
            // Choose one:
            finalData = ImageResize.downscaleJPEG(imageData, maxDimension: 1024, quality: 0.8)
            // Or smaller with HEIC (iOS 11+):
            // finalData = ImageResize.downscaleHEIC(imageData, maxDimension: 1024, quality: 0.7)
        }

        let newFood = Food(name: name, imageData: finalData)
        context.insert(newFood)
        try? context.save()

        // Warm cache with compressed data
        _ = ImageCache.shared.image(for: newFood.id.uuidString, data: newFood.imageData)
    }

    func deleteFood(_ food: Food) {
        ImageCache.shared.remove(for: food.id.uuidString)
        context.delete(food)
        try? context.save()
    }

    func addDefaultFoodsIfNeeded() {
        let defaults = UserDefaults.standard
        if !defaults.bool(forKey: "hasInsertedDefaultFoods") {
            let defaultFoods = [
                Food(name: "pizza".localized()),
                Food(name: "sandwich".localized()),
                Food(name: "burger".localized()),
                Food(name: "salad".localized())
            ]
            for f in defaultFoods { context.insert(f) }
            try? context.save()
            defaults.set(true, forKey: "hasInsertedDefaultFoods")
        }
    }
}
