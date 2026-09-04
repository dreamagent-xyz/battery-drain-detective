//
//  MetricCardView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Design Spec: Height 94pt, Corner Radius 16pt, Title 13pt, Value 22pt Bold.
//

import SwiftUI

public struct MetricCardView: View {
    public let title: String
    public let value: String
    public let subtitle: String?
    public let iconName: String?
    public let badgeText: String?
    public let badgeColor: Color?

    public init(
        title: String,
        value: String,
        subtitle: String? = nil,
        iconName: String? = nil,
        badgeText: String? = nil,
        badgeColor: Color? = nil
    ) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.iconName = iconName
        self.badgeText = badgeText
        self.badgeColor = badgeColor
    }

    // Convenience initializer for backwards compatibility
    public init(
        title: String,
        value: String,
        subtitle: String? = nil,
        iconName: String,
        iconColor: Color
    ) {
        self.title = title
        self.value = value
        self.subtitle = subtitle
        self.iconName = iconName
        self.badgeText = nil
        self.badgeColor = iconColor
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Title
            Text(title)
                .font(.system(size: 13, weight: .regular, design: .default))
                .foregroundColor(AppTheme.textSecondary)
                .lineLimit(1)

            // Value
            Text(value)
                .font(.system(size: 22, weight: .bold, design: .default))
                .foregroundColor(AppTheme.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Spacer(minLength: 0)

            // Subtitle or Badge Row
            HStack(spacing: 4) {
                if let badge = badgeText {
                    StatusBadge(text: badge, iconName: iconName, color: badgeColor ?? AppTheme.primaryGreen)
                } else {
                    if let icon = iconName {
                        Image(systemName: icon)
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(badgeColor ?? AppTheme.primaryGreen)
                    }
                    if let sub = subtitle {
                        Text(sub)
                            .font(.system(size: 11, weight: .regular, design: .default))
                            .foregroundColor(AppTheme.textSecondary)
                            .lineLimit(1)
                    }
                }
            }
        }
        .padding(12)
        .frame(height: 94)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.surface1)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)\(subtitle != nil ? ", " + subtitle! : "")")
    }
}
