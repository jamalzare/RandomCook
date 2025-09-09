//
//  AdsManager.swift
//  RandomCook
//
//  Created by Jamal on 9/9/25.
//

import GoogleMobileAds

@MainActor
enum AdsManager {
    static func start() {
        // v11: GADMobileAds.sharedInstance() → MobileAds.shared
        MobileAds.shared.start(completionHandler: nil)
    }
}
