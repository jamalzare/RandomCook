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
