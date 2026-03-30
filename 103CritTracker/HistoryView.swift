//
//  HistoryView.swift
//  103CritTracker
//

import SwiftUI

struct HistoryView: View {
    @ObservedObject var viewModel: CritTrackerViewModel
    @State private var selectedLog: CombatLog?

    var body: some View {
        NavigationStack {
            ZStack {
                if viewModel.combatLogs.isEmpty {
                    Text("No simulation logs yet. Run a simulation and tap “Save to history”.")
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(24)
                        .frame(maxWidth: .infinity)
                        .critGlassPanel()
                        .padding(.horizontal, 24)
                } else {
                    List {
                        ForEach(viewModel.combatLogs.sorted(by: { $0.date > $1.date })) { log in
                            CombatLogCard(log: log)
                                .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                                .listRowBackground(Color.clear)
                                .listRowSeparator(.hidden)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    selectedLog = log
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        viewModel.deleteLog(log)
                                    } label: {
                                        Label("Delete", systemImage: "trash")
                                    }
                                }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .critDepthBackground()
            .navigationTitle("Test history")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedLog) { log in
                NavigationStack {
                    LogDetailView(log: log)
                }
            }
        }
    }
}

struct LogDetailView: View {
    let log: CombatLog
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text(log.buildName)
                    .font(.title2.bold())
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.critNormal, .critNormal.opacity(0.8)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                Text(log.date.formatted(date: .long, time: .shortened))
                    .foregroundColor(.gray)
                    .font(.caption)

                if let notes = log.notes, !notes.isEmpty {
                    Text(notes)
                        .foregroundColor(.white)
                }

                Divider().background(Color.critNormal.opacity(0.3))

                Text("Hits")
                    .font(.headline)
                    .foregroundColor(.critNormal)

                ForEach(log.hits) { hit in
                    HStack {
                        Text(hit.timestamp.formatted(date: .omitted, time: .standard))
                            .font(.caption2)
                            .foregroundColor(.gray)
                        Text("\(hit.damage)")
                            .foregroundColor(hit.isCritical ? .critCritical : .critNormal)
                            .font(.body.monospacedDigit())
                        if hit.isCritical {
                            Text("CRIT")
                                .font(.caption2.bold())
                                .foregroundColor(.critCritical)
                        }
                        Spacer()
                    }
                    .padding(.vertical, 4)
                    .padding(.horizontal, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.white.opacity(0.04))
                    )
                }
            }
            .padding()
            .critGlassPanel()
        }
        .critDepthBackground()
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Done") { dismiss() }
                    .foregroundColor(.critNormal)
            }
        }
    }
}
