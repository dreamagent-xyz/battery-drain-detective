//
//  BatteryRingView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Design Spec: 120x120pt, 12pt Stroke, 34pt Bold Center Text.
//

import SwiftUI

public struct BatteryRingView: View {
    public let level: Float // 0.0 to 1.0
    public let batteryState: DeviceBatteryState
    public let isLowPowerMode: Bool
    public var ringSize: CGFloat = 120.0
    public var strokeWidth: CGFloat = 12.0

    @Environment(\.accessibilityReduceMotion) var reduceMotion

    public init(
        level: Float,
        batteryState: DeviceBatteryState,
        isLowPowerMode: Bool,
        ringSize: CGFloat = 120.0,
        strokeWidth: CGFloat = 12.0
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

    private var progressColor: Color {
        if isLowPowerMode {
            return AppTheme.warningOrange
        }
        if batteryState == .charging || batteryState == .full {
            return AppTheme.primaryGreen
        }
        return AppTheme.color(forLevel: level, isCharging: false)
    }

    private var statusText: String {
        if batteryState == .charging {
            return "Charging"
        } else if batteryState == .full {
            return "Fully Charged"
        } else if isLowPowerMode {
            return "Low Power"
        } else {
            return "Not Charging"
        }
    }

    public var body: some View {
        ZStack {
            // Background track (Surface 2 #1A1F2B)
            Circle()
                .stroke(
                    AppTheme.surface2,
                    style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                )

            // Progress Arc (Primary Green #49D87E)
            Circle()
                .trim(from: 0.0, to: CGFloat(level))
                .stroke(
                    progressColor,
                    style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(reduceMotion ? nil : .spring(response: 0.6, dampingFraction: 0.7), value: level)

            // Center Content
            VStack(spacing: 2) {
                Text("\(percentage)%")
                    .font(.system(size: 34, weight: .bold, design: .default))
                    .foregroundColor(AppTheme.textPrimary)
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)

                Text(statusText)
                    .font(.system(size: 11, weight: .regular, design: .default))
                    .foregroundColor(AppTheme.textSecondary)
                    .lineLimit(1)
            }
        }
        .frame(width: ringSize, height: ringSize)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Battery Level: \(percentage) percent, \(statusText)")
    }
}
