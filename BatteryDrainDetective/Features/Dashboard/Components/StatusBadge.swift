//
//  StatusBadge.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Design Spec: Healthy, Warning, Critical, Info Status Badges.
//

import SwiftUI

public enum BadgeVariant {
    case healthy
    case warning
    case critical
    case info
    case custom(color: Color, icon: String?)

    public var color: Color {
        switch self {
        case .healthy: return AppTheme.accentGreen
        case .warning: return AppTheme.warningOrange
        case .critical: return AppTheme.dangerRed
        case .info: return AppTheme.infoBlue
        case .custom(let col, _): return col
        }
    }

    public var iconName: String? {
        switch self {
        case .healthy: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .critical: return "exclamationmark.circle.fill"
        case .info: return "info.circle.fill"
        case .custom(_, let ic): return ic
        }
    }
}

public struct StatusBadge: View {
    public let text: String
    public let iconName: String?
    public let color: Color

    public init(text: String, iconName: String? = nil, color: Color = AppTheme.primaryGreen) {
        self.text = text
        self.iconName = iconName
        self.color = color
    }

    public init(text: String, variant: BadgeVariant) {
        self.text = text
        self.iconName = variant.iconName
        self.color = variant.color
    }

    public var body: some View {
        HStack(spacing: 4) {
            if let icon = iconName {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .bold))
            } else {
                Circle()
                    .fill(color)
                    .frame(width: 6, height: 6)
            }
            Text(text)
                .font(.system(size: 11, weight: .semibold, design: .default))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.16))
        .foregroundColor(color)
        .clipShape(Capsule())
    }
}
