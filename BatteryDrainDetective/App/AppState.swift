//
//  AppState.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI

public enum AppTab: Hashable {
    case dashboard
    case diagnostics
    case history
    case activities
    case charging
    case settings
}

@MainActor
public final class AppState: ObservableObject {
    @Published public var selectedTab: AppTab = .dashboard
    @Published public var showingOnboarding: Bool

    public init() {
        self.showingOnboarding = !UserDefaults.standard.bool(forKey: "hasCompletedOnboarding")
    }
}
