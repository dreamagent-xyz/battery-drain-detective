//
//  SettingsView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Matches Design Specification (Section 8: Settings).
//

import SwiftUI
import SwiftData

public struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var appLockService: AppLockService

    @State private var showingBaselineResetAlert = false
    @State private var showingExportSheet = false
    @State private var unusualDrainAlerts = true
    @State private var diagnosticReminders = true
    @State private var lowDataReminders = false

    public init() {}

    public var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: AppTheme.spacing16) {
                    // Group 1: Appearance & Security
                    settingsGroup(title: "Preferences") {
                        NavigationLink(destination: AppearanceSettingsView()) {
                            settingsRow(icon: "moon.fill", title: "Appearance", subtitle: "Dark Mode / System", iconColor: AppTheme.infoBlue)
                        }

                        Toggle(isOn: $appLockService.isAppLockEnabled) {
                            HStack(spacing: 12) {
                                Image(systemName: "faceid")
                                    .font(.system(size: 18))
                                    .foregroundColor(AppTheme.primaryGreen)
                                    .frame(width: 24)

                                Text("App Lock (Face ID)")
                                    .font(.system(size: 15, weight: .medium))
                                    .foregroundColor(AppTheme.textPrimary)
                            }
                        }
                        .tint(AppTheme.primaryGreen)
                        .padding(.vertical, 4)
                        .onChange(of: appLockService.isAppLockEnabled) { _, newValue in
                            if newValue {
                                Task { _ = await appLockService.authenticate() }
                            }
                        }
                    }

                    // Group 2: Notifications
                    settingsGroup(title: "Notifications") {
                        Toggle("Unusual Drain Alerts", isOn: $unusualDrainAlerts)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(AppTheme.textPrimary)
                            .tint(AppTheme.primaryGreen)

                        Toggle("Diagnostic Reminders", isOn: $diagnosticReminders)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(AppTheme.textPrimary)
                            .tint(AppTheme.primaryGreen)

                        Toggle("Low Data Reminders", isOn: $lowDataReminders)
                            .font(.system(size: 15, weight: .medium))
                            .foregroundColor(AppTheme.textPrimary)
                            .tint(AppTheme.primaryGreen)
                    }

                    // Group 3: Data & Privacy
                    settingsGroup(title: "Data & Privacy") {
                        Button(action: { showingExportSheet = true }) {
                            settingsRow(icon: "square.and.arrow.up", title: "Data & Export", subtitle: "PDF, CSV, JSON", iconColor: AppTheme.primaryGreen)
                        }
                        .buttonStyle(.plain)

                        NavigationLink(destination: PrivacyCenterView()) {
                            settingsRow(icon: "hand.raised.fill", title: "Privacy Center", subtitle: "100% Local Storage", iconColor: AppTheme.primaryGreen)
                        }

                        NavigationLink(destination: DiagnosticsView()) {
                            settingsRow(icon: "stethoscope", title: "Diagnostics", subtitle: "Rules & Heuristics", iconColor: AppTheme.infoBlue)
                        }

                        Button(action: { showingBaselineResetAlert = true }) {
                            settingsRow(icon: "arrow.counterclockwise", title: "Reset Baseline", subtitle: "Recalibrate statistical average", iconColor: AppTheme.warningOrange)
                        }
                        .buttonStyle(.plain)
                    }

                    // Group 4: About
                    settingsGroup(title: "About") {
                        HStack {
                            Text("Version")
                                .font(.system(size: 15))
                                .foregroundColor(AppTheme.textPrimary)
                            Spacer()
                            Text("1.0.0 (Production)")
                                .font(.system(size: 14))
                                .foregroundColor(AppTheme.textSecondary)
                        }

                        HStack {
                            Text("License")
                                .font(.system(size: 15))
                                .foregroundColor(AppTheme.textPrimary)
                            Spacer()
                            Text("MIT Open Source")
                                .font(.system(size: 14))
                                .foregroundColor(AppTheme.textSecondary)
                        }

                        Link(destination: URL(string: "https://github.com/vikrant-project/battery-drain-detective")!) {
                            HStack {
                                Text("GitHub Repository")
                                    .font(.system(size: 15))
                                    .foregroundColor(AppTheme.primaryGreen)
                                Spacer()
                                Image(systemName: "arrow.up.right")
                                    .font(.system(size: 13))
                                    .foregroundColor(AppTheme.primaryGreen)
                            }
                        }
                    }
                }
                .padding(.horizontal, AppTheme.spacing16)
                .padding(.top, 4)
                .padding(.bottom, 24)
            }
            .background(AppTheme.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Settings")
                        .font(.system(size: 18, weight: .semibold, design: .default))
                        .foregroundColor(AppTheme.textPrimary)
                }
            }
            .sheet(isPresented: $showingExportSheet) {
                ExportDataView()
            }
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
                Text("This will clear calculated statistical variance and normal rates. A new personal baseline will build from new observations.")
            }
        }
    }

    private func settingsGroup<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(AppTheme.textSecondary)
                .padding(.leading, 4)

            VStack(spacing: 12) {
                content()
            }
            .padding(14)
            .background(AppTheme.surface1)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16))
        }
    }

    private func settingsRow(icon: String, title: String, subtitle: String?, iconColor: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(iconColor)
                .frame(width: 24)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(AppTheme.textPrimary)

                if let sub = subtitle {
                    Text(sub)
                        .font(.system(size: 12))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(AppTheme.textSecondary)
        }
        .padding(.vertical, 4)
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
}
