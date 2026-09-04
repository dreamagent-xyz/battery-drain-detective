//
//  ScoreCardView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI

public struct ScoreCardView: View {
    public let score: Int
    public let severity: DiagnosticSeverity
    public let confidence: DiagnosticConfidence
    public let whySummary: String
    public let onWhyTapped: () -> Void

    @Environment(\.colorScheme) var colorScheme

    public init(
        score: Int,
        severity: DiagnosticSeverity,
        confidence: DiagnosticConfidence,
        whySummary: String,
        onWhyTapped: @escaping () -> Void
    ) {
        self.score = score
        self.severity = severity
        self.confidence = confidence
        self.whySummary = whySummary
        self.onWhyTapped = onWhyTapped
    }

    private var scoreColor: Color {
        AppTheme.color(forScore: score)
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text("Battery Drain Detective Score")
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondary)

                        Text("(\(confidence.rawValue) Conf.)")
                            .font(.caption2)
                            .fontWeight(.medium)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(confidence.color.opacity(0.15))
                            .foregroundColor(confidence.color)
                            .clipShape(Capsule())
                    }

                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text("\(score)")
                            .font(.system(size: 38, weight: .bold, design: .rounded))
                            .foregroundColor(scoreColor)

                        Text("/ 100")
                            .font(.title3)
                            .foregroundColor(.secondary)

                        Text("— \(severity.rawValue)")
                            .font(.headline)
                            .foregroundColor(.primary)
                    }
                }

                Spacer()

                Image(systemName: severity.iconName)
                    .font(.title)
                    .foregroundColor(scoreColor)
                    .padding(10)
                    .background(scoreColor.opacity(0.15))
                    .clipShape(Circle())
            }

            Text(whySummary)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .lineLimit(2)

            Divider()

            Button(action: onWhyTapped) {
                HStack {
                    Text("View Full Diagnostic Analysis")
                        .font(.footnote)
                        .fontWeight(.semibold)
                    Spacer()
                    Image(systemName: "chevron.right")
                        .font(.caption2)
                }
                .foregroundColor(.accentColor)
            }
        }
        .padding(AppTheme.cardPadding)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius, style: .continuous))
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Battery Drain Detective Score: \(score) out of 100, \(severity.rawValue). \(whySummary)")
    }
}
