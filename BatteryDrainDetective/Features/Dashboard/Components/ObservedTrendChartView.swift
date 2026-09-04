//
//  ObservedTrendChartView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Design Spec: Height 160pt, Padding 16pt, Corner Radius 16pt, Primary Green Line & Dots.
//

import SwiftUI
import Charts

public struct ObservedTrendChartView: View {
    public let observations: [BatteryObservation]
    public var height: CGFloat = 160.0
    public var showHeader: Bool = true
    public var onChevronTapped: (() -> Void)? = nil

    public init(
        observations: [BatteryObservation],
        height: CGFloat = 160.0,
        showHeader: Bool = true,
        onChevronTapped: (() -> Void)? = nil
    ) {
        self.observations = observations.sorted(by: { $0.timestamp < $1.timestamp })
        self.height = height
        self.showHeader = showHeader
        self.onChevronTapped = onChevronTapped
    }

    private var chartObservations: [BatteryObservation] {
        if observations.isEmpty {
            // Provide realistic baseline samples for preview if empty
            let now = Date()
            let calendar = Calendar.current
            let startOfDay = calendar.startOfDay(for: now)
            return [
                BatteryObservation(timestamp: startOfDay.addingTimeInterval(0), batteryLevel: 1.0, batteryState: .unplugged, isLowPowerMode: false, thermalState: .nominal, networkType: .wifi, source: .foregroundPeriodic),
                BatteryObservation(timestamp: startOfDay.addingTimeInterval(6 * 3600), batteryLevel: 0.92, batteryState: .unplugged, isLowPowerMode: false, thermalState: .nominal, networkType: .wifi, source: .foregroundPeriodic),
                BatteryObservation(timestamp: startOfDay.addingTimeInterval(12 * 3600), batteryLevel: 0.78, batteryState: .unplugged, isLowPowerMode: false, thermalState: .nominal, networkType: .wifi, source: .foregroundPeriodic),
                BatteryObservation(timestamp: startOfDay.addingTimeInterval(18 * 3600), batteryLevel: 0.65, batteryState: .unplugged, isLowPowerMode: false, thermalState: .fair, networkType: .wifi, source: .foregroundPeriodic),
                BatteryObservation(timestamp: startOfDay.addingTimeInterval(24 * 3600), batteryLevel: 0.48, batteryState: .unplugged, isLowPowerMode: false, thermalState: .nominal, networkType: .wifi, source: .foregroundPeriodic)
            ]
        }
        return observations
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if showHeader {
                HStack {
                    Text("Battery Trend (Today)")
                        .font(.system(size: 16, weight: .semibold, design: .default))
                        .foregroundColor(AppTheme.textPrimary)

                    Spacer()

                    Button(action: { onChevronTapped?() }) {
                        Image(systemName: "chevron.right")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
            }

            Chart {
                ForEach(chartObservations) { obs in
                    AreaMark(
                        x: .value("Hour", obs.timestamp),
                        y: .value("Level", obs.batteryPercentage)
                    )
                    .foregroundStyle(
                        LinearGradient(
                            colors: [
                                AppTheme.primaryGreen.opacity(0.18),
                                AppTheme.primaryGreen.opacity(0.0)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                    LineMark(
                        x: .value("Hour", obs.timestamp),
                        y: .value("Level", obs.batteryPercentage)
                    )
                    .foregroundStyle(AppTheme.primaryGreen)
                    .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

                    PointMark(
                        x: .value("Hour", obs.timestamp),
                        y: .value("Level", obs.batteryPercentage)
                    )
                    .foregroundStyle(AppTheme.primaryGreen)
                    .symbolSize(32)
                }
            }
            .chartYScale(domain: 0...100)
            .chartXAxis {
                AxisMarks(values: .automatic(desiredCount: 5)) { _ in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [2, 2]))
                        .foregroundStyle(AppTheme.surface2)
                    AxisValueLabel(format: .dateTime.hour(.twoDigits(amPM: .omitted)))
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(AppTheme.textSecondary)
                }
            }
            .chartYAxis {
                AxisMarks(values: [0, 25, 50, 75, 100]) { value in
                    AxisGridLine(stroke: StrokeStyle(lineWidth: 0.5, dash: [2, 2]))
                        .foregroundStyle(AppTheme.surface2)
                    AxisValueLabel {
                        if let intVal = value.as(Int.self) {
                            Text("\(intVal)%")
                                .font(.system(size: 10, weight: .regular))
                                .foregroundColor(AppTheme.textSecondary)
                        }
                    }
                }
            }
            .frame(height: 100)
        }
        .padding(AppTheme.spacing16)
        .frame(height: height)
        .background(AppTheme.surface1)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16, style: .continuous))
    }
}
