//
//  InterstitialAd.swift
//  RandomCook
//
//  Created by Jamal on 9/9/25.
//

import Foundation
import UIKit
import GoogleMobileAds

@MainActor
final class InterstitialAdHelper: NSObject, FullScreenContentDelegate {
    private var ad: InterstitialAd?
    private let adUnitID: String

    init(adUnitID: String) {
        self.adUnitID = adUnitID
        super.init()
    }

    /// Load an interstitial ad.
    func load() {
        InterstitialAd.load(
            with: adUnitID,                 // v11 label
            request: Request(),           // v11 request type
            completionHandler: { [weak self] ad, error in
                guard let self else { return }
                if let error {
                    print("Interstitial load error: \(error.localizedDescription)")
                    return
                }
                self.ad = ad
                self.ad?.fullScreenContentDelegate = self
                print("Interstitial loaded")
            }
        )
    }

    /// Present the ad if ready; otherwise triggers a load for next time.
    func show() {
        guard let ad, let root = Self.rootVC() else {
            print("Interstitial not ready — reloading")
            load()
            return
        }
        ad.present(from: root)
    }

    // MARK: - FullScreenContentDelegate

    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        // Auto-preload the next ad
        load()
    }

    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("Interstitial failed to present: \(error.localizedDescription)")
        // Optionally try to load again
        load()
    }

    // MARK: - Helpers

    private static func rootVC() -> UIViewController? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })?
            .rootViewController
    }
}
