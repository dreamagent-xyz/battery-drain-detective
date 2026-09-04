//
//  BatteryDrainDetectiveApp.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Matches Design Specification (5 Tabs, Dark Theme, Splash Screen).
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

    @AppStorage("appAppearanceMode") private var appearanceMode: String = AppAppearanceMode.dark.rawValue
    @State private var showingSplash = true

    private let modelContainer: ModelContainer

    init() {
        let container = AppDataStore.createProductionContainer()
        self.modelContainer = container
        BackgroundObservationService.shared.registerBackgroundTask(with: container)

        // Configure Global UIKit Navigation & TabBar Styling
        let tabAppearance = UITabBarAppearance()
        tabAppearance.configureWithOpaqueBackground()
        tabAppearance.backgroundColor = UIColor(AppTheme.background)
        tabAppearance.shadowColor = UIColor(AppTheme.surface2)

        let itemAppearance = UITabBarItemAppearance()
        itemAppearance.normal.iconColor = UIColor(AppTheme.textSecondary)
        itemAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor(AppTheme.textSecondary)]
        itemAppearance.selected.iconColor = UIColor(AppTheme.primaryGreen)
        itemAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(AppTheme.primaryGreen)]

        tabAppearance.stackedLayoutAppearance = itemAppearance
        tabAppearance.inlineLayoutAppearance = itemAppearance
        tabAppearance.compactInlineLayoutAppearance = itemAppearance

        UITabBar.appearance().standardAppearance = tabAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabAppearance

        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = UIColor(AppTheme.background)
        navAppearance.titleTextAttributes = [.foregroundColor: UIColor(AppTheme.textPrimary)]
        navAppearance.largeTitleTextAttributes = [.foregroundColor: UIColor(AppTheme.textPrimary)]
        navAppearance.shadowColor = UIColor(AppTheme.surface2)

        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance
    }

    private var preferredColorScheme: ColorScheme? {
        AppAppearanceMode(rawValue: appearanceMode)?.userInterfaceStyle ?? .dark
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                TabView(selection: $appState.selectedTab) {
                    // Tab 1: Dashboard
                    DashboardView()
                        .tabItem {
                            Label("Dashboard", systemImage: "gauge.with.needle.fill")
                        }
                        .tag(AppTab.dashboard)

                    // Tab 2: History
                    HistoryView()
                        .tabItem {
                            Label("History", systemImage: "clock.arrow.circlepath")
                        }
                        .tag(AppTab.history)

                    // Tab 3: Activities
                    ActivityLoggerView()
                        .tabItem {
                            Label("Activities", systemImage: "gamecontroller.fill")
                        }
                        .tag(AppTab.activities)

                    // Tab 4: Charging
                    ChargingTrackerView()
                        .tabItem {
                            Label("Charging", systemImage: "bolt.batteryblock.fill")
                        }
                        .tag(AppTab.charging)

                    // Tab 5: Settings
                    SettingsView()
                        .tabItem {
                            Label("Settings", systemImage: "gearshape.fill")
                        }
                        .tag(AppTab.settings)
                }
                .tint(AppTheme.primaryGreen)
                .preferredColorScheme(preferredColorScheme)

                // Splash Screen Overlay on Cold Launch
                if showingSplash {
                    SplashScreenView()
                        .transition(.opacity)
                        .zIndex(10)
                }
            }
            .environmentObject(appState)
            .environmentObject(batteryService)
            .environmentObject(thermalService)
            .environmentObject(powerModeService)
            .environmentObject(networkService)
            .environmentObject(appLockService)
            .fullScreenCover(isPresented: $appState.showingOnboarding) {
                OnboardingView(isPresented: $appState.showingOnboarding)
            }
            .onAppear {
                // Dismiss splash screen smoothly after 1.2s
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.2) {
                    withAnimation(.easeInOut(duration: 0.4)) {
                        showingSplash = false
                    }
                }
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
