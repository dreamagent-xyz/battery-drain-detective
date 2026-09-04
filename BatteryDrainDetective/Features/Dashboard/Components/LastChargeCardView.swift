//
//  LastChargeCardView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Design Spec: Height 80pt, Padding 16pt, Corner Radius 16pt, +39% Delta.
//

import SwiftUI

public struct LastChargeCardView: View {
    public let title: String
    public let timeSubtitle: String
    public let percentageGain: Int
    public var onTap: (() -> Void)? = nil

    public init(
        title: String = "Last Charge",
        timeSubtitle: String = "Today, 10:30 - 12:45",
        percentageGain: Int = 39,
        onTap: (() -> Void)? = nil
    ) {
        self.title = title
        self.timeSubtitle = timeSubtitle
        self.percentageGain = percentageGain
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: { onTap?() }) {
            HStack(spacing: 14) {
                // Green rounded icon container
                ZStack {
                    RoundedRectangle(cornerRadius: AppTheme.radius12, style: .continuous)
                        .fill(AppTheme.primaryGreen.opacity(0.18))
                        .frame(width: 44, height: 44)

                    Image(systemName: "bolt.batteryblock.fill")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(AppTheme.primaryGreen)
                }

                // Middle Text
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold, design: .default))
                        .foregroundColor(AppTheme.textPrimary)

                    Text(timeSubtitle)
                        .font(.system(size: 13, weight: .regular, design: .default))
                        .foregroundColor(AppTheme.textSecondary)
                }

                Spacer()

                // Right Delta %
                Text("+\(percentageGain)%")
                    .font(.system(size: 20, weight: .bold, design: .default))
                    .foregroundColor(AppTheme.primaryGreen)
            }
            .padding(.horizontal, AppTheme.spacing16)
            .frame(height: 80)
            .background(AppTheme.surface1)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}
