//
//  AppLockService.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import LocalAuthentication
import SwiftUI
import OSLog

/// Manages biometric authentication (Face ID / Touch ID / Device Passcode)
/// to safeguard battery history and diagnostics.
@MainActor
public final class AppLockService: ObservableObject {
    public static let shared = AppLockService()

    @Published public var isAppLockEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isAppLockEnabled, forKey: "isAppLockEnabled")
            if !isAppLockEnabled {
                isUnlocked = true
            }
        }
    }

    @Published public private(set) var isUnlocked: Bool = false
    @Published public private(set) var biometryType: LABiometryType = .none

    private init() {
        self.isAppLockEnabled = UserDefaults.standard.bool(forKey: "isAppLockEnabled")
        self.isUnlocked = !self.isAppLockEnabled
        evaluateBiometryType()
    }

    public func evaluateBiometryType() {
        let context = LAContext()
        var error: NSError?
        if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            self.biometryType = context.biometryType
        } else {
            self.biometryType = .none
        }
    }

    public func authenticate() async -> Bool {
        guard isAppLockEnabled else {
            self.isUnlocked = true
            return true
        }

        let context = LAContext()
        context.localizedCancelTitle = "Cancel"
        var authError: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &authError) {
            let reason = "Authenticate to view your Battery Drain Detective history."
            do {
                let success = try await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)
                self.isUnlocked = success
                AppLogger.security.info("Biometric authentication successful: \(success)")
                return success
            } catch {
                AppLogger.security.warning("Biometric authentication failed: \(error.localizedDescription)")
                self.isUnlocked = false
                return false
            }
        } else {
            // Cannot evaluate policy; unlock if hardware not available
            self.isUnlocked = true
            return true
        }
    }

    public func lock() {
        if isAppLockEnabled {
            isUnlocked = false
            AppLogger.security.info("App locked.")
        }
    }
}
