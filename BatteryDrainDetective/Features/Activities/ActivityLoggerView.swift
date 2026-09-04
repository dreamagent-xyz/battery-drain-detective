//
//  ActivityLoggerView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Matches Design Specification (Section 5: Activity Logger Details).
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

    // Activity items configuration matching the design
    struct ActivityItemConfig: Identifiable {
        let id = UUID()
        let type: UserActivityType
        let label: String
        let icon: String
        let color: Color
    }

    private let activityItems: [ActivityItemConfig] = [
        ActivityItemConfig(type: .gaming, label: "Gaming", icon: "gamecontroller.fill", color: AppTheme.primaryGreen),
        ActivityItemConfig(type: .videoStreaming, label: "Streaming", icon: "play.tv.fill", color: AppTheme.dangerRed),
        ActivityItemConfig(type: .navigationGPS, label: "Navigation", icon: "location.fill", color: AppTheme.infoBlue),
        ActivityItemConfig(type: .cameraRecording, label: "Camera", icon: "camera.fill", color: AppTheme.warningOrange),
        ActivityItemConfig(type: .personalHotspot, label: "Hotspot", icon: "personalhotspot", color: AppTheme.primaryGreen),
        ActivityItemConfig(type: .cellularHeavy, label: "Cellular Heavy", icon: "antenna.radiowaves.left.and.right", color: AppTheme.accentGreen),
        ActivityItemConfig(type: .bluetoothTransfer, label: "Bluetooth", icon: "wave.3.forward.circle.fill", color: AppTheme.infoBlue),
        ActivityItemConfig(type: .socialMedia, label: "Work", icon: "briefcase.fill", color: AppTheme.textPrimary)
    ]

    @State private var selectedActivityType: UserActivityType = .gaming
    @State private var showingActiveSheet = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.spacing20) {
                    // Header prompt
                    VStack(alignment: .leading, spacing: 4) {
                        Text("What are you doing?")
                            .font(.system(size: 18, weight: .semibold, design: .default))
                            .foregroundColor(AppTheme.textPrimary)

                        Text("Select your current activity to track its isolated battery impact.")
                            .font(.system(size: 13, weight: .regular, design: .default))
                            .foregroundColor(AppTheme.textSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 4)

                    // 3-Column Grid (Height 76pt, Icon 36pt, Spacing 18pt, Radius 16pt)
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 18),
                            GridItem(.flexible(), spacing: 18),
                            GridItem(.flexible(), spacing: 18)
                        ],
                        spacing: 18
                    ) {
                        ForEach(activityItems) { item in
                            activityTile(item: item)
                        }
                    }

                    // "Other" Full-Width Tile
                    otherTile

                    // Start Session / Stop Session Button (Height 56pt, Radius 16pt, 17pt Semibold)
                    actionButton
                        .padding(.top, 4)

                    // Recorded Sessions Section
                    recordedSessionsSection
                }
                .padding(.horizontal, AppTheme.spacing16)
                .padding(.bottom, 32)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Activity Logger")
                        .font(.system(size: 18, weight: .semibold, design: .default))
                        .foregroundColor(AppTheme.textPrimary)
                }
            }
            .onAppear {
                viewModel.checkForActiveSession(context: modelContext)
                if viewModel.activeSession != nil {
                    showingActiveSheet = true
                }
            }
            .sheet(isPresented: $showingActiveSheet) {
                if let active = viewModel.activeSession {
                    activeSessionSheet(active)
                }
            }
        }
    }

    // MARK: - Activity Grid Tile (Height 76pt, Icon 36pt, Corner 16pt)
    private func activityTile(item: ActivityItemConfig) -> some View {
        let isSelected = selectedActivityType == item.type
        return Button(action: {
            selectedActivityType = item.type
        }) {
            VStack(spacing: 6) {
                Image(systemName: item.icon)
                    .font(.system(size: 30, weight: .medium))
                    .foregroundColor(item.color)
                    .frame(height: 36)

                Text(item.label)
                    .font(.system(size: 11, weight: .medium, design: .default))
                    .foregroundColor(isSelected ? AppTheme.textPrimary : AppTheme.textSecondary)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 76)
            .background(AppTheme.surface2)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: AppTheme.radius16, style: .continuous)
                    .stroke(isSelected ? AppTheme.primaryGreen : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - "Other" Tile
    private var otherTile: some View {
        let isSelected = selectedActivityType == .other
        return Button(action: {
            selectedActivityType = .other
        }) {
            Text("Other")
                .font(.system(size: 14, weight: .medium, design: .default))
                .foregroundColor(isSelected ? AppTheme.textPrimary : AppTheme.textSecondary)
                .frame(maxWidth: .infinity)
                .frame(height: 48)
                .background(AppTheme.surface2)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: AppTheme.radius16, style: .continuous)
                        .stroke(isSelected ? AppTheme.primaryGreen : Color.clear, lineWidth: 2)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Start/Stop Action Button (Height 56pt, Radius 16pt, 17pt Semibold)
    private var actionButton: some View {
        Group {
            if let active = viewModel.activeSession {
                Button(action: {
                    viewModel.endCurrentSession(
                        context: modelContext,
                        batteryLevel: batteryService.batteryLevel,
                        thermalState: thermalService.thermalState
                    )
                    showingActiveSheet = false
                }) {
                    HStack(spacing: 8) {
                        Image(systemName: "stop.circle.fill")
                            .font(.system(size: 18, weight: .semibold))
                        Text("Stop Session (\(active.activityType.rawValue))")
                            .font(.system(size: 17, weight: .semibold, design: .default))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(AppTheme.dangerRed)
                    .foregroundColor(.white)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16, style: .continuous))
                }
            } else {
                Button(action: {
                    viewModel.startSession(
                        type: selectedActivityType,
                        context: modelContext,
                        batteryLevel: batteryService.batteryLevel,
                        thermalState: thermalService.thermalState,
                        note: nil
                    )
                    showingActiveSheet = true
                }) {
                    Text("Start Session")
                        .font(.system(size: 17, weight: .semibold, design: .default))
                        .foregroundColor(AppTheme.background)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(AppTheme.primaryGreen)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16, style: .continuous))
                }
            }
        }
    }

    // MARK: - Bottom Sheet (When Active - Radius 24pt, Padding 20pt)
    private func activeSessionSheet(_ session: ActivitySession) -> some View {
        VStack(spacing: 20) {
            Capsule()
                .fill(AppTheme.textSecondary.opacity(0.3))
                .frame(width: 36, height: 5)
                .padding(.top, 8)

            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 16)
                        .fill(session.activityType.color.opacity(0.18))
                        .frame(width: 54, height: 54)

                    Image(systemName: session.activityType.iconName)
                        .font(.system(size: 26, weight: .semibold))
                        .foregroundColor(session.activityType.color)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text("Tracking \(session.activityType.rawValue)")
                        .font(.system(size: 18, weight: .bold))
                        .foregroundColor(AppTheme.textPrimary)

                    Text("Started at \(session.startPercentage)% • \(batteryService.batteryPercentage)% Current")
                        .font(.system(size: 13, weight: .regular))
                        .foregroundColor(AppTheme.textSecondary)
                }
                Spacer()
            }

            // Live Timer & Delta
            HStack(spacing: 12) {
                VStack(spacing: 4) {
                    Text("ELAPSED DURATION")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(AppTheme.textSecondary)
                    TimelineView(.periodic(from: .now, by: 1.0)) { _ in
                        Text(session.formattedDuration)
                            .font(.system(size: 22, weight: .bold, design: .monospaced))
                            .foregroundColor(AppTheme.primaryGreen)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(14)
                .background(AppTheme.surface1)
                .clipShape(RoundedRectangle(cornerRadius: 16))

                VStack(spacing: 4) {
                    Text("BATTERY DELTA")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(AppTheme.textSecondary)
                    let drop = max(0, session.startPercentage - batteryService.batteryPercentage)
                    Text("-\(drop)%")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(drop > 5 ? AppTheme.warningOrange : AppTheme.primaryGreen)
                }
                .frame(maxWidth: .infinity)
                .padding(14)
                .background(AppTheme.surface1)
                .clipShape(RoundedRectangle(cornerRadius: 16))
            }

            Button(action: {
                viewModel.endCurrentSession(
                    context: modelContext,
                    batteryLevel: batteryService.batteryLevel,
                    thermalState: thermalService.thermalState
                )
                showingActiveSheet = false
            }) {
                Text("End Session")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 52)
                    .background(AppTheme.dangerRed)
                    .clipShape(RoundedRectangle(cornerRadius: 16))
            }
        }
        .padding(20)
        .background(AppTheme.surface2.ignoresSafeArea())
        .presentationDetents([.fraction(0.4)])
    }

    // MARK: - Recorded Sessions Section
    private var recordedSessionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("RECORDED SESSIONS")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(AppTheme.textSecondary)
                Spacer()
                Text("\(allActivities.count) logged")
                    .font(.system(size: 11, weight: .regular))
                    .foregroundColor(AppTheme.textSecondary)
            }
            .padding(.top, 12)

            if allActivities.isEmpty {
                VStack(spacing: 8) {
                    Image(systemName: "figure.walk")
                        .font(.system(size: 36))
                        .foregroundColor(AppTheme.textSecondary)
                    Text("No Activity Sessions Yet")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(AppTheme.textSecondary)
                }
                .frame(maxWidth: .infinity)
                .padding(28)
                .background(AppTheme.surface1)
                .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16))
            } else {
                ForEach(allActivities) { session in
                    ActivitySessionCard(session: session)
                }
            }
        }
    }
}
