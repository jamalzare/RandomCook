//
//  BannerAdView.swift
//  RandomCook
//
//  Created by Jamal on 9/9/25.
//

import SwiftUI
import GoogleMobileAds

struct BannerAdView: UIViewRepresentable {
    let adUnitID: String

    func makeUIView(context: Context) -> BannerView {
        // Build an anchored adaptive AdSize from the current screen width (v12 syntax)
        let width = Int(UIScreen.main.bounds.width)
        let adSize = currentOrientationAnchoredAdaptiveBanner(width: CGFloat(width))

        let banner = BannerView(adSize: adSize)
        banner.adUnitID = adUnitID
        banner.rootViewController = Self.rootVC()
        banner.delegate = context.coordinator
        banner.load(Request()) // v12 request type
        return banner
    }

    func updateUIView(_ uiView: BannerView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator() }
    final class Coordinator: NSObject, BannerViewDelegate {}

    private static func rootVC() -> UIViewController? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first(where: { $0.isKeyWindow })?
            .rootViewController
    }
}
