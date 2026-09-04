//
//  DiagnosticCardView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI

public struct DiagnosticCardView: View {
    public let evaluation: DiagnosticEvaluation

    public init(evaluation: DiagnosticEvaluation) {
        self.evaluation = evaluation
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 8) {
                        StatusBadge(
                            text: evaluation.severity.rawValue,
                            iconName: evaluation.severity.iconName,
                            color: evaluation.severity.color
                        )

                        StatusBadge(
                            text: "\(evaluation.confidence.rawValue) Confidence",
                            iconName: "chart.bar.fill",
                            color: evaluation.confidence.color
                        )
                    }

                    Text(evaluation.headline)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                }

                Spacer()

                Text("\(evaluation.score)")
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(evaluation.severity.color)
            }

            Text(evaluation.summary)
                .font(.subheadline)
                .foregroundColor(.secondary)

            // Reasons Section ("Why?")
            VStack(alignment: .leading, spacing: 8) {
                Label("Observed Indicators", systemImage: "magnifyingglass")
                    .font(.footnote)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)

                ForEach(evaluation.reasons, id: \.self) { reason in
                    HStack(alignment: .top, spacing: 8) {
                        Circle()
                            .fill(evaluation.severity.color)
                            .frame(width: 6, height: 6)
                            .padding(.top, 6)

                        Text(reason)
                            .font(.caption)
                            .foregroundColor(.primary)
                    }
                }
            }
            .padding(12)
            .background(Color(UIColor.tertiarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // Actionable Recommendations Section ("What should I do?")
            VStack(alignment: .leading, spacing: 8) {
                Label("Recommended Next Steps", systemImage: "lightbulb.fill")
                    .font(.footnote)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)

                ForEach(evaluation.recommendations, id: \.self) { rec in
                    HStack(alignment: .top, spacing: 8) {
                        Image(systemName: "arrow.right.circle.fill")
                            .font(.caption)
                            .foregroundColor(.accentColor)
                            .padding(.top, 2)

                        Text(rec)
                            .font(.caption)
                            .foregroundColor(.primary)
                    }
                }
            }
            .padding(12)
            .background(Color(UIColor.tertiarySystemGroupedBackground))
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .padding(AppTheme.cardPadding)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous))
    }
}
