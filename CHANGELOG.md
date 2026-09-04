# Changelog

All notable changes to **Battery Drain Detective** will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.0.0] - 2026-09-04

### Added
- **Native iOS 17+ Application:** Initial open-source production release built with Swift 5.9, SwiftUI, and SwiftData.
- **Home Dashboard:**
  - Animated hero `BatteryRingView` with charging indicators and semantic coloring.
  - Swift Charts `ObservedTrendChartView` rendering observed battery percentage over time with linear gradient shading.
  - Real-time battery level, charging state, thermal state, and Low Power Mode status.
  - Battery Drain Detective Diagnostic Score (0–100) with detailed "Why?" reasoning breakdown.
- **Diagnostic Engine:**
  - Pure mathematical `DrainRateCalculator` with minimum sample interval checks, charging interval filtering, and negative drop sanitation.
  - Statistical `BaselineEngine` calculating personal device averages and standard deviations.
  - Multi-factor heuristic rules correlating thermal buildup, baseline deviations, and user activities.
  - Transparent confidence levels (High, Medium, Low) and actionable recommendations.
- **Quick Battery Check:**
  - 7-question interactive self-diagnostic questionnaire producing instant categorized cause reports.
- **Manual Activity Logger:**
  - Single-tap start/stop tracker for Gaming, Streaming, Navigation, Camera, Hotspot, Cellular Heavy, Bluetooth, and Work.
  - Real-time live duration timer and battery percentage drop calculator.
- **Charging Session Tracker:**
  - Plug-in to unplug session tracker estimating charging speed (%/hr) and peak thermal temperature.
- **History Timeline & Export:**
  - Filter by Today, 7 Days, or All Time.
  - Swipe-to-delete individual records.
  - Full data export to CSV, JSON, and formatted Markdown diagnostic reports via iOS Share Sheet.
- **Privacy & Security:**
  - 100% on-device local storage. Zero analytics SDKs.
  - Privacy Center with data inventory and one-tap complete wipe.
  - Optional Face ID / Touch ID / Passcode App Lock via `LocalAuthentication`.
  - Apple Privacy Manifest (`PrivacyInfo.xcprivacy`) declaring standard API categories.
- **WidgetKit Extension:**
  - Small, Medium, and Large widgets with timeline updates for glanceable diagnostics.
- **Accessibility:**
  - Comprehensive VoiceOver labels, Dynamic Type scaling, and Reduce Motion animation adaptations.
- **Test Suite:**
  - Automated unit tests covering drain velocity math, baseline calculations, edge cases, questionnaire scoring, and export serialization.
