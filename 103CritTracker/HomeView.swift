//
//  HomeView.swift
//  103CritTracker
//

import SwiftUI

private enum MainTab: Int {
    case home = 0
    case calculator = 1
    case builds = 2
    case compare = 3
    case history = 4
    case stats = 5
    case settings = 6
}

struct HomeView: View {
    @ObservedObject var viewModel: CritTrackerViewModel
    @Binding var selectedTab: Int

    private var topBuild: Build? { viewModel.topBuilds.first }
    private var recentLogs: [CombatLog] {
        Array(viewModel.combatLogs.sorted { $0.date > $1.date }.prefix(4))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    headerSection
                    metricsRow
                    primaryAction
                    quickActionsGrid
                    if let build = topBuild {
                        topBuildSection(build)
                    }
                    if !recentLogs.isEmpty {
                        recentActivitySection
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 28)
            }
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
                        colors: [Color.critNormal.opacity(0.11), Color.critCritical.opacity(0.04), Color.clear],
                        center: UnitPoint(x: 0.5, y: 0.0),
                        startRadius: 20,
                        endRadius: 520
                    )
                    TerminalGridOverlay()
                        .opacity(0.35)
                    LinearGradient(
                        colors: [Color.critNormal.opacity(0.08), .clear],
                        startPoint: .top,
                        endPoint: UnitPoint(x: 0.5, y: 0.55)
                    )
                }
                .ignoresSafeArea()
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text(timeString)
                        .font(.system(.caption, design: .monospaced))
                        .foregroundColor(.critNormal.opacity(0.85))
                }
            }
        }
    }

    private var timeString: String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd  HH:mm"
        return f.string(from: Date())
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("COMMAND CENTER")
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .tracking(3)
                .foregroundColor(.critNormal.opacity(0.9))

            Text("Critical damage lab")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            Text("Tune builds, simulate hits, compare loadouts — all offline.")
                .font(.subheadline)
                .foregroundColor(.gray)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.top, 8)
    }

    private var metricsRow: some View {
        HStack(spacing: 12) {
            HomeMetricTile(
                title: "BUILDS",
                value: "\(viewModel.builds.count)",
                icon: "hammer.fill",
                accent: .critNormal
            ) {
                selectedTab = MainTab.builds.rawValue
            }
            HomeMetricTile(
                title: "TESTS",
                value: "\(viewModel.combatLogs.count)",
                icon: "target",
                accent: .critNormal
            ) {
                selectedTab = MainTab.history.rawValue
            }
            HomeMetricTile(
                title: "TOP DPS",
                value: topBuild.map { "\($0.damagePerSecond)" } ?? "—",
                icon: "bolt.fill",
                accent: .critCritical
            ) {
                selectedTab = MainTab.stats.rawValue
            }
        }
    }

    private var primaryAction: some View {
        Button {
            selectedTab = MainTab.calculator.rawValue
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 6) {
                    Text("Open calculator")
                        .font(.headline)
                        .foregroundColor(.critBackground)
                    Text("Edit stats · run simulation")
                        .font(.caption)
                        .foregroundColor(.critBackground.opacity(0.75))
                }
                Spacer()
                Image(systemName: "chevron.right.circle.fill")
                    .font(.title2)
                    .foregroundColor(.critBackground.opacity(0.9))
            }
            .padding(18)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.critNormal,
                                    Color.critNormal.opacity(0.78),
                                    Color.critNormal.opacity(0.55)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.35), Color.clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.white.opacity(0.28), lineWidth: 1)
            )
            .shadow(color: Color.critNormal.opacity(0.5), radius: 18, y: 8)
            .shadow(color: Color.black.opacity(0.35), radius: 10, y: 6)
        }
        .buttonStyle(.plain)
    }

    private var quickActionsGrid: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionTitle("QUICK ACCESS")

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                HomeQuickActionTile(
                    title: "Builds",
                    subtitle: "Loadouts",
                    icon: "square.stack.3d.up.fill",
                    color: .critNormal
                ) {
                    selectedTab = MainTab.builds.rawValue
                }
                HomeQuickActionTile(
                    title: "Compare",
                    subtitle: "Side by side",
                    icon: "arrow.left.arrow.right",
                    color: .critCritical
                ) {
                    selectedTab = MainTab.compare.rawValue
                }
                HomeQuickActionTile(
                    title: "History",
                    subtitle: "Saved runs",
                    icon: "clock.arrow.circlepath",
                    color: .critNormal
                ) {
                    selectedTab = MainTab.history.rawValue
                }
                HomeQuickActionTile(
                    title: "Statistics",
                    subtitle: "Charts & tops",
                    icon: "chart.bar.fill",
                    color: .critNormal
                ) {
                    selectedTab = MainTab.stats.rawValue
                }
                HomeQuickActionTile(
                    title: "Settings",
                    subtitle: "Rate · Privacy · Terms",
                    icon: "gearshape.fill",
                    color: .critNormal
                ) {
                    selectedTab = MainTab.settings.rawValue
                }
            }
        }
    }

    private func topBuildSection(_ build: Build) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                sectionTitle("TOP DPS BUILD")
                Spacer()
                Button("Open") {
                    viewModel.selectedBuild = build
                    selectedTab = MainTab.calculator.rawValue
                }
                .font(.caption.bold())
                .foregroundColor(.critNormal)
            }

            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Image(systemName: build.damageType.icon)
                        .foregroundColor(.critNormal)
                    Text(build.name)
                        .font(.headline)
                        .foregroundColor(.white)
                    Spacer()
                    Text(build.damageType.rawValue)
                        .font(.caption2)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.critNormal.opacity(0.2))
                        .foregroundColor(.critNormal)
                        .clipShape(Capsule())
                }

                HStack(spacing: 20) {
                    labelValue("DPS", "\(build.damagePerSecond)", .critNormal)
                    labelValue("Avg", "\(build.averageDamage)", .critNormal)
                    labelValue("Max crit", "\(build.maxPossibleDamage)", .critCritical)
                }
            }
            .padding(16)
            .critGlassPanel()
        }
    }

    private func labelValue(_ title: String, _ value: String, _ valueColor: Color) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(.system(size: 10, weight: .semibold, design: .monospaced))
                .foregroundColor(.gray)
            Text(value)
                .font(.system(.subheadline, design: .rounded).weight(.semibold))
                .foregroundColor(valueColor)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var recentActivitySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                sectionTitle("RECENT ACTIVITY")
                Spacer()
                Button("See all") {
                    selectedTab = MainTab.history.rawValue
                }
                .font(.caption.bold())
                .foregroundColor(.critNormal)
            }

            VStack(spacing: 0) {
                ForEach(Array(recentLogs.enumerated()), id: \.element.id) { index, log in
                    Button {
                        selectedTab = MainTab.history.rawValue
                    } label: {
                        HomeRecentLogRow(log: log)
                    }
                    .buttonStyle(.plain)
                    if index < recentLogs.count - 1 {
                        Divider()
                            .background(Color.critNormal.opacity(0.2))
                            .padding(.vertical, 8)
                    }
                }
            }
            .padding(14)
            .critGlassPanel()
        }
    }

    private func sectionTitle(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 12, weight: .bold, design: .monospaced))
            .foregroundColor(.critNormal.opacity(0.85))
            .tracking(1.5)
    }
}

