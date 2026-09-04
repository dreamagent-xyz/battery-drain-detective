//
//  AppleSettingsGuideView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI

public struct AppleSettingsGuideView: View {
    public init() {}

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Apple's Battery Report")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("How to inspect official iOS battery accounting and per-app stats.")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }

                // Instructions Card
                VStack(alignment: .leading, spacing: 14) {
                    Label("Step-by-Step Guide", systemImage: "list.number")
                        .font(.headline)

                    ForEach(AppleSettingsHelper.batterySettingsInstructions, id: \.self) { step in
                        Text(step)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                    }
                }
                .padding(AppTheme.cardPadding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))

                // Action Button
                Button(action: { AppleSettingsHelper.openSystemSettings() }) {
                    HStack {
                        Spacer()
                        Label("Open iPhone Settings", systemImage: "gear")
                            .font(.headline)
                        Spacer()
                    }
                    .padding(14)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                }

                // API Limitation Notice
                VStack(alignment: .leading, spacing: 10) {
                    Label("Why Can't the App Show This Directly?", systemImage: "shield.lefthalf.filled")
                        .font(.headline)
                        .foregroundColor(.orange)

                    Text(AppleSettingsHelper.apiLimitationNotice)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(AppTheme.cardPadding)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
            }
            .padding()
        }
        .background(AppTheme.screenBackground)
        .navigationTitle("Apple Battery Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}
