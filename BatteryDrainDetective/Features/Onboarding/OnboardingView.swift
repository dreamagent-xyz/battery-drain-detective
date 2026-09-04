//
//  OnboardingView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//  Matches Design Specification (Section 2: Onboarding).
//

import SwiftUI

public struct OnboardingView: View {
    @Binding public var isPresented: Bool
    @State private var currentPage = 0

    struct OnboardingStep {
        let title: String
        let description: String
        let iconName: String
        let badgeText: String
    }

    private let steps: [OnboardingStep] = [
        OnboardingStep(
            title: "Understand Your Battery",
            description: "Track usage, detect drain patterns and extend your battery life.",
            iconName: "magnifyingglass.circle.fill",
            badgeText: "Honest Diagnostics"
        ),
        OnboardingStep(
            title: "Personal Baselines",
            description: "Learns your personal consumption average instead of generic internet figures.",
            iconName: "chart.line.uptrend.xyaxis.circle.fill",
            badgeText: "Adaptive Learning"
        ),
        OnboardingStep(
            title: "100% On-Device Privacy",
            description: "Zero telemetry, zero ads, zero analytics. Your battery logs never leave your phone.",
            iconName: "shield.checkered",
            badgeText: "Privacy First"
        )
    ]

    public init(isPresented: Binding<Bool>) {
        self._isPresented = isPresented
    }

    public var body: some View {
        ZStack {
            AppTheme.background.ignoresSafeArea()

            VStack(spacing: 24) {
                // Skip Button
                HStack {
                    Spacer()
                    Button("Skip") {
                        completeOnboarding()
                    }
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(AppTheme.textSecondary)
                }
                .padding(.top, 16)
                .padding(.horizontal, 24)

                Spacer()

                // Hero Graphic
                let step = steps[currentPage]
                ZStack {
                    Circle()
                        .fill(AppTheme.surface1)
                        .frame(width: 140, height: 140)
                        .shadow(color: AppTheme.primaryGreen.opacity(0.2), radius: 20, x: 0, y: 8)

                    VStack(spacing: 4) {
                        Image(systemName: step.iconName)
                            .font(.system(size: 56))
                            .foregroundColor(AppTheme.primaryGreen)

                        StatusBadge(text: step.badgeText, color: AppTheme.primaryGreen)
                    }
                }
                .padding(.bottom, 12)

                // Title & Description
                VStack(spacing: 12) {
                    Text(step.title)
                        .font(.system(size: 28, weight: .bold, design: .default))
                        .foregroundColor(AppTheme.textPrimary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 16)

                    Text(step.description)
                        .font(.system(size: 16, weight: .regular, design: .default))
                        .foregroundColor(AppTheme.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                Spacer()

                // Page Indicator Dots
                HStack(spacing: 8) {
                    ForEach(0..<steps.count, id: \.self) { idx in
                        Capsule()
                            .fill(currentPage == idx ? AppTheme.primaryGreen : AppTheme.surface2)
                            .frame(width: currentPage == idx ? 24 : 8, height: 8)
                            .animation(.easeInOut(duration: 0.25), value: currentPage)
                    }
                }
                .padding(.bottom, 8)

                // "Next" / "Get Started" Green Pill Button (Height 56pt, Radius 16pt, Primary Green #49D87E)
                Button(action: {
                    if currentPage < steps.count - 1 {
                        withAnimation { currentPage += 1 }
                    } else {
                        completeOnboarding()
                    }
                }) {
                    Text(currentPage == steps.count - 1 ? "Get Started" : "Next")
                        .font(.system(size: 17, weight: .semibold, design: .default))
                        .foregroundColor(AppTheme.background)
                        .frame(maxWidth: .infinity)
                        .frame(height: 56)
                        .background(AppTheme.primaryGreen)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.radius16, style: .continuous))
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
        }
    }

    private func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        isPresented = false
    }
}
