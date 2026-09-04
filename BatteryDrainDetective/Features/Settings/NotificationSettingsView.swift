//
//  NotificationSettingsView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI

public struct NotificationSettingsView: View {
    @ObservedObject private var notificationService = NotificationService.shared

    public init() {}

    public var body: some View {
        Form {
            Section(header: Text("Permission Status")) {
                HStack {
                    Text("Notifications Authorized")
                    Spacer()
                    Text(notificationService.isAuthorized ? "Granted" : "Not Enabled")
                        .foregroundColor(notificationService.isAuthorized ? .green : .secondary)
                }

                if !notificationService.isAuthorized {
                    Button("Request Permission") {
                        Task {
                            _ = await notificationService.requestAuthorization()
                        }
                    }
                }
            }

            Section(header: Text("Alert Preferences"), footer: Text("Notifications are evaluated purely on-device and trigger only when conditions cross statistical thresholds.")) {
                Toggle("Unusual Drain Alerts", isOn: $notificationService.unusualDrainAlertsEnabled)
                    .disabled(!notificationService.isAuthorized)

                Toggle("Periodic Diagnostic Reminders", isOn: $notificationService.diagnosticRemindersEnabled)
                    .disabled(!notificationService.isAuthorized)
            }
        }
        .navigationTitle("Notifications")
        .task {
            await notificationService.checkAuthorizationStatus()
        }
    }
}
