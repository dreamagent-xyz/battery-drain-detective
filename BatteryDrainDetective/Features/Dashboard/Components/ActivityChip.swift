//
//  ActivityChip.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Design Spec: Height 48pt, Padding 12pt, Corner Radius 24pt.
//

import SwiftUI

public struct ActivityChip: View {
    public let title: String
    public let iconName: String
    public let color: Color
    public var isSelected: Bool = false
    public var action: (() -> Void)? = nil

    public init(
        title: String,
        iconName: String,
        color: Color = AppTheme.primaryGreen,
        isSelected: Bool = false,
        action: (() -> Void)? = nil
    ) {
        self.title = title
        self.iconName = iconName
        self.color = color
        self.isSelected = isSelected
        self.action = action
    }

    public var body: some View {
        Button(action: { action?() }) {
            HStack(spacing: 8) {
                Image(systemName: iconName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(isSelected ? AppTheme.background : color)

                Text(title)
                    .font(.system(size: 14, weight: .semibold, design: .default))
                    .foregroundColor(isSelected ? AppTheme.background : AppTheme.textPrimary)
            }
            .padding(.horizontal, 16)
            .frame(height: 48)
            .background(isSelected ? color : AppTheme.surface2)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(isSelected ? color : Color.clear, lineWidth: 1.5)
            )
        }
        .buttonStyle(.plain)
    }
}
