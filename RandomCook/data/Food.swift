//
//  Item.swift
//  RandomCook
//
//  Created by Jamal on 8/2/25.
//

import Foundation
import SwiftData

@Model
final class Food: Identifiable {
    @Attribute(.unique) var id: UUID
    var name: String
    var imageData: Data?

    init(id: UUID = UUID(), name: String, imageData: Data? = nil) {
        self.id = id
        self.name = name
        self.imageData = imageData
    }
}
