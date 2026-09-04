//
//  NotificationService.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import UserNotifications
import OSLog

/// Manages local user notifications using the UserNotifications framework.
/// Sends notifications only when user permissions are granted and conditions meet threshold.
@MainActor
public final class NotificationService: ObservableObject {
    public static let shared = NotificationService()

    @Published public private(set) var isAuthorized: Bool = false
    @Published public var unusualDrainAlertsEnabled: Bool {
        didSet {
            UserDefaults.standard.set(unusualDrainAlertsEnabled, forKey: "unusualDrainAlertsEnabled")
        }
    }
    @Published public var diagnosticRemindersEnabled: Bool {
        didSet {
            UserDefaults.standard.set(diagnosticRemindersEnabled, forKey: "diagnosticRemindersEnabled")
        }
    }

    private init() {
        self.unusualDrainAlertsEnabled = UserDefaults.standard.bool(forKey: "unusualDrainAlertsEnabled")
        self.diagnosticRemindersEnabled = UserDefaults.standard.bool(forKey: "diagnosticRemindersEnabled")
        Task {
            await checkAuthorizationStatus()
        }
    }

    public func checkAuthorizationStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        self.isAuthorized = (settings.authorizationStatus == .authorized)
    }

    public func requestAuthorization() async -> Bool {
        do {
            let granted = try await UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound])
            self.isAuthorized = granted
            return granted
        } catch {
            AppLogger.diagnostics.error("Notification permission request failed: \(error.localizedDescription)")
            self.isAuthorized = false
            return false
        }
    }

    /// Dispatches an alert when observed drain rate is significantly above personal baseline.
    public func notifyUnusualDrain(currentRate: Double, baselineRate: Double) {
        guard isAuthorized, unusualDrainAlertsEnabled else { return }

        let content = UNMutableNotificationContent()
        content.title = "Unusual Battery Drain Detected"
        let rateStr = String(format: "%.1f%%/hr", currentRate)
        let baseStr = String(format: "%.1f%%/hr", baselineRate)
        content.body = "Recent drain was observed at \(rateStr), which is significantly higher than your personal baseline (\(baseStr))."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1, repeats: false)
        let request = UNNotificationRequest(identifier: "unusual_drain_\(UUID().uuidString)", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                AppLogger.diagnostics.error("Failed to post unusual drain notification: \(error.localizedDescription)")
            }
        }
    }

    /// Schedules a gentle reminder to run a Quick Battery Check.
    public func scheduleDiagnosticReminder(inHours hours: Double = 48) {
        guard isAuthorized, diagnosticRemindersEnabled else { return }

        let content = UNMutableNotificationContent()
        content.title = "Battery Check Reminder"
        content.body = "Take 30 seconds to answer a quick check and update your battery diagnostic report."
        content.sound = .default

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: max(60, hours * 3600), repeats: false)
        let request = UNNotificationRequest(identifier: "diagnostic_reminder", content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                AppLogger.diagnostics.error("Failed to schedule diagnostic reminder: \(error.localizedDescription)")
            }
        }
    }
}
