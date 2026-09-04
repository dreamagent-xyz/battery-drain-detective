//
//  SettingsView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI
import SwiftData

public struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var appLockService: AppLockService

    @Query private var allObservations: [BatteryObservation]
    @Query private var allActivities: [ActivitySession]
    @Query private var allCharging: [ChargingSession]

    @State private var showingBaselineResetAlert = false
    @State private var shareSheetItem: ShareActivityItem?

    public init() {}

    public var body: some View {
        NavigationStack {
            Form {
                // Section 1: Security & App Lock
                Section(header: Text("Security")) {
                    Toggle(isOn: $appLockService.isAppLockEnabled) {
                        HStack {
                            Image(systemName: "faceid")
                                .foregroundColor(.accentColor)
                            Text("Lock Battery History")
                        }
                    }
                    .onChange(of: appLockService.isAppLockEnabled) { _, newValue in
                        if newValue {
                            Task {
                                _ = await appLockService.authenticate()
                            }
                        }
                    }
                }

                // Section 2: Preferences
                Section(header: Text("Preferences")) {
                    NavigationLink(destination: AppearanceSettingsView()) {
                        Label("Appearance", systemImage: "paintbrush.fill")
                    }

                    NavigationLink(destination: NotificationSettingsView()) {
                        Label("Notifications", systemImage: "bell.badge.fill")
                    }

                    NavigationLink(destination: AppleSettingsGuideView()) {
                        Label("Apple Battery Report Guide", systemImage: "apple.logo")
                    }
                }

                // Section 3: Data & Privacy
                Section(header: Text("Data & Privacy")) {
                    NavigationLink(destination: PrivacyCenterView()) {
                        Label("Privacy Center", systemImage: "hand.raised.fill")
                    }

                    Button(action: exportCSV) {
                        Label("Export Data as CSV", systemImage: "doc.text")
                    }

                    Button(action: exportJSON) {
                        Label("Export Data as JSON", systemImage: "curlybraces")
                    }

                    Button(role: .destructive, action: { showingBaselineResetAlert = true }) {
                        Label("Reset Personal Baseline", systemImage: "arrow.counterclockwise")
                            .foregroundColor(.orange)
                    }
                }

                // Section 4: About
                Section(header: Text("About Battery Drain Detective")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0 (Build 1)")
                            .foregroundColor(.secondary)
                    }

                    HStack {
                        Text("License")
                        Spacer()
                        Text("MIT Open Source")
                            .foregroundColor(.secondary)
                    }

                    Link(destination: URL(string: "https://github.com/opensource/battery-drain-detective")!) {
                        Label("GitHub Repository", systemImage: "link")
                    }
                }
            }
            .navigationTitle("Settings")
            .confirmationDialog(
                "Reset Personal Baseline?",
                isPresented: $showingBaselineResetAlert,
                titleVisibility: .visible
            ) {
                Button("Reset Baseline", role: .destructive) {
                    resetBaseline()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This resets the calculated statistical normal drain and charging rates. A new baseline will be compiled from subsequent observations.")
            }
            .sheet(item: $shareSheetItem) { item in
                ShareSheet(activityItems: [item.url])
            }
        }
    }

    private func resetBaseline() {
        let descriptor = FetchDescriptor<PersonalBaseline>()
        if let existing = try? modelContext.fetch(descriptor) {
            for b in existing {
                modelContext.delete(b)
            }
            try? modelContext.save()
        }
    }

    private func exportCSV() {
        if let url = try? ExportService.generateCSV(observations: allObservations) {
            self.shareSheetItem = ShareActivityItem(url: url)
        }
    }

    private func exportJSON() {
        if let url = try? ExportService.generateJSON(
            observations: allObservations,
            activities: allActivities,
            charging: allCharging
        ) {
            self.shareSheetItem = ShareActivityItem(url: url)
        }
    }
}
