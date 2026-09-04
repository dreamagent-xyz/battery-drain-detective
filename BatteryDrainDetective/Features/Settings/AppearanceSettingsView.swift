//
//  AppearanceSettingsView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI

public enum AppAppearanceMode: String, CaseIterable, Identifiable {
    case system = "System"
    case light = "Light"
    case dark = "Dark"

    public var id: String { rawValue }

    public var userInterfaceStyle: ColorScheme? {
        switch self {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }
}

public struct AppearanceSettingsView: View {
    @AppStorage("appAppearanceMode") private var appearanceMode: String = AppAppearanceMode.system.rawValue

    public init() {}

    public var body: some View {
        Form {
            Section(header: Text("Theme Selection")) {
                Picker("Appearance", selection: $appearanceMode) {
                    ForEach(AppAppearanceMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode.rawValue)
                    }
                }
                .pickerStyle(.inline)
            }
        }
        .navigationTitle("Appearance")
    }
}
