//
//  ModelContainer+Configuration.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import Foundation
import SwiftData
import OSLog

public enum AppDataStore {
    public static let schema = Schema([
        BatteryObservation.self,
        ActivitySession.self,
        ChargingSession.self,
        DiagnosticResult.self,
        PersonalBaseline.self
    ])

    /// Creates the production persistent ModelContainer.
    @MainActor
    public static func createProductionContainer() -> ModelContainer {
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            allowsSave: true
        )

        do {
            let container = try ModelContainer(for: schema, configurations: [configuration])
            AppLogger.storage.info("Production SwiftData ModelContainer initialized.")
            return container
        } catch {
            AppLogger.storage.critical("Failed to create SwiftData ModelContainer: \(error.localizedDescription)")
            // Fallback to in-memory container to prevent crashing the app on corrupt disk state
            do {
                let fallbackConfig = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
                return try ModelContainer(for: schema, configurations: [fallbackConfig])
            } catch {
                fatalError("Critical SwiftData failure: \(error.localizedDescription)")
            }
        }
    }

    /// Creates an in-memory preview container populated with sample data.
    @MainActor
    public static func createPreviewContainer() -> ModelContainer {
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: true
        )

        do {
            let container = try ModelContainer(for: schema, configurations: [configuration])
            SampleDataGenerator.seedPreviewData(context: container.mainContext)
            return container
        } catch {
            fatalError("Failed to create preview ModelContainer: \(error.localizedDescription)")
        }
    }
}
