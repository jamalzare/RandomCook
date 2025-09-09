//
//  TopBar.swift
//  RandomCook
//
//  Created by Jamal on 9/9/25.
//

import Foundation
import SwiftUI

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
                Button("🇹🇷 Türkçe") { changeLanguage("tr") }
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
