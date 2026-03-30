//
//  SettingsView.swift
//  103CritTracker
//

import StoreKit
import SwiftUI
import UIKit

struct SettingsView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    settingsSection(title: "SUPPORT") {
                        settingsButton(
                            title: "Rate us",
                            subtitle: "Enjoying the app? Leave a rating.",
                            icon: "star.fill",
                            iconColor: .critNormal
                        ) {
                            rateApp()
                        }

                        settingsButton(
                            title: "Privacy policy",
                            subtitle: "How we handle your data.",
                            icon: "hand.raised.fill",
                            iconColor: .critNormal
                        ) {
                            openPrivacyPolicy()
                        }

                        settingsButton(
                            title: "Terms of use",
                            subtitle: "Rules for using the app.",
                            icon: "doc.text.fill",
                            iconColor: .critCritical
                        ) {
                            openTerms()
                        }
                    }
                }
                .padding(16)
            }
            .critDepthBackground()
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
        }
    }

    private func settingsSection(title: String, @ViewBuilder content: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 12, weight: .bold, design: .monospaced))
                .foregroundColor(.critNormal.opacity(0.85))
                .tracking(1.2)

            VStack(spacing: 12) {
                content()
            }
        }
    }

    private func settingsButton(
        title: String,
        subtitle: String,
        icon: String,
        iconColor: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(alignment: .center, spacing: 14) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [iconColor, iconColor.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(iconColor.opacity(0.18))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(iconColor.opacity(0.35), lineWidth: 1)
                    )

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                }

                Spacer(minLength: 8)

                Image(systemName: "chevron.right")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.critNormal.opacity(0.6))
            }
            .padding(16)
            .critGlassPanel()
        }
        .buttonStyle(.plain)
    }

    private func openPrivacyPolicy() {
        if let url = URL(string: "https://www.termsfeed.com/live/87c8d767-4f44-4546-a0f9-85b7460b90f1") {
            UIApplication.shared.open(url)
        }
    }

    private func openTerms() {
        if let url = URL(string: "https://www.termsfeed.com/live/52052037-82f4-4b69-9e3d-af84a35b61d0") {
            UIApplication.shared.open(url)
        }
    }

    private func rateApp() {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
            SKStoreReviewController.requestReview(in: windowScene)
        }
    }
}
