//
//  OnboardingView.swift
//  103CritTracker
//

import SwiftUI

struct OnboardingView: View {
    var onComplete: () -> Void

    @State private var page = 0

    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.03, green: 0.04, blue: 0.22),
                    Color.critBackground,
                    Color(red: 0.0, green: 0.0, blue: 0.08)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [Color.critNormal.opacity(0.14), Color.clear],
                center: .top,
                startRadius: 10,
                endRadius: 380
            )
            .ignoresSafeArea()

            VStack(spacing: 0) {
                HStack {
                    Spacer()
                    Button("Skip") {
                        onComplete()
                    }
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.critNormal)
                    .padding(.trailing, 8)
                }
                .padding(.top, 12)
                .padding(.horizontal, 16)

                TabView(selection: $page) {
                    onboardingPage(
                        icon: "function",
                        title: "Crit math, simplified",
                        text: "Enter base damage, crit chance, and multiplier. See average damage, max crit, and DPS instantly — tuned for RPG builds."
                    )
                    .tag(0)

                    onboardingPage(
                        icon: "hammer.fill",
                        title: "Builds & simulation",
                        text: "Save loadouts, stack buffs and debuffs, run hit simulations, and keep a history of your test runs — all on device."
                    )
                    .tag(1)

                    onboardingPage(
                        icon: "lock.shield.fill",
                        title: "Offline & private",
                        text: "No accounts required. Your builds stay on your phone. Optional daily reminders help you revisit your numbers."
                    )
                    .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .always))
                .tint(.critNormal)

                HStack(spacing: 16) {
                    if page > 0 {
                        Button {
                            withAnimation { page -= 1 }
                        } label: {
                            Text("Back")
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                        }
                        .buttonStyle(CritMutedOutlineButtonStyle())
                    }

                    Button {
                        if page < 2 {
                            withAnimation { page += 1 }
                        } else {
                            onComplete()
                        }
                    } label: {
                        Text(page < 2 ? "Next" : "Get started")
                            .font(.headline)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                    }
                    .buttonStyle(CritPrimaryButtonStyle())
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 28)
                .padding(.top, 8)
            }
        }
    }

    private func onboardingPage(icon: String, title: String, text: String) -> some View {
        VStack(spacing: 24) {
            Spacer(minLength: 20)

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.critNormal.opacity(0.35), Color.clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)

                Image(systemName: icon)
                    .font(.system(size: 64))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.critNormal, .critNormal.opacity(0.65)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .shadow(color: Color.critNormal.opacity(0.45), radius: 16, y: 4)
            }

            VStack(spacing: 12) {
                Text(title)
                    .font(.title2.bold())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.white, Color.white.opacity(0.88)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                Text(text)
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .foregroundColor(.gray)
                    .padding(.horizontal, 12)
            }

            Spacer(minLength: 40)
        }
        .padding(.horizontal, 8)
    }
}
