//
//  Enums.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import SwiftUI

/// Represents the physical or system battery state as reported by UIDevice.current.batteryState.
public enum DeviceBatteryState: String, Codable, CaseIterable, Sendable {
    case unknown = "Unknown"
    case unplugged = "Unplugged"
    case charging = "Charging"
    case full = "Full"

    public var displayName: String {
        switch self {
        case .unknown: return "Unknown"
        case .unplugged: return "Discharging"
        case .charging: return "Charging"
        case .full: return "Fully Charged"
        }
    }

    public var iconName: String {
        switch self {
        case .unknown: return "battery.0"
        case .unplugged: return "battery.75"
        case .charging: return "battery.100.bolt"
        case .full: return "checkmark.seal.fill"
        }
    }

    public var statusColor: Color {
        switch self {
        case .unknown: return .gray
        case .unplugged: return .orange
        case .charging: return .green
        case .full: return .teal
        }
    }
}

/// Represents the thermal state of the device reported by ProcessInfo.processInfo.thermalState.
public enum DeviceThermalState: String, Codable, CaseIterable, Sendable {
    case nominal = "Nominal"
    case fair = "Fair"
    case serious = "Serious"
    case critical = "Critical"

    public var displayName: String {
        switch self {
        case .nominal: return "Normal (Cool)"
        case .fair: return "Slightly Warm"
        case .serious: return "Elevated Heat"
        case .critical: return "Critical Temperature"
        }
    }

    public var shortDescription: String {
        switch self {
        case .nominal: return "Operating at standard temperatures."
        case .fair: return "Device is mildly warm; acceptable during moderate workloads."
        case .serious: return "Thermal throttling may be active to reduce component heat."
        case .critical: return "Severe throttling; cooling required immediately."
        }
    }

    public var iconName: String {
        switch self {
        case .nominal: return "thermometer.low"
        case .fair: return "thermometer.medium"
        case .serious: return "thermometer.high"
        case .critical: return "flame.fill"
        }
    }

    public var color: Color {
        switch self {
        case .nominal: return .green
        case .fair: return .yellow
        case .serious: return .orange
        case .critical: return .red
        }
    }
}

/// Network path interface type detected via NWPathMonitor.
public enum NetworkInterfaceType: String, Codable, CaseIterable, Sendable {
    case wifi = "Wi-Fi"
    case cellular = "Cellular"
    case wiredEthernet = "Ethernet"
    case other = "Other"
    case unavailable = "Unavailable"

    public var iconName: String {
        switch self {
        case .wifi: return "wifi"
        case .cellular: return "antenna.radiowaves.left.and.right"
        case .wiredEthernet: return "cable.connector"
        case .other, .unavailable: return "network.slash"
        }
    }
}

/// Observation source indicating under what conditions a battery snapshot was taken.
public enum ObservationSource: String, Codable, CaseIterable, Sendable {
    case foregroundAppLaunch = "App Launch"
    case foregroundPeriodic = "App Active"
    case backgroundRefresh = "Background Task"
    case userManual = "User Manual Check"
    case activitySession = "Activity Session"
    case chargingEvent = "Power Transition"
}

/// User activity categories that can be logged manually.
public enum UserActivityType: String, Codable, CaseIterable, Identifiable, Sendable {
    case gaming = "Gaming"
    case videoStreaming = "Video Streaming"
    case navigation = "Navigation / GPS"
    case camera = "Camera / Video Recording"
    case hotspot = "Personal Hotspot"
    case cellularHeavy = "Cellular Heavy Data"
    case bluetooth = "Bluetooth Audio / Sync"
    case work = "Productivity / Work"
    case other = "Other Workload"

    public var id: String { rawValue }

    public var iconName: String {
        switch self {
        case .gaming: return "gamecontroller.fill"
        case .videoStreaming: return "play.tv.fill"
        case .navigation: return "location.north.line.fill"
        case .camera: return "camera.fill"
        case .hotspot: return "personalhotspot"
        case .cellularHeavy: return "antenna.radiowaves.left.and.right"
        case .bluetooth: return "headphones"
        case .work: return "briefcase.fill"
        case .other: return "ellipsis.circle.fill"
        }
    }

    public var color: Color {
        switch self {
        case .gaming: return .purple
        case .videoStreaming: return .indigo
        case .navigation: return .blue
        case .camera: return .pink
        case .hotspot: return .orange
        case .cellularHeavy: return .red
        case .bluetooth: return .teal
        case .work: return .cyan
        case .other: return .gray
        }
    }
}

/// Diagnostic health severity rating.
public enum DiagnosticSeverity: String, Codable, CaseIterable, Sendable {
    case healthy = "Healthy"
    case normal = "Normal"
    case elevatedDrain = "Elevated Drain"
    case rapidDrain = "Rapid Drain"
    case critical = "Critical Condition"

    public var color: Color {
        switch self {
        case .healthy: return .green
        case .normal: return .teal
        case .elevatedDrain: return .yellow
        case .rapidDrain: return .orange
        case .critical: return .red
        }
    }

    public var iconName: String {
        switch self {
        case .healthy: return "checkmark.circle.fill"
        case .normal: return "heart.fill"
        case .elevatedDrain: return "exclamationmark.triangle.fill"
        case .rapidDrain: return "bolt.trianglebadge.exclamationmark.fill"
        case .critical: return "xmark.octagon.fill"
        }
    }
}

/// Confidence level for diagnostic claims.
public enum DiagnosticConfidence: String, Codable, CaseIterable, Sendable {
    case high = "High"
    case medium = "Medium"
    case low = "Low"

    public var color: Color {
        switch self {
        case .high: return .green
        case .medium: return .yellow
        case .low: return .orange
        }
    }
}
