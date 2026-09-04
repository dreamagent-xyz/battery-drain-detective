//
//  DesignSystem.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI

public enum AppTheme {
    // MARK: - Semantic Battery Colors
    public static let batteryHealthy = Color(red: 0.18, green: 0.80, blue: 0.44) // Emerald
    public static let batteryNormal = Color(red: 0.20, green: 0.68, blue: 0.75) // Teal
    public static let batteryWarning = Color(red: 0.95, green: 0.70, blue: 0.15) // Warm Amber
    public static let batteryCritical = Color(red: 0.92, green: 0.30, blue: 0.24) // Soft Coral
    public static let batteryCharging = Color(red: 0.11, green: 0.63, blue: 0.95) // Electric Cyan

    // MARK: - Surfaces & Backgrounds
    public static let cardBackground = Color(UIColor.secondarySystemGroupedBackground)
    public static let elevatedCardBackground = Color(UIColor.tertiarySystemGroupedBackground)
    public static let screenBackground = Color(UIColor.systemGroupedBackground)

    // MARK: - Shadows & Corners
    public static let cornerRadius: CGFloat = 16.0
    public static let smallCornerRadius: CGFloat = 10.0
    public static let cardPadding: CGFloat = 16.0

    public static func color(forLevel level: Float, isCharging: Bool) -> Color {
        if isCharging {
            return batteryCharging
        }
        if level <= 0.20 {
            return batteryCritical
        } else if level <= 0.45 {
            return batteryWarning
        } else {
            return batteryHealthy
        }
    }

    public static func color(forScore score: Int) -> Color {
        if score >= 80 {
            return batteryHealthy
        } else if score >= 60 {
            return batteryNormal
        } else if score >= 40 {
            return batteryWarning
        } else {
            return batteryCritical
        }
    }
}

// MARK: - View Modifiers

public struct CardModifier: ViewModifier {
    @Environment(\.colorScheme) var colorScheme

    public func body(content: Content) -> some View {
        content
            .padding(AppTheme.cardPadding)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous))
            .shadow(
                color: colorScheme == .dark ? Color.black.opacity(0.3) : Color.black.opacity(0.04),
                radius: 8,
                x: 0,
                y: 3
            )
    }
}

public extension View {
    func appCardStyle() -> some View {
        modifier(CardModifier())
    }
}
