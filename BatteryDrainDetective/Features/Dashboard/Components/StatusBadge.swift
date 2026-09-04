//
//  StatusBadge.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI

public struct StatusBadge: View {
    public let text: String
    public let iconName: String?
    public let color: Color

    public init(text: String, iconName: String? = nil, color: Color = .blue) {
        self.text = text
        self.iconName = iconName
        self.color = color
    }

    public var body: some View {
        HStack(spacing: 4) {
            if let icon = iconName {
                Image(systemName: icon)
                    .font(.caption2)
            }
            Text(text)
                .font(.caption2)
                .fontWeight(.semibold)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.15))
        .foregroundColor(color)
        .clipShape(Capsule())
    }
}
