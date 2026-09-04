//
//  SmallInfoCardView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Design Spec: Height 64pt, Corner Radius 16pt, Icon + Title + Subtitle.
//

import SwiftUI

public struct SmallInfoCardView: View {
    public let title: String
    public let subtitle: String
    public let iconName: String
    public let iconColor: Color

    public init(
        title: String,
        subtitle: String,
        iconName: String,
        iconColor: Color = AppTheme.primaryGreen
    ) {
        self.title = title
        self.subtitle = subtitle
        self.iconName = iconName
        self.iconColor = iconColor
    }

    public var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: AppTheme.radius12, style: .continuous)
                    .fill(iconColor.opacity(0.15))
                    .frame(width: 40, height: 40)

                Image(systemName: iconName)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(iconColor)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold, design: .default))
                    .foregroundColor(AppTheme.textPrimary)
                    .lineLimit(1)

                Text(subtitle)
                    .font(.system(size: 12, weight: .regular, design: .default))
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(1)
            }

            Spacer()
        }
        .padding(.horizontal, 12)
        .frame(height: 64)
        .background(AppTheme.surface1)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16, style: .continuous))
    }
}
