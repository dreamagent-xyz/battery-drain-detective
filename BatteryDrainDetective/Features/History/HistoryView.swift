//
//  HistoryView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI
import SwiftData

public struct HistoryView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var appLockService: AppLockService

    @Query(sort: \BatteryObservation.timestamp, order: .reverse)
    private var allObservations: [BatteryObservation]

    @Query(sort: \ActivitySession.startDate, order: .reverse)
    private var allActivities: [ActivitySession]

    @Query(sort: \ChargingSession.startDate, order: .reverse)
    private var allCharging: [ChargingSession]

    @StateObject private var viewModel = HistoryViewModel()
    @State private var showingExportActionSheet = false
    @State private var shareSheetItem: ShareActivityItem?

    public init() {}

    public var body: some View {
        NavigationStack {
            Group {
                if appLockService.isAppLockEnabled && !appLockService.isUnlocked {
                    lockedView
                } else {
                    contentView
                }
            }
            .navigationTitle("History Timeline")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Menu {
                        Button(action: exportCSV) {
                            Label("Export as CSV", systemImage: "doc.text")
                        }
                        Button(action: exportJSON) {
                            Label("Export as JSON", systemImage: "curlybraces")
                        }
                    } label: {
                        Image(systemName: "square.and.arrow.up")
                    }
                }
            }
            .sheet(item: $shareSheetItem) { item in
                ShareSheet(activityItems: [item.url])
            }
        }
    }

    private var lockedView: some View {
        VStack(spacing: 16) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 60))
                .foregroundColor(.accentColor)
            Text("History is Protected")
                .font(.title2)
                .fontWeight(.bold)
            Text("Authenticate to access stored battery observations.")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)

            Button("Unlock History") {
                Task {
                    _ = await appLockService.authenticate()
                }
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 8)
        }
        .padding()
    }

    private var contentView: some View {
        let filtered = viewModel.filteredObservations(from: allObservations)

        return VStack(spacing: 0) {
            // Filter Picker
            Picker("Time Filter", selection: $viewModel.selectedFilter) {
                ForEach(HistoryFilterRange.allCases) { range in
                    Text(range.rawValue).tag(range)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .padding(.vertical, 8)

            if filtered.isEmpty {
                VStack(spacing: 12) {
                    Spacer()
                    Image(systemName: "clock.badge.questionmark")
                        .font(.system(size: 48))
                        .foregroundColor(.secondary)
                    Text("No Observations for This Period")
                        .font(.headline)
                    Text("Observations will appear as the app runs and records snapshots.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Spacer()
                }
            } else {
                List {
                    Section {
                        ObservedTrendChartView(observations: filtered.reversed(), height: 160)
                            .listRowInsets(EdgeInsets())
                            .listRowBackground(Color.clear)
                    }

                    Section(header: Text("Observations (\(filtered.count))")) {
                        ForEach(filtered) { obs in
                            ObservationRowView(observation: obs)
                        }
                        .onDelete { indexSet in
                            viewModel.deleteObservations(at: indexSet, in: filtered, context: modelContext)
                        }
                    }
                }
                .listStyle(.insetGrouped)
            }
        }
        .background(AppTheme.screenBackground)
    }

    private func exportCSV() {
        do {
            let url = try ExportService.generateCSV(observations: allObservations)
            self.shareSheetItem = ShareActivityItem(url: url)
        } catch {
            print("CSV Export error: \(error)")
        }
    }

    private func exportJSON() {
        do {
            let url = try ExportService.generateJSON(
                observations: allObservations,
                activities: allActivities,
                charging: allCharging
            )
            self.shareSheetItem = ShareActivityItem(url: url)
        } catch {
            print("JSON Export error: \(error)")
        }
    }
}

public struct ShareActivityItem: Identifiable {
    public let id = UUID()
    public let url: URL
}

public struct ShareSheet: UIViewControllerRepresentable {
    public let activityItems: [Any]

    public func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    public func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
