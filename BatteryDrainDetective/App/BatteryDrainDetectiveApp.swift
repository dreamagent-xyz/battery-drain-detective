//
//  BatteryDrainDetectiveApp.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI
import SwiftData

@main
struct BatteryDrainDetectiveApp: App {
    @Environment(\.scenePhase) private var scenePhase

    @StateObject private var appState = AppState()
    @StateObject private var batteryService = BatteryMonitorService()
    @StateObject private var thermalService = ThermalMonitorService()
    @StateObject private var powerModeService = LowPowerModeMonitorService()
    @StateObject private var networkService = NetworkMonitorService()
    @StateObject private var appLockService = AppLockService.shared

    @AppStorage("appAppearanceMode") private var appearanceMode: String = AppAppearanceMode.system.rawValue

    private let modelContainer: ModelContainer

    init() {
        let container = AppDataStore.createProductionContainer()
        self.modelContainer = container
        // Register background tasks early in lifecycle
        BackgroundObservationService.shared.registerBackgroundTask(with: container)
    }

    private var preferredColorScheme: ColorScheme? {
        AppAppearanceMode(rawValue: appearanceMode)?.userInterfaceStyle
    }

    var body: some Scene {
        WindowGroup {
            TabView(selection: $appState.selectedTab) {
                DashboardView()
                    .tabItem {
                        Label("Dashboard", systemImage: "gauge.with.needle.fill")
                    }
                    .tag(AppTab.dashboard)

                DiagnosticsView()
                    .tabItem {
                        Label("Diagnostics", systemImage: "stethoscope")
                    }
                    .tag(AppTab.diagnostics)

                HistoryView()
                    .tabItem {
                        Label("History", systemImage: "chart.line.uptrend.xyaxis")
                    }
                    .tag(AppTab.history)

                ActivityLoggerView()
                    .tabItem {
                        Label("Activities", systemImage: "gamecontroller.fill")
                    }
                    .tag(AppTab.activities)

                ChargingTrackerView()
                    .tabItem {
                        Label("Charging", systemImage: "bolt.batteryblock.fill")
                    }
                    .tag(AppTab.charging)

                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "gearshape.fill")
                    }
                    .tag(AppTab.settings)
            }
            .preferredColorScheme(preferredColorScheme)
            .environmentObject(appState)
            .environmentObject(batteryService)
            .environmentObject(thermalService)
            .environmentObject(powerModeService)
            .environmentObject(networkService)
            .environmentObject(appLockService)
            .fullScreenCover(isPresented: $appState.showingOnboarding) {
                OnboardingView(isPresented: $appState.showingOnboarding)
            }
            .onChange(of: scenePhase) { _, newPhase in
                handleScenePhaseChange(newPhase)
            }
        }
        .modelContainer(modelContainer)
    }

    private func handleScenePhaseChange(_ phase: ScenePhase) {
        switch phase {
        case .active:
            batteryService.refresh()
            thermalService.refresh()
            powerModeService.refresh()
        case .background:
            BackgroundObservationService.shared.scheduleNextRefresh()
            appLockService.lock()
        case .inactive:
            break
        @unknown default:
            break
        }
    }
}
