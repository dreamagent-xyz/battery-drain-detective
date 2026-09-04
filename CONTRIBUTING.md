# Contributing to Battery Drain Detective

Thank you for your interest in contributing to **Battery Drain Detective**! This project is committed to providing honest, privacy-respecting iOS battery diagnostics using strictly public Apple APIs.

---

## 1. Guiding Principles

Before submitting a Pull Request, ensure your proposal respects our core tenets:
1. **Technical Honesty:** Never claim access to private APIs or pretend to know per-app energy attribution. If iOS does not provide an API, we design transparently around that boundary.
2. **Privacy First:** No external telemetry, advertising libraries, or cloud storage may be added.
3. **No Private Frameworks:** Code using private Apple headers, runtime hacks, or jailbreak APIs will be immediately rejected.
4. **Accessible & Responsive:** Support VoiceOver, Dynamic Type, Dark/Light modes, and Reduce Motion.

---

## 2. Development Setup

1. Fork and clone the repository.
2. Open `BatteryDrainDetective.xcodeproj` in Xcode 15+.
3. Run the unit tests (`CMD + U`) to verify the baseline build passes.

---

## 3. Submitting Pull Requests

1. Create a descriptive feature branch:
   ```bash
   git checkout -b feature/your-feature-name
   ```
2. Ensure new features are accompanied by corresponding unit tests in `BatteryDrainDetectiveTests`.
3. Follow idiomatic Swift style guidelines (SwiftLint compatible, 4-space indentation).
4. Run the project verification script:
   ```bash
   python verify_project.py
   ```
5. Open a Pull Request on GitHub with a detailed description of your changes.

---

## 4. Code of Conduct

Be welcoming, respectful, and constructive in all interactions within this project.
