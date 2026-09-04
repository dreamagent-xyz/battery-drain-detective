//
//  ActivityLoggerView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI
import SwiftData

public struct ActivityLoggerView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var batteryService: BatteryMonitorService
    @EnvironmentObject private var thermalService: ThermalMonitorService

    @StateObject private var viewModel = ActivityViewModel()

    @Query(sort: \ActivitySession.startDate, order: .reverse)
    private var allActivities: [ActivitySession]

    @State private var showingStartModal = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Active Session Banner if running
                    if let active = viewModel.activeSession {
                        activeSessionBanner(active)
                    } else {
                        startNewSessionSection
                    }

                    // Activity History
                    historySection
                }
                .padding()
            }
            .background(AppTheme.screenBackground)
            .navigationTitle("Activity Logger")
            .onAppear {
                viewModel.checkForActiveSession(context: modelContext)
            }
            .sheet(isPresented: $showingStartModal) {
                startSessionSheet
            }
        }
    }

    private func activeSessionBanner(_ session: ActivitySession) -> some View {
        VStack(spacing: 14) {
            HStack(spacing: 12) {
                Image(systemName: session.activityType.iconName)
                    .font(.title)
                    .foregroundColor(session.activityType.color)
                    .padding(10)
                    .background(session.activityType.color.opacity(0.15))
                    .clipShape(Circle())

                VStack(alignment: .leading, spacing: 2) {
                    Text("ACTIVE WORKLOAD")
                        .font(.caption2)
                        .fontWeight(.heavy)
                        .foregroundColor(.secondary)
                    Text(session.activityType.rawValue)
                        .font(.title3)
                        .fontWeight(.bold)
                    Text("Started at \(session.startPercentage)% • \(AppFormatters.shortTimeFormatter.string(from: session.startDate))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()

                TimelineView(.periodic(from: .now, by: 1.0)) { _ in
                    Text(session.formattedDuration)
                        .font(.system(.headline, design: .monospaced))
                        .foregroundColor(.accentColor)
                }
            }

            Divider()

            Button(action: {
                viewModel.endCurrentSession(
                    context: modelContext,
                    batteryLevel: batteryService.batteryLevel,
                    thermalState: thermalService.thermalState
                )
            }) {
                HStack {
                    Spacer()
                    Image(systemName: "stop.fill")
                    Text("End Session")
                        .font(.headline)
                    Spacer()
                }
                .padding(14)
                .background(Color.red)
                .foregroundColor(.white)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
            }
        }
        .padding(AppTheme.cardPadding)
        .background(AppTheme.cardBackground)
        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
    }

    private var startNewSessionSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("RECORD ACTIVITY WORKLOAD")
                    .font(.caption2)
                    .fontWeight(.heavy)
                    .foregroundColor(.secondary)
                Text("Tap an activity to log when you start an intensive task.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 10) {
                ForEach(UserActivityType.allCases) { type in
                    Button(action: {
                        viewModel.selectedTypeForNewSession = type
                        showingStartModal = true
                    }) {
                        VStack(spacing: 8) {
                            Image(systemName: type.iconName)
                                .font(.title3)
                                .foregroundColor(type.color)
                            Text(type.rawValue)
                                .font(.caption2)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                                .multilineTextAlignment(.center)
                                .lineLimit(2)
                                .frame(height: 28)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .padding(.horizontal, 4)
                        .background(AppTheme.cardBackground)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var historySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("RECORDED SESSIONS")
                    .font(.caption2)
                    .fontWeight(.heavy)
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(allActivities.count) logged")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }

            if allActivities.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "figure.walk")
                        .font(.largeTitle)
                        .foregroundColor(.secondary)
                    Text("No Activity Sessions Recorded")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity)
                .padding(32)
                .background(AppTheme.cardBackground)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
            } else {
                ForEach(allActivities) { session in
                    ActivitySessionCard(session: session)
                }
            }
        }
    }

    private var startSessionSheet: some View {
        NavigationStack {
            VStack(spacing: 20) {
                HStack(spacing: 16) {
                    Image(systemName: viewModel.selectedTypeForNewSession.iconName)
                        .font(.largeTitle)
                        .foregroundColor(viewModel.selectedTypeForNewSession.color)
                        .padding()
                        .background(viewModel.selectedTypeForNewSession.color.opacity(0.15))
                        .clipShape(Circle())

                    VStack(alignment: .leading, spacing: 4) {
                        Text(viewModel.selectedTypeForNewSession.rawValue)
                            .font(.title2)
                            .fontWeight(.bold)
                        Text("Current Battery: \(batteryService.batteryPercentage)%")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                }

                TextField("Optional notes (e.g. game title or route)", text: $viewModel.sessionNote)
                    .textFieldStyle(.roundedBorder)

                Spacer()

                Button(action: {
                    viewModel.startSession(
                        type: viewModel.selectedTypeForNewSession,
                        context: modelContext,
                        batteryLevel: batteryService.batteryLevel,
                        thermalState: thermalService.thermalState,
                        note: viewModel.sessionNote.isEmpty ? nil : viewModel.sessionNote
                    )
                    viewModel.sessionNote = ""
                    showingStartModal = false
                }) {
                    HStack {
                        Spacer()
                        Text("Start Session Tracking")
                            .font(.headline)
                        Spacer()
                    }
                    .padding(14)
                    .background(viewModel.selectedTypeForNewSession.color)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                }
            }
            .padding()
            .navigationTitle("Start Activity")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Cancel") { showingStartModal = false }
                }
            }
        }
        .presentationDetents([.fraction(0.4)])
    }
}
