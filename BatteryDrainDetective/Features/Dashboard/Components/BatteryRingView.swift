//
//  BatteryRingView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI

public struct BatteryRingView: View {
    public let level: Float // 0.0 to 1.0
    public let batteryState: DeviceBatteryState
    public let isLowPowerMode: Bool
    public var ringSize: CGFloat = 170.0
    public var strokeWidth: CGFloat = 16.0

    @Environment(\.colorScheme) var colorScheme
    @Environment(\.accessibilityReduceMotion) var reduceMotion

    public init(
        level: Float,
        batteryState: DeviceBatteryState,
        isLowPowerMode: Bool,
        ringSize: CGFloat = 170.0,
        strokeWidth: CGFloat = 16.0
    ) {
        self.level = max(0.0, min(1.0, level))
        self.batteryState = batteryState
        self.isLowPowerMode = isLowPowerMode
        self.ringSize = ringSize
        self.strokeWidth = strokeWidth
    }

    private var percentage: Int {
        Int((level * 100).rounded())
    }

    private var ringColor: Color {
        if isLowPowerMode {
            return .yellow
        }
        return AppTheme.color(forLevel: level, isCharging: batteryState == .charging || batteryState == .full)
    }

    public var body: some View {
        ZStack {
            // Background track
            Circle()
                .stroke(
                    ringColor.opacity(colorScheme == .dark ? 0.2 : 0.15),
                    style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                )

            // Progress Arc
            Circle()
                .trim(from: 0.0, to: CGFloat(level))
                .stroke(
                    ringColor,
                    style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(reduceMotion ? nil : .spring(response: 0.6, dampingFraction: 0.7), value: level)

            // Inner Content
            VStack(spacing: 4) {
                if batteryState == .charging || batteryState == .full {
                    Image(systemName: "bolt.fill")
                        .font(.title3)
                        .foregroundColor(AppTheme.batteryCharging)
                        .transition(.scale.combined(with: .opacity))
                } else if isLowPowerMode {
                    Image(systemName: "bolt.badge.automatic.fill")
                        .font(.caption)
                        .foregroundColor(.yellow)
                }

                Text("\(percentage)%")
                    .font(.system(size: ringSize * 0.24, weight: .bold, design: .rounded))
                    .foregroundColor(.primary)

                Text(batteryState.displayName)
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.secondary)
            }
        }
        .frame(width: ringSize, height: ringSize)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Battery Level: \(percentage) percent, \(batteryState.displayName)\(isLowPowerMode ? ", Low Power Mode Enabled" : "")")
    }
}
