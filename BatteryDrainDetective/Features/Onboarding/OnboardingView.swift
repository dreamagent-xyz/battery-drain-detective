//
//  OnboardingView.swift
//  BatteryDrainDetective
//
//  Production-Grade iOS Battery Diagnostics App
//  Strictly uses Apple Public APIs only.
//

import SwiftUI

public struct OnboardingView: View {
    @Binding public var isPresented: Bool
    @State private var currentPage = 0

    public init(isPresented: Binding<Bool>) {
        self._isPresented = isPresented
    }

    public var body: some View {
        VStack(spacing: 24) {
            HStack {
                Spacer()
                Button("Skip") {
                    completeOnboarding()
                }
                .font(.subheadline)
                .foregroundColor(.secondary)
            }
            .padding(.top, 16)
            .padding(.horizontal, 24)

            TabView(selection: $currentPage) {
                ForEach(0..<OnboardingData.pages.count, id: \.self) { index in
                    let page = OnboardingData.pages[index]
                    pageContent(page)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .always))

            VStack(spacing: 12) {
                if currentPage == OnboardingData.pages.count - 1 {
                    Button(action: completeOnboarding) {
                        HStack {
                            Spacer()
                            Text("Get Started")
                                .font(.headline)
                            Spacer()
                        }
                        .padding(16)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                    }
                } else {
                    Button(action: {
                        withAnimation {
                            currentPage += 1
                        }
                    }) {
                        HStack {
                            Spacer()
                            Text("Continue")
                                .font(.headline)
                            Spacer()
                        }
                        .padding(16)
                        .background(Color.accentColor)
                        .foregroundColor(.white)
                        .clipShape(RoundedRectangle(cornerRadius: AppTheme.cornerRadius))
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 24)
        }
        .background(AppTheme.screenBackground)
    }

    private func pageContent(_ page: OnboardingPage) -> some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: page.iconName)
                .font(.system(size: 70))
                .foregroundColor(page.iconColor)
                .padding(24)
                .background(page.iconColor.opacity(0.15))
                .clipShape(Circle())

            Text(page.title)
                .font(.system(.title, design: .rounded))
                .fontWeight(.bold)
                .multilineTextAlignment(.center)
                .padding(.horizontal)

            Text(page.subtitle)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)

            VStack(alignment: .leading, spacing: 12) {
                ForEach(page.bullets, id: \.self) { bullet in
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(page.iconColor)
                            .font(.caption)
                            .padding(.top, 2)
                        Text(bullet)
                            .font(.caption)
                            .foregroundColor(.primary)
                    }
                }
            }
            .padding(16)
            .background(AppTheme.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .padding(.horizontal, 24)

            Spacer()
        }
    }

    private func completeOnboarding() {
        UserDefaults.standard.set(true, forKey: "hasCompletedOnboarding")
        isPresented = false
    }
}
