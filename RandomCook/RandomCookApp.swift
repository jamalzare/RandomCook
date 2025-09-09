//
//  RandomCookApp.swift
//  RandomCook
//
//  Created by Jamal on 8/2/25.
//
import SwiftUI
import SwiftData

@main
struct RandomCookApp: App {
    @StateObject var languageManager = LanguageManager()

    init() {
        // Set default language on first launch
//        if UserDefaults.standard.string(forKey: "selectedLanguage") == nil {
//            UserDefaults.standard.set("fa", forKey: "selectedLanguage")
//            Bundle.setLanguage("fa")
//        }
        UIView.appearance().overrideUserInterfaceStyle = .light
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(languageManager)
                .onAppear { AdsManager.start() }
        }
        .modelContainer(for: Food.self)
        
    }
}

