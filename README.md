# Battery Drain Detective 🔍⚡

<p align="center">
  <img src="BatteryDrainDetective/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png" width="128" height="128" alt="Battery Drain Detective Icon" style="border-radius: 28px; box-shadow: 0 8px 24px rgba(0,0,0,0.2);" />
</p>

<p align="center">
  <strong>Understand why your iPhone battery is draining quickly — honestly, accurately, and strictly within Apple's public iOS APIs.</strong>
</p>

<p align="center">
  <a href="#features"><img src="https://img.shields.io/badge/iOS-17.0%2B-blue?logo=apple" alt="iOS 17+" /></a>
  <a href="#architecture"><img src="https://img.shields.io/badge/Swift-5.9%20%2F%20SwiftUI-orange?logo=swift" alt="Swift 5.9 / SwiftUI" /></a>
  <a href="#storage"><img src="https://img.shields.io/badge/Persistence-SwiftData-purple" alt="SwiftData" /></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-green" alt="License MIT" /></a>
  <a href="PRIVACY.md"><img src="https://img.shields.io/badge/Privacy-100%25%20On--Device-brightgreen" alt="100% On-Device" /></a>
</p>

---

## 📖 Overview

Many battery utility apps make unrealistic claims: promising to "calibrate" batteries, claiming to inspect other applications' private energy usage, or fabricating graphs to look technical.

**Battery Drain Detective** is designed on a single non-negotiable principle: **Technical Honesty**.

Instead of presenting fake numbers, Battery Drain Detective combines:
1. **Publicly available iOS battery and charging states** (`UIDevice`)
2. **Real-time hardware thermal states** (`ProcessInfo`)
3. **Low Power Mode transitions** (`ProcessInfo`)
4. **Network interface changes** (Wi-Fi vs Cellular via `NWPathMonitor`)
5. **Opportunistic background snapshots** (`BackgroundTasks`)
6. **User-logged activity sessions** (Gaming, GPS Navigation, Hotspot, Camera, Cellular-heavy)
7. **A self-learning Personal Baseline engine** stored locally via `SwiftData`
8. **Explainable, rule-based diagnostic heuristics** with transparent confidence scoring

---

## ⚠️ iOS API Reality & Limitations (Read First)

Apple's iOS sandbox provides strict security and privacy boundaries. Third-party applications installed on non-jailbroken iPhones **cannot**:

* ❌ **Read per-app battery consumption:** iOS does not provide public APIs for inspecting how much battery other apps consume. Only Apple's internal `Powerlog` and Settings daemon have access to this data.
* ❌ **Scrape or automate Settings.app:** Third-party apps cannot inspect or control Apple's Battery settings.
* ❌ **Access private hardware power assertions:** APIs like `IOPMCopyScheduledPowerEvents` or private `IOKit` battery registries are blocked in the App Store sandbox.
* ❌ **Run continuously 24/7 in the background:** iOS suspends applications when not in active use. Opportunistic background execution via `BGAppRefreshTask` is scheduled entirely at the operating system's discretion based on user habits and battery level.

### How Battery Drain Detective Solves This

Instead of fabricating statistics:
* **All metrics are explicitly labeled:** E.g., *"Observed by Battery Drain Detective"*, *"Third-party device observations"*.
* **Gaps in data are kept honest:** If the app was suspended overnight, it never invents fake data points.
* **Apple Battery Settings Integration:** Provides direct instructions and links (`Settings → Battery`) so users can compare observed trends against Apple's official system energy report.
* **User-Assisted Diagnostics:** Features an interactive **"Quick Battery Check"** questionnaire that cross-references user habits with hardware thermal and drain observations.

---

## 🌟 Key Features

### 1. 📊 Home Dashboard
- **Dynamic Battery Ring:** Smooth animated visual indicator reflecting charge level, charging lightning indicator, Low Power Mode state, and color-coded status (Healthy, Warning, Critical, Charging).
- **Observed Battery Trend Chart:** Built using **Swift Charts** with linear area gradients and timestamped points.
- **Observed Drain Rate:** Calculated as `% drop per hour` over active discharge intervals.
- **Personal Baseline Comparison:** Instant comparison showing whether recent consumption is normal, moderately elevated, or significantly higher than your device's baseline.

### 2. 🧠 Battery Drain Detective Score (0–100)
- A diagnostic score based on explainable heuristics:
  - Discharge velocity vs. Personal Baseline
  - Hardware thermal severity (`.nominal`, `.fair`, `.serious`, `.critical`)
  - Low Power Mode status
  - User-recorded high-intensity sessions (3D gaming, navigation, hotspot)
