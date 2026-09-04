//
//  ExportDataView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Matches Design Specification (Export Data Screen Preview).
//

import SwiftUI
import SwiftData

public enum ExportFormatOption: String, CaseIterable, Identifiable {
    case pdf = "PDF Document"
    case csv = "CSV (.csv)"
    case json = "JSON (.json)"

    public var id: String { rawValue }
}

public enum ExportRangeOption: String, CaseIterable, Identifiable {
    case allData = "All Data"
    case customRange = "Custom Range"

    public var id: String { rawValue }
}

public struct ExportDataView: View {
    @Environment(\.dismiss) private var dismiss
    @Query private var observations: [BatteryObservation]
    @Query private var activities: [ActivitySession]
    @Query private var charging: [ChargingSession]

    @State private var selectedFormat: ExportFormatOption = .csv
    @State private var selectedRange: ExportRangeOption = .allData
    @State private var shareSheetItem: ShareActivityItem?
    @State private var isExporting = false

    public init() {}

    public var body: some View {
        NavigationStack {
            VStack(spacing: AppTheme.spacing20) {
                // Export Format Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Export Format")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(AppTheme.textSecondary)

                    VStack(spacing: 8) {
                        ForEach(ExportFormatOption.allCases) { format in
                            formatRow(format: format)
                        }
                    }
                }

                // Include Data Section
                VStack(alignment: .leading, spacing: 12) {
                    Text("Include Data")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(AppTheme.textSecondary)

                    VStack(spacing: 8) {
                        ForEach(ExportRangeOption.allCases) { range in
                            rangeRow(range: range)
                        }
                    }
                }

                Spacer()

                // Green Export Button (Height 56pt, Radius 16pt, Primary Green #49D87E)
                Button(action: triggerExport) {
                    HStack {
                        if isExporting {
                            ProgressView()
                                .tint(AppTheme.background)
                        } else {
                            Text("Export")
                                .font(.system(size: 17, weight: .semibold, design: .default))
                                .foregroundColor(AppTheme.background)
                        }
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 56)
                    .background(AppTheme.primaryGreen)
                    .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16, style: .continuous))
                }
            }
            .padding(.horizontal, AppTheme.spacing16)
            .padding(.top, 12)
            .padding(.bottom, 24)
            .background(AppTheme.background.ignoresSafeArea())
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Export Data")
                        .font(.system(size: 18, weight: .semibold, design: .default))
                        .foregroundColor(AppTheme.textPrimary)
                }

                ToolbarItem(placement: .topBarLeading) {
                    Button("Close") { dismiss() }
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            .sheet(item: $shareSheetItem) { item in
                ShareSheet(activityItems: [item.url])
            }
        }
    }

    private func formatRow(format: ExportFormatOption) -> some View {
        Button(action: { selectedFormat = format }) {
            HStack {
                Text(format.rawValue)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(AppTheme.textPrimary)

                Spacer()

                ZStack {
                    Circle()
                        .stroke(selectedFormat == format ? AppTheme.primaryGreen : AppTheme.textSecondary.opacity(0.4), lineWidth: 2)
                        .frame(width: 22, height: 22)

                    if selectedFormat == format {
                        Circle()
                            .fill(AppTheme.primaryGreen)
                            .frame(width: 12, height: 12)
                    }
                }
            }
            .padding(14)
            .background(AppTheme.surface1)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius12))
        }
        .buttonStyle(.plain)
    }

    private func rangeRow(range: ExportRangeOption) -> some View {
        Button(action: { selectedRange = range }) {
            HStack {
                Text(range.rawValue)
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(AppTheme.textPrimary)

                Spacer()

                ZStack {
                    Circle()
                        .stroke(selectedRange == range ? AppTheme.primaryGreen : AppTheme.textSecondary.opacity(0.4), lineWidth: 2)
                        .frame(width: 22, height: 22)

                    if selectedRange == range {
                        Circle()
                            .fill(AppTheme.primaryGreen)
                            .frame(width: 12, height: 12)
                    }
                }
            }
            .padding(14)
            .background(AppTheme.surface1)
            .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius12))
        }
        .buttonStyle(.plain)
    }

    private func triggerExport() {
        isExporting = true
        defer { isExporting = false }

        do {
            let url: URL
            switch selectedFormat {
            case .csv:
                url = try ExportService.generateCSV(observations: observations)
            case .json:
                url = try ExportService.generateJSON(observations: observations, activities: activities, charging: charging)
            case .pdf:
                // Generate Markdown Diagnostic Report as text export fallback
                url = try ExportService.generateMarkdownReport(observations: observations, activities: activities)
            }
            self.shareSheetItem = ShareActivityItem(url: url)
        } catch {
            print("Export failed: \(error)")
        }
    }
}
