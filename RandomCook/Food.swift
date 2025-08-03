//
//  Item.swift
//  RandomCook
//
//  Created by Jamal on 8/2/25.
//

import Foundation
import SwiftData

import SwiftData
import SwiftUI

@Model
class Food: Identifiable {
    var id = UUID()
    var name: String
    var imageData: Data?   // To store the selected image

    init(name: String, imageData: Data? = nil) {
        self.name = name
        self.imageData = imageData
    }
}
