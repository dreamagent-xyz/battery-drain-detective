//
//  OnboardingModel.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI

public struct OnboardingPage: Identifiable {
    public let id = UUID()
    public let title: String
    public let subtitle: String
    public let iconName: String
    public let iconColor: Color
    public let bullets: [String]
}

public enum OnboardingData {
    public static let pages: [OnboardingPage] = [
        OnboardingPage(
            title: "Understand Your Battery",
            subtitle: "Track battery discharge trends and discover when your phone is depleting faster than expected.",
            iconName: "battery.100.bolt",
            iconColor: .green,
            bullets: [
                "Real-time battery percentage and charging state.",
                "Live device thermal state monitoring.",
                "Automatic detection of rapid discharge intervals."
            ]
        ),
        OnboardingPage(
            title: "Build Your Personal Baseline",
            subtitle: "Every iPhone user is different. The app learns your specific device's normal discharge rate.",
            iconName: "chart.line.uptrend.xyaxis",
            iconColor: .blue,
            bullets: [
                "Calculates typical discharge rate (% per hour).",
                "Compares current usage against your historical normal.",
                "Flags sudden shifts caused by apps, games, or cellular usage."
            ]
        ),
        OnboardingPage(
            title: "Privacy First",
            subtitle: "Your battery metrics and activity sessions are stored exclusively on your device.",
            iconName: "lock.shield.fill",
            iconColor: .purple,
            bullets: [
                "Zero analytics SDKs or remote tracking.",
                "No cloud accounts or personal information collected.",
                "Optional Face ID / Passcode protection for history."
            ]
        ),
        OnboardingPage(
            title: "No Fake Statistics",
            subtitle: "Honest diagnostics based strictly on public iOS APIs.",
            iconName: "checkmark.seal.fill",
            iconColor: .orange,
            bullets: [
                "iOS prevents third-party apps from reading per-app energy.",
                "We never fabricate numbers or pretend to know other apps' power.",
                "Transparent diagnostic heuristics with confidence indicators."
            ]
        )
    ]
}
