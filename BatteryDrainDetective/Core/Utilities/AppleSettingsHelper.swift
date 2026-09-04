//
//  AppleSettingsHelper.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import UIKit

/// Utility to open system settings safely using supported URL schemes.
/// Third-party apps cannot inspect or automate Settings.app directly.
@MainActor
public enum AppleSettingsHelper {
    /// Opens the app's own settings page or system settings via public openSettingsURLString.
    public static func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString),
              UIApplication.shared.canOpenURL(url) else {
            return
        }
        UIApplication.shared.open(url)
    }

    /// Step-by-step human instructions for navigating to Apple's official battery statistics.
    public static let batterySettingsInstructions = [
        "1. Open the iPhone 'Settings' app.",
        "2. Scroll down and tap 'Battery'.",
        "3. Review Apple's official per-app battery breakdown and Last 24 Hours / Last 10 Days graphs.",
        "4. Tap 'Battery Health & Charging' to inspect Maximum Capacity and peak performance capability."
    ]

    /// Explicit explanation of what Apple does and doesn't allow third-party apps to access.
    public static let apiLimitationNotice = """
    Apple's security architecture strictly isolates iOS applications. Third-party apps are intentionally prevented from:
    • Reading other applications' individual power usage
    • Accessing internal system energy logs or private power assertions
    • Automating or screen-scraping the Settings app
    • Running persistent background processes indefinitely

    Battery Drain Detective works by transparently combining public device metrics (battery level changes, thermal state, power modes, network type) with your historical baseline and user-logged activities.
    """
}
