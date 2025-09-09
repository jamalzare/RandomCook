//
//  BackGradient.swift
//  RandomCook
//
//  Created by Jamal on 9/9/25.
//

import Foundation
import SwiftUI

struct BackGradient: View {
    var colors: [Color] = [.orange.opacity(0.4), .pink.opacity(0.5)]
    var start: UnitPoint = .topLeading
    var end: UnitPoint   = .bottomTrailing
    
    var body: some View {
        LinearGradient(colors: colors, startPoint: start, endPoint: end)
            .ignoresSafeArea()
            .contentShape(Rectangle())
            .onTapGesture {
                UIApplication.shared.hideKeyboard() // optional fallback
            }
    }
}