// MARK: - Subviews

private struct HomeMetricTile: View {
    let title: String
    let value: String
    let icon: String
    let accent: Color
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 8) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(accent)
                Text(title)
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(.gray)
                Text(value)
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundColor(.white)
                    .minimumScaleFactor(0.8)
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .critGlassPanel(cornerRadius: 14, accent: accent)
        }
        .buttonStyle(.plain)
    }
}

private struct HomeQuickActionTile: View {
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
    var action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(
                        LinearGradient(
                            colors: [color, color.opacity(0.75)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 44, height: 44)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [color.opacity(0.28), color.opacity(0.08)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(color.opacity(0.35), lineWidth: 1)
                    )
                    .shadow(color: color.opacity(0.25), radius: 6, y: 3)

                Text(title)
                    .font(.headline)
                    .foregroundColor(.white)
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(14)
            .critGlassPanel(cornerRadius: 16, accent: color)
        }
        .buttonStyle(.plain)
    }
}

private struct HomeRecentLogRow: View {
    let log: CombatLog

    private var totalDamage: Int {
        log.hits.reduce(0) { $0 + $1.damage }
    }

    private var critCount: Int {
        log.hits.filter(\.isCritical).count
    }

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(log.buildName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Text(log.date.formatted(date: .abbreviated, time: .shortened))
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(totalDamage)")
                    .font(.system(.subheadline, design: .monospaced).weight(.bold))
                    .foregroundColor(.critNormal)
                Text("\(log.hits.count) hits · \(critCount) crits")
                    .font(.caption2)
                    .foregroundColor(.critCritical.opacity(0.9))
            }
        }
    }
}

private struct TerminalGridOverlay: View {
    private let spacing: CGFloat = 24

    var body: some View {
        Canvas { context, size in
            var path = Path()
            var x: CGFloat = 0
            while x <= size.width {
                path.move(to: CGPoint(x: x, y: 0))
                path.addLine(to: CGPoint(x: x, y: size.height))
                x += spacing
            }
            var y: CGFloat = 0
            while y <= size.height {
                path.move(to: CGPoint(x: 0, y: y))
                path.addLine(to: CGPoint(x: size.width, y: y))
                y += spacing
            }
            context.stroke(path, with: .color(Color.critNormal.opacity(0.12)), lineWidth: 0.5)
        }
    }
}
