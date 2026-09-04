//
//  PrivacyCenterView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI
import SwiftData

public struct PrivacyCenterView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var observations: [BatteryObservation]
    @Query private var activities: [ActivitySession]
    @Query private var charging: [ChargingSession]
    @Query private var diagnostics: [DiagnosticResult]

    @State private var showingDeleteConfirmation = false
    @State private var dataDeletedAlert = false

    public init() {}

    public var body: some View {
        List {
            Section(header: Text("Privacy Commitment")) {
                VStack(alignment: .leading, spacing: 8) {
                    Label("100% Local Storage", systemImage: "internaldrive.fill")
                        .font(.headline)
                        .foregroundColor(.green)

                    Text("Battery Drain Detective operates entirely offline. No accounts, telemetry, tracking SDKs, or cloud synchronization exist in this application. Your device history never leaves your phone unless you explicitly use the Export feature.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 4)
            }

            Section(header: Text("Stored Data Inventory")) {
                dataRow(title: "Battery Snapshots", count: observations.count, icon: "battery.75")
                dataRow(title: "Activity Sessions", count: activities.count, icon: "gamecontroller")
                dataRow(title: "Charging History", count: charging.count, icon: "bolt.batteryblock")
                dataRow(title: "Diagnostic Reports", count: diagnostics.count, icon: "stethoscope")
            }

            Section(header: Text("Data Removal")) {
                Button(role: .destructive, action: { showingDeleteConfirmation = true }) {
                    Label("Delete All Data", systemImage: "trash.fill")
                        .foregroundColor(.red)
                }
            }
        }
        .navigationTitle("Privacy Center")
        .confirmationDialog(
            "Delete All Data?",
            isPresented: $showingDeleteConfirmation,
            titleVisibility: .visible
        ) {
            Button("Delete All History & Reset", role: .destructive) {
                deleteAllData()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will permanently remove all stored battery observations, activity sessions, charging logs, and personal baselines from this device.")
        }
        .alert("Data Cleared", isPresented: $dataDeletedAlert) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("All locally stored diagnostic data has been removed.")
        }
    }

    private func dataRow(title: String, count: Int, icon: String) -> some View {
        HStack {
            Label(title, systemImage: icon)
            Spacer()
            Text("\(count)")
                .foregroundColor(.secondary)
                .font(.callout)
        }
    }

    private func deleteAllData() {
        for item in observations { modelContext.delete(item) }
        for item in activities { modelContext.delete(item) }
        for item in charging { modelContext.delete(item) }
        for item in diagnostics { modelContext.delete(item) }

        // Fetch and remove baseline
        let baselineDescriptor = FetchDescriptor<PersonalBaseline>()
        if let baselines = try? modelContext.fetch(baselineDescriptor) {
            for b in baselines { modelContext.delete(b) }
        }

        try? modelContext.save()
        dataDeletedAlert = true
    }
}
