//
//  AppLogger.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import OSLog

/// Centralized privacy-conscious logger using OSLog.
/// Never logs personal data, credentials, or sensitive history.
public enum AppLogger {
    private static let subsystem = Bundle.main.bundleIdentifier ?? "com.batterydetective.app"

    public static let battery = Logger(subsystem: subsystem, category: "BatteryMonitoring")
    public static let thermal = Logger(subsystem: subsystem, category: "ThermalMonitoring")
    public static let diagnostics = Logger(subsystem: subsystem, category: "Diagnostics")
    public static let background = Logger(subsystem: subsystem, category: "BackgroundTasks")
    public static let storage = Logger(subsystem: subsystem, category: "SwiftData")
    public static let security = Logger(subsystem: subsystem, category: "AppLock")
    public static let export = Logger(subsystem: subsystem, category: "DataExport")
}
