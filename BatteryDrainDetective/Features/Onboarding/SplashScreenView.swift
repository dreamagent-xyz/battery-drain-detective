//
//  SplashScreenView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Matches Design Specification (Section 1: Splash Screen).
//

import SwiftUI

public struct SplashScreenView: View {
    @State private var isSpinning = false
    @State private var pulseGlow = false

    public init() {}

    public var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                // Detective Hat + Battery Icon
                ZStack {
                    Circle()
                        .fill(AppTheme.surface1)
                        .frame(width: 120, height: 120)
                        .shadow(color: AppTheme.primaryGreen.opacity(pulseGlow ? 0.35 : 0.15), radius: 24, x: 0, y: 8)

                    // Battery outline & detective badge
                    VStack(spacing: 2) {
                        // Fedora/Detective Hat
                        Image(systemName: "hat.widebrim.fill")
                            .font(.system(size: 38))
                            .foregroundColor(AppTheme.primaryGreen)

                        // Battery with lightning
                        Image(systemName: "battery.100.bolt")
                            .font(.system(size: 32, weight: .bold))
                            .foregroundColor(AppTheme.accentGreen)
                    }
                }
                .scaleEffect(pulseGlow ? 1.05 : 1.0)
                .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: pulseGlow)

                // Title & Subtitle
                VStack(spacing: 8) {
                    Text("Battery Drain Detective")
                        .font(.system(size: 24, weight: .bold, design: .default))
                        .foregroundColor(AppTheme.textPrimary)

                    Text("Understand Your Battery")
                        .font(.system(size: 15, weight: .regular, design: .default))
                        .foregroundColor(AppTheme.textSecondary)
                }

                Spacer()

                // Green Loading Indicator
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: AppTheme.primaryGreen))
                    .scaleEffect(1.2)
                    .padding(.bottom, 48)
            }
        }
        .onAppear {
            pulseGlow = true
            isSpinning = true
        }
    }
}