- Full **"Why?"** breakdown explaining the exact reasons and confidence rating (**High**, **Medium**, **Low**).

### 3. ⏱️ Manual Activity Logger
- Fast, single-tap session tracker for demanding tasks:
  - 🎮 **Gaming** (3D GPU / high refresh rates)
  - 📺 **Video Streaming**
  - 🧭 **Navigation / GPS**
  - 📷 **Camera / Video Recording**
  - 📡 **Personal Hotspot**
  - 📱 **Cellular Heavy Data**
  - 🎧 **Bluetooth Audio / Sync**
  - 💼 **Productivity / Work**
- Captures starting battery level, ending battery level, starting thermal state, ending thermal state, and computes exact battery delta and hourly drain rate.

### 4. ⚡ Charging History Tracker
- Automatically observes charging events when the device is plugged in while the app is foregrounded or during background tasks.
- Tracks start percentage, end percentage, duration, estimated charging velocity (% gained per hour), and highest observed thermal state.

### 5. 🩺 Quick Battery Check (User-Assisted Diagnostics)
- A 7-question interactive diagnostic tool:
  1. *Is your phone feeling unusually hot?*
  2. *Are you using cellular data more than usual?*
  3. *Have you recently played demanding 3D games?*
  4. *Are you using turn-by-turn navigation for long periods?*
  5. *Is Personal Hotspot sharing connection with other devices?*
  6. *Has your battery depletion changed suddenly?*
  7. *Is Low Power Mode enabled?*
- Produces a categorized report with identified factors, confidence score, evidence points, and actionable next steps.

### 6. 📈 History Timeline & Filtering
- Filter stored snapshots by **Today**, **Past 7 Days**, or **All Time**.
- Inspect individual point-in-time snapshots (timestamp, %, state, thermal state, source, user notes).
- Swipe-to-delete individual records.
- Export diagnostic data to **CSV** or **JSON**.

### 7. 🔒 Privacy Center & App Lock
- **100% On-Device:** Zero third-party SDKs, zero telemetry, zero accounts.
- **App Lock:** Optional biometric protection (Face ID, Touch ID, or Passcode) via `LocalAuthentication` to protect sensitive history and activity records.
- **Privacy Center:** Full inventory of stored items with a one-tap **"Delete All Data"** option.

### 8. 📱 WidgetKit Extension
- **Small Widget:** Battery percentage, charging status, and diagnostic condition.
- **Medium Widget:** Battery level, observed hourly drain rate, and status.
- **Large Widget:** Comprehensive overview including score, drain velocity, thermal state, and power state.

---

## 🏗️ Architecture & Project Structure

The project follows a clean, modular, feature-based MVVM architecture:

