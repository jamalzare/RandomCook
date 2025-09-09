//
//  RouletteWheel.swift
//  RandomCook
//
//  Created by Jamal on 9/9/25.
//

import Foundation
import SwiftUI
import PhotosUI

struct RouletteWheel: View {
    let dataSource: () -> String?
    var isEnabled: Bool = true
    
    @State private var text: String = "tap_to_get".localized()
    @State private var isSpinning = false
    @State private var rotationAngle: Double = 0
    @State private var timer: Timer?
    
    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.3), lineWidth: 8)
                    .frame(width: 180, height: 180)
                    .rotationEffect(.degrees(rotationAngle))
                    .opacity(isSpinning ? 1 : 0.3)
                
                Text(text)
                    .font(.title2)
                    .fontWeight(.semibold)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.black)
                    .padding()
                    .frame(width: 220)
                    .background(.ultraThinMaterial)
                    .cornerRadius(12)
                    .shadow(radius: 5)
            }
            .frame(height: 200)
            
            Button(action: handleSuggestTap) {
                Text("suggest_food".localized())
                    .font(.title3)
                    .bold()
                    .padding()
                    .frame(width: 240)
                    .background(LinearGradient(colors: [.blue, .purple],
                                               startPoint: .leading,
                                               endPoint: .trailing))
                    .foregroundColor(.white)
                    .cornerRadius(15)
                    .shadow(radius: 5)
            }
            .disabled(isSpinning || !isEnabled)
            .opacity(isEnabled ? 1 : 0.6)
        }
        .onDisappear { cleanup() }
    }
    
    private func handleSuggestTap() {
        guard isEnabled, !isSpinning else { return }
        startSpin()
    }
    
    // MARK: Spin control
    private func startSpin() {
        text = "choosing".localized()
        isSpinning = true
        rotationAngle = 0
        
        withAnimation(.linear(duration: 0.2).repeatForever(autoreverses: false)) {
            rotationAngle += 360
        }
        
        var count = 0
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.15, repeats: true) { t in
            if let name = dataSource() { text = name }
            count += 1
            if count > 20 {
                t.invalidate()
                stopSpin(finalize: true)
            }
        }
    }
    
    private func stopSpin(finalize: Bool) {
        withAnimation(.none) { rotationAngle = 0 }
        isSpinning = false
        timer?.invalidate()
        
        if finalize, let name = dataSource() {
            let finalText = String(format: "how_about".localized(), name)
            text = finalText
        } else {
            text = "tap_to_get".localized()
        }
    }
    
    private func cleanup() {
        timer?.invalidate()
        timer = nil
        isSpinning = false
        rotationAngle = 0
    }
}
