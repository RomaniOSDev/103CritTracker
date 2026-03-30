//
//  CritVisualStyle.swift
//  103CritTracker
//

import SwiftUI

enum CritLayout {
    static let panelRadius: CGFloat = 16
    static let controlRadius: CGFloat = 12
    static let compactRadius: CGFloat = 10
}

// MARK: - Glass panels (depth + gradient border)

struct CritGlassPanelModifier: ViewModifier {
    var cornerRadius: CGFloat = CritLayout.panelRadius
    var accent: Color = .critNormal

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.12),
                                    Color.white.opacity(0.045),
                                    Color.black.opacity(0.32)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.08), Color.clear],
                                startPoint: .top,
                                endPoint: UnitPoint(x: 0.5, y: 0.42)
                            )
                        )
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    accent.opacity(0.55),
                                    accent.opacity(0.12),
                                    Color.black.opacity(0.5)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                }
            )
            .shadow(color: accent.opacity(0.24), radius: 14, x: 0, y: 8)
            .shadow(color: Color.black.opacity(0.5), radius: 12, x: 0, y: 6)
    }
}

struct CritDepthBackgroundModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background {
                ZStack {
                    LinearGradient(
                        colors: [
                            Color(red: 0.03, green: 0.04, blue: 0.2),
                            Color.critBackground,
                            Color(red: 0.0, green: 0.0, blue: 0.07)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                    RadialGradient(
                        colors: [
                            Color.critNormal.opacity(0.1),
                            Color.critCritical.opacity(0.04),
                            Color.clear
                        ],
                        center: UnitPoint(x: 0.5, y: 0.0),
                        startRadius: 20,
                        endRadius: 520
                    )
                }
                .ignoresSafeArea()
            }
    }
}

struct CritInsetTileModifier: ViewModifier {
    var accent: Color = .critNormal
    var cornerRadius: CGFloat = CritLayout.compactRadius

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.black.opacity(0.35),
                                    Color.white.opacity(0.04)
                                ],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                    RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                        .stroke(accent.opacity(0.28), lineWidth: 1)
                }
            )
            .shadow(color: Color.black.opacity(0.35), radius: 6, x: 0, y: 3)
    }
}

extension View {
    func critGlassPanel(cornerRadius: CGFloat = CritLayout.panelRadius, accent: Color = .critNormal) -> some View {
        modifier(CritGlassPanelModifier(cornerRadius: cornerRadius, accent: accent))
    }

    func critDangerPanel(cornerRadius: CGFloat = CritLayout.panelRadius) -> some View {
        modifier(CritGlassPanelModifier(cornerRadius: cornerRadius, accent: .critCritical))
    }

    func critDepthBackground() -> some View {
        modifier(CritDepthBackgroundModifier())
    }

    func critInsetTile(accent: Color = .critNormal, cornerRadius: CGFloat = CritLayout.compactRadius) -> some View {
        modifier(CritInsetTileModifier(accent: accent, cornerRadius: cornerRadius))
    }
}

// MARK: - Primary / danger buttons

struct CritPrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: CritLayout.controlRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.critNormal,
                                    Color.critNormal.opacity(0.78),
                                    Color.critNormal.opacity(0.58)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    RoundedRectangle(cornerRadius: CritLayout.controlRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.28), Color.clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                }
            )
            .foregroundColor(.critBackground)
            .clipShape(RoundedRectangle(cornerRadius: CritLayout.controlRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: CritLayout.controlRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.22), lineWidth: 1)
            )
            .shadow(color: Color.critNormal.opacity(configuration.isPressed ? 0.12 : 0.4), radius: configuration.isPressed ? 4 : 14, x: 0, y: 5)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct CritDangerButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: CritLayout.controlRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.critCritical,
                                    Color.critCritical.opacity(0.82),
                                    Color(red: 0.55, green: 0, blue: 0)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    RoundedRectangle(cornerRadius: CritLayout.controlRadius, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.22), Color.clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                }
            )
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: CritLayout.controlRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: CritLayout.controlRadius, style: .continuous)
                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
            )
            .shadow(color: Color.critCritical.opacity(configuration.isPressed ? 0.12 : 0.45), radius: configuration.isPressed ? 4 : 14, x: 0, y: 5)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

struct CritMutedOutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background(
                RoundedRectangle(cornerRadius: CritLayout.controlRadius, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.critNormal.opacity(0.22),
                                Color.critNormal.opacity(0.1)
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: CritLayout.controlRadius, style: .continuous)
                    .stroke(Color.critNormal.opacity(0.45), lineWidth: 1)
            )
            .foregroundColor(.critNormal)
            .shadow(color: Color.black.opacity(0.25), radius: 6, y: 3)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
    }
}