```
BatteryDrainDetective/
├── App/
│   ├── BatteryDrainDetectiveApp.swift    # @main App entry point & background task registration
│   └── AppState.swift                    # Global navigation state and theme management
├── Core/
│   ├── Models/
│   │   ├── BatteryObservation.swift      # SwiftData point-in-time battery snapshot model
│   │   ├── ActivitySession.swift         # SwiftData manual activity session model
│   │   ├── ChargingSession.swift         # SwiftData charging session model
│   │   ├── DiagnosticResult.swift        # SwiftData persistent diagnostic evaluation model
│   │   ├── PersonalBaseline.swift        # SwiftData statistical baseline model
│   │   └── Enums.swift                   # Strongly-typed enums (states, activities, severities)
│   ├── Services/
│   │   ├── BatteryMonitorService.swift   # UIDevice battery level and state observer
│   │   ├── ThermalMonitorService.swift   # ProcessInfo thermal state observer
│   │   ├── LowPowerModeMonitorService.swift # ProcessInfo low power mode observer
│   │   ├── NetworkMonitorService.swift   # NWPathMonitor Wi-Fi vs Cellular monitor
│   │   ├── BackgroundObservationService.swift # BGTaskScheduler opportunistic background tasks
│   │   ├── NotificationService.swift     # UserNotifications local alert triggers
│   │   ├── AppLockService.swift          # LocalAuthentication Face ID / Passcode security
│   │   └── ExportService.swift           # JSON, CSV, and Diagnostic Markdown generators
│   ├── Diagnostics/
│   │   ├── DrainRateCalculator.swift     # Mathematical discharge velocity algorithms
│   │   ├── BaselineEngine.swift          # Moving average & standard deviation baseline engine
│   │   ├── DiagnosticEngine.swift        # Rule-based heuristic scoring engine
│   │   └── QuickCheckEngine.swift        # Interactive user questionnaire evaluator
│   ├── Storage/
│   │   ├── ModelContainer+Configuration.swift # SwiftData Schema & container setup
│   │   └── SampleDataGenerator.swift     # Realistic preview and demo data seeder
│   └── Utilities/
│       ├── AppLogger.swift               # OSLog subsystem categories
│       ├── Formatters.swift              # Date, duration, and percentage formatters
│       ├── AppleSettingsHelper.swift     # URL schemes and official settings navigation
│       └── DesignSystem.swift            # Semantic colors, corner radii, and card styles
├── Features/
│   ├── Dashboard/                        # Live hero ring, score card, trend chart, metrics
│   ├── Diagnostics/                      # Diagnostic reports, Quick Check, educational cards
│   ├── History/                          # Filterable timeline, Swift Charts, delete, export
│   ├── Activities/                       # Activity logger grid, active timer, history
│   ├── Charging/                         # Live charging monitor and session history
│   ├── Settings/                         # App Lock, Appearance, Notifications, Privacy Center
│   └── Onboarding/                       # 4-page onboarding explaining Apple API limits
├── Widgets/
│   ├── BatteryDrainWidget.swift          # WidgetKit small, medium, and large timeline views
│   └── BatteryDrainWidgetBundle.swift    # @main WidgetBundle
├── Resources/
│   ├── Info.plist                        # Permissions, background modes, and bundle settings
│   ├── BatteryDrainDetective.entitlements # Background tasks entitlements
│   ├── PrivacyInfo.xcprivacy             # Apple Privacy Manifest (iOS 17+)
│   └── Assets.xcassets/                  # AppIcon (1024x1024) and AccentColor colorset
└── Tests/
    ├── DrainRateCalculatorTests.swift    # Rate math, charging exclusion, short intervals
    ├── BaselineEngineTests.swift         # Baseline statistical calculations and comparisons
    ├── DiagnosticEngineTests.swift       # Heuristic penalties, gaming correlation, data gaps
    ├── QuickCheckEngineTests.swift       # Questionnaire confidence and impact scoring
    ├── EdgeCasesTests.swift              # 0%/100% clamping, midnight crossings, duplicates
    └── ExportServiceTests.swift          # CSV and JSON structure validation
```

---

## 🛠️ Building & Running

### Requirements
- Mac running macOS Sonoma (14.0+) or later
- **Xcode 15.0+** with iOS 17.0+ SDK
- Apple Developer Account (free or paid) for signing onto a physical iPhone

### Quick Start (Xcode)
1. Clone the repository:
   ```bash
   git clone https://github.com/opensource/battery-drain-detective.git
   cd battery-drain-detective
   ```
2. Open `BatteryDrainDetective.xcodeproj` in Xcode.
3. Select your development team under **Signing & Capabilities** for both `BatteryDrainDetective` and `BatteryDrainDetectiveTests`.
4. Select your connected iPhone or iOS Simulator.
5. Press `CMD + R` to build and run.
6. Press `CMD + U` to execute the unit test suite.

For step-by-step instructions on archiving and exporting an **IPA**, consult [BUILDING.md](BUILDING.md).

---

## 🧪 Testing

The repository includes a comprehensive unit test suite covering:
- Mathematical accuracy of hourly drain rates
- Handling missing data, short intervals, and non-discharge periods
- Statistical variance and deviation calculation in `BaselineEngine`
- Correlation between user activities, thermal states, and diagnostic scores
- Safe boundary handling (0%, 100%, device midnight transitions)
- Valid export formatting for CSV and JSON

Run tests directly from the command line:
```bash
xcodebuild test \
  -project BatteryDrainDetective.xcodeproj \
  -scheme BatteryDrainDetective \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro,OS=latest'
```

---

## 🛡️ Privacy & Security

- **Zero Cloud Infrastructure:** All data resides in local SwiftData SQLite containers on your iPhone.
- **Zero Third-Party SDKs:** No Google Analytics, no Firebase, no Facebook SDK, no advertising identifiers.
- **Biometric Protection:** Enable **Lock Battery History** in Settings to require Face ID or Touch ID before viewing your historical timeline.
- **Export Control:** Diagnostic data is only exported when explicitly initiated by the user via iOS Share Sheets.
- Review our full policy in [PRIVACY.md](PRIVACY.md) and security reporting guidelines in [SECURITY.md](SECURITY.md).

---

## 📄 License

Battery Drain Detective is distributed under the open-source **MIT License**. See [LICENSE](LICENSE) for details.
