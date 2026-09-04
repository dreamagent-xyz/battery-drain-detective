# Building & Archiving Battery Drain Detective

This document provides complete, step-by-step instructions for building, testing, archiving, and exporting an installable **IPA** file for **Battery Drain Detective**.

---

## 1. Prerequisites

Before building the project, ensure you have:
* **macOS:** macOS Sonoma (14.0) or macOS Sequoia (15.0+)
* **Xcode:** Xcode 15.0 or later (with iOS 17 SDK installed)
* **Command Line Tools:** Installed via `xcode-select --install`
* **Apple ID:** A free Apple ID (for personal on-device testing) or an Apple Developer Program membership (for Ad-Hoc, TestFlight, or App Store release).

---

## 2. Opening the Project

1. Clone or download the repository to your Mac:
   ```bash
   git clone https://github.com/vikrant-project/battery-drain-detective.git
   cd battery-drain-detective
   ```
2. Open the Xcode project:
   ```bash
   open BatteryDrainDetective.xcodeproj
   ```

---

## 3. Configuring Code Signing

1. In Xcode's left Project Navigator, click the top-level **BatteryDrainDetective** project node.
2. Select the **BatteryDrainDetective** target under **TARGETS**.
3. Click the **Signing & Capabilities** tab:
   - Check **Automatically manage signing**.
   - Under **Team**, select your Apple Developer Team or Personal Team.
   - If needed, update the **Bundle Identifier** to your own unique reverse-domain format (e.g., `com.yourname.BatteryDrainDetective`).
4. Repeat this step for the **BatteryDrainDetectiveTests** target:
   - Select **BatteryDrainDetectiveTests** under **TARGETS**.
   - Ensure the same Development Team is selected.

---

## 4. Running Unit Tests

To verify that all diagnostic algorithms and baseline engines pass tests:

### Inside Xcode:
* Press `CMD + U`, or select **Product → Test** from the top menu bar.
* Open the **Report Navigator** (`CMD + 9`) to view test results.

### Via Terminal:
```bash
xcodebuild test \
  -project BatteryDrainDetective.xcodeproj \
  -scheme BatteryDrainDetective \
  -destination 'platform=iOS Simulator,name=iPhone 15 Pro,OS=latest'
```

---

## 5. Building and Running on a Device or Simulator

1. Connect your physical iPhone via USB/Wi-Fi or choose an iOS 17+ Simulator from Xcode's scheme destination dropdown.
2. Press `CMD + R` or click the **Play** button in the top toolbar.
3. *Note for physical devices:* On first launch with a free developer certificate, navigate to **Settings → General → VPN & Device Management** on your iPhone and tap **Trust [Your Name]**.

---

## 6. Archiving & Exporting an IPA

To generate an installable `.ipa` binary:

### Step 1: Create an Archive
1. In Xcode's destination dropdown, select **Any iOS Device (arm64)**.
2. Select **Product → Archive** from the menu.
3. Xcode will compile all optimization passes (Swift Whole-Module Optimization) and open the **Organizer** window once the archive is complete.

### Step 2: Export the IPA
1. In the Organizer window, select your newly created archive and click **Distribute App**.
2. Select your distribution method:
   - **Development:** For installing directly on registered development devices.
   - **Ad-Hoc:** For distributing to testers whose device UDIDs are registered in your Apple Developer account.
   - **App Store Connect / TestFlight:** For official beta testing or App Store submission.
3. Follow the wizard prompts to allow Xcode to manage provisioning profiles.
4. Choose an export destination folder on your Mac. The resulting folder will contain `BatteryDrainDetective.ipa`.

---

## 7. Command-Line Release Build (CI / Automation)

You can automate the archive and IPA export process using `xcodebuild`:

### Clean & Archive:
```bash
xcodebuild archive \
  -project BatteryDrainDetective.xcodeproj \
  -scheme BatteryDrainDetective \
  -configuration Release \
  -destination "generic/platform=iOS" \
  -archivePath "./build/BatteryDrainDetective.xcarchive"
```

### Export IPA with ExportOptions.plist:
Create an `ExportOptions.plist` file:
```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>development</string>
    <key>signingStyle</key>
    <string>automatic</string>
    <key>compileBitcode</key>
    <false/>
</dict>
</plist>
```

Then execute:
```bash
xcodebuild -exportArchive \
  -archivePath "./build/BatteryDrainDetective.xcarchive" \
  -exportOptionsPlist "./ExportOptions.plist" \
  -exportPath "./build/ExportedIPA"
```

The resulting `BatteryDrainDetective.ipa` will be generated in `./build/ExportedIPA/`.

---

## 8. Troubleshooting

* **Missing Provisioning Profile:** Ensure your Apple ID is added in **Xcode → Settings → Accounts** and that you selected a Team under Signing & Capabilities.
* **Background Tasks Error:** Verify that `BatteryDrainDetective.entitlements` is listed under the Code Signing Entitlements setting and matches the background refresh identifier `com.batterydetective.refresh`.
* **Biometric Authentication in Simulator:** In the Simulator menu, choose **Features → Face ID → Enrolled** and **Features → Face ID → Matching Face** to simulate successful Face ID authentication.
