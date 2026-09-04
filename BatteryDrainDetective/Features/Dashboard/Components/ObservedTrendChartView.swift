//
//  ObservedTrendChartView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI
import Charts

public struct ObservedTrendChartView: View {
    public let observations: [BatteryObservation]
    public var height: CGFloat = 190

    @Environment(\.colorScheme) var colorScheme

    public init(observations: [BatteryObservation], height: CGFloat = 190) {
        self.observations = observations.sorted(by: { $0.timestamp < $1.timestamp })
        self.height = height
    }

    private var accessibilitySummary: String {
        guard let first = observations.first, let last = observations.last, observations.count >= 2 else {
            return "Battery trend chart with insufficient observations recorded."
        }
        let hours = max(0.1, last.timestamp.timeIntervalSince(first.timestamp) / 3600.0)
        let diff = first.batteryPercentage - last.batteryPercentage
        let direction = diff >= 0 ? "decreased by \(diff)%" : "increased by \(-diff)%"
        return "Observed battery trend: \(direction) from \(first.batteryPercentage)% to \(last.batteryPercentage)% over approximately \(String(format: "%.1f", hours)) hours. Observed by Battery Drain Detective."
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Observed Battery Trend")
                        .font(.headline)
                        .foregroundColor(.primary)

                    Text("Observed by Battery Drain Detective")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }

                Spacer()

                if let latest = observations.last {
                    Text(latest.formattedPercentage)
                        .font(.subheadline)
                        .fontWeight(.bold)
                        .foregroundColor(AppTheme.color(forLevel: latest.batteryLevel, isCharging: latest.isCharging))
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(Color(UIColor.tertiarySystemGroupedBackground))
                        .clipShape(Capsule())
                }
            }

            if observations.count < 2 {
                VStack(spacing: 8) {
                    Image(systemName: "chart.xyaxis.line")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("Collecting Observations...")
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                    Text("Keep app installed to build your personal battery trend.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background(Color(UIColor.tertiarySystemGroupedBackground).opacity(0.5))
                .clipShape(RoundedRectangle(cornerRadius: 12))
            } else {
                Chart {
                    ForEach(observations) { obs in
                        AreaMark(
                            x: .value("Time", obs.timestamp),
                            y: .value("Battery %", obs.batteryPercentage)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [
                                    AppTheme.batteryHealthy.opacity(0.35),
                                    AppTheme.batteryHealthy.opacity(0.0)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )

                        LineMark(
                            x: .value("Time", obs.timestamp),
                            y: .value("Battery %", obs.batteryPercentage)
                        )
                        .foregroundStyle(AppTheme.batteryHealthy)
                        .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))

                        PointMark(
                            x: .value("Time", obs.timestamp),
                            y: .value("Battery %", obs.batteryPercentage)
                        )
                        .foregroundStyle(obs.isCharging ? AppTheme.batteryCharging : AppTheme.batteryHealthy)
                        .symbolSize(30)
                    }
                }
                .chartYScale(domain: 0...100)
                .chartXAxis {
                    AxisMarks(values: .automatic(desiredCount: 4)) { value in
                        AxisGridLine()
                        AxisValueLabel(format: .dateTime.hour().minute())
                    }
                }
                .chartYAxis {
                    AxisMarks(values: [0, 25, 50, 75, 100]) { value in
                        AxisGridLine()
                        AxisValueLabel {
                            if let intVal = value.as(Int.self) {
                                Text("\(intVal)%")
                                    .font(.caption2)
                            }
                        }
                    }
                }
                .frame(height: height)
            }
        }
        .padding(AppTheme.cardPadding)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilitySummary)
    }
}
