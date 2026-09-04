//
//  DesignSystem.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Design System matching visual specification.
//

import SwiftUI

public enum AppTheme {
    // MARK: - Exact Colors from Visual Specification
    public static let primaryGreen = Color(hex: 0x49D87E)     // #49D87E
    public static let accentGreen = Color(hex: 0x22C55E)      // #22C55E
    public static let warningOrange = Color(hex: 0xF59E0B)    // #F59E0B
    public static let dangerRed = Color(hex: 0xEF4444)        // #EF4444
    public static let infoBlue = Color(hex: 0x3B82F6)         // #3B82F6

    public static let background = Color(hex: 0x0B0F14)       // #0B0F14
    public static let surface1 = Color(hex: 0x11161D)         // #11161D
    public static let surface2 = Color(hex: 0x1A1F2B)         // #1A1F2B

    public static let textPrimary = Color(hex: 0xE6E7EF)      // #E6E7EF
    public static let textSecondary = Color(hex: 0x9AA4B2)    // #9AA4B2

    // MARK: - Semantic Battery Aliases
    public static let batteryHealthy = primaryGreen
    public static let batteryNormal = accentGreen
    public static let batteryWarning = warningOrange
    public static let batteryCritical = dangerRed
    public static let batteryCharging = primaryGreen

    // Dynamic surfaces (supports both Dark default & Light)
    public static let cardBackground = surface1
    public static let elevatedCardBackground = surface2
    public static let screenBackground = background

    // MARK: - Spacing System (pt)
    public static let spacing4: CGFloat = 4.0
    public static let spacing8: CGFloat = 8.0
    public static let spacing12: CGFloat = 12.0
    public static let spacing16: CGFloat = 16.0
    public static let spacing20: CGFloat = 20.0
    public static let spacing24: CGFloat = 24.0
    public static let spacing32: CGFloat = 32.0
    public static let spacing40: CGFloat = 40.0

    // MARK: - Corner Radii (pt)
    public static let radius8: CGFloat = 8.0
    public static let radius12: CGFloat = 12.0
    public static let radius16: CGFloat = 16.0
    public static let radius20: CGFloat = 20.0
    public static let radius24: CGFloat = 24.0
    public static let cornerRadius: CGFloat = radius16
    public static let cardPadding: CGFloat = spacing16

    // MARK: - Semantic Color Helpers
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

// MARK: - Color Hex Initializer
public extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        let red = Double((hex >> 16) & 0xff) / 255.0
        let green = Double((hex >> 8) & 0xff) / 255.0
        let blue = Double(hex & 0xff) / 255.0
        self.init(.sRGB, red: red, green: green, blue: blue, opacity: alpha)
    }
}

// MARK: - Typography Extensions
public extension Font {
    static let displayLarge = Font.system(size: 34, weight: .bold, design: .default)
    static let title1Bold = Font.system(size: 28, weight: .bold, design: .default)
    static let title2Semibold = Font.system(size: 22, weight: .semibold, design: .default)
    static let headlineSemibold = Font.system(size: 17, weight: .semibold, design: .default)
    static let bodyRegular = Font.system(size: 16, weight: .regular, design: .default)
    static let calloutRegular = Font.system(size: 15, weight: .regular, design: .default)
    static let caption1Regular = Font.system(size: 13, weight: .regular, design: .default)
    static let caption2Regular = Font.system(size: 11, weight: .regular, design: .default)
}

// MARK: - Shadows
public struct AppShadows {
    public static func small<V: View>(_ view: V) -> some View {
        view.shadow(color: Color.black.opacity(0.10), radius: 6, x: 0, y: 2)
    }

    public static func medium<V: View>(_ view: V) -> some View {
        view.shadow(color: Color.black.opacity(0.20), radius: 16, x: 0, y: 8)
    }

    public static func large<V: View>(_ view: V) -> some View {
        view.shadow(color: Color.black.opacity(0.30), radius: 24, x: 0, y: 16)
    }
}

// MARK: - View Modifiers
public struct CardModifier: ViewModifier {
    public var cornerRadius: CGFloat = AppTheme.radius16
    public var padding: CGFloat = AppTheme.spacing16
    public var surfaceColor: Color = AppTheme.surface1

    public func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(surfaceColor)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
    }
}

public extension View {
    func appCardStyle(
        cornerRadius: CGFloat = AppTheme.radius16,
        padding: CGFloat = AppTheme.spacing16,
        surfaceColor: Color = AppTheme.surface1
    ) -> some View {
        modifier(CardModifier(cornerRadius: cornerRadius, padding: padding, surfaceColor: surfaceColor))
    }
}
