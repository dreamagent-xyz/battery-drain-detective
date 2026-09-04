# Privacy Policy — Battery Drain Detective

**Last Updated:** September 2026

Battery Drain Detective was built from the ground up with a strict **Privacy-First** architecture. Your device telemetry and energy observations belong entirely to you.

---

## 1. Zero Cloud Infrastructure & Zero Tracking

* **No Remote Servers:** Battery Drain Detective does not operate external application servers, APIs, or databases.
* **No Analytics SDKs:** The application does not bundle Google Analytics, Firebase, Mixpanel, Meta SDKs, or any advertising libraries.
* **No Accounts Required:** The application operates without requiring an account, email address, telephone number, or Apple ID login.

---

## 2. On-Device Data Storage

All data collected by the application is stored locally on your device inside an encrypted SQLite database managed by Apple's `SwiftData` framework:

* **Battery Snapshots:** Timestamp, percentage, charging status, thermal state, network type (Wi-Fi vs Cellular), and source.
* **Activity Sessions:** User-initiated start and end timestamps, activity label (e.g. Gaming, Navigation), and battery change.
* **Charging Sessions:** Observed duration and percentage gained while connected to power.
* **Diagnostic Evaluations & Baseline:** Statistical averages calculated from your device's history.

This data never leaves your device unless you explicitly initiate an export.

---

## 3. Local Authentication (App Lock)

If you enable **Lock Battery History** in the app's settings, your biometric credentials (Face ID or Touch ID) are processed exclusively by iOS's Secure Enclave via the `LocalAuthentication` framework. The application never has access to your biometric samples or passcode.

---

## 4. User-Initiated Data Export

When you choose to export your data (via CSV, JSON, or Diagnostic Report):
* The file is compiled into a local temporary folder.
* The native iOS Share Sheet (`UIActivityViewController`) is invoked.
* You maintain total control over where the exported file is sent (e.g., AirDrop, Files, Mail).

---

## 5. Right to Delete

You can wipe all data collected by Battery Drain Detective at any time:
1. Open **Settings** within the application.
2. Tap **Privacy Center**.
3. Tap **Delete All Data** and confirm.

All database records, baseline calculations, and saved preferences will be permanently removed.

---

## 6. Open Source Verification

Because Battery Drain Detective is open-source software under the MIT license, anyone can independently review and audit the source code to verify our privacy guarantees.
