//
//  RemindersView.swift
//  103CritTracker
//

import SwiftUI
import UserNotifications

struct RemindersView: View {
    @Environment(\.dismiss) private var dismiss

    @AppStorage("crit_reminder_hour") private var reminderHour = 20
    @AppStorage("crit_reminder_minute") private var reminderMinute = 0
    @AppStorage("crit_reminder_on") private var reminderOn = false

    @State private var authStatus: UNAuthorizationStatus = .notDetermined

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    VStack(alignment: .leading, spacing: 16) {
                        Toggle("Daily reminder", isOn: $reminderOn)
                            .tint(.critNormal)
                            .onChange(of: reminderOn) { on in
                                Task {
                                    if on {
                                        let ok = await NotificationManager.shared.requestAuthorization()
                                        if ok {
                                            NotificationManager.shared.scheduleDailyReminder(hour: reminderHour, minute: reminderMinute)
                                        } else {
                                            reminderOn = false
                                        }
                                    } else {
                                        NotificationManager.shared.cancelDailyReminder()
                                    }
                                    refreshAuth()
                                }
                            }

                        DatePicker(
                            "Time",
                            selection: Binding(
                                get: {
                                    Calendar.current.date(from: DateComponents(hour: reminderHour, minute: reminderMinute)) ?? Date()
                                },
                                set: { date in
                                    let c = Calendar.current.dateComponents([.hour, .minute], from: date)
                                    reminderHour = c.hour ?? 20
                                    reminderMinute = c.minute ?? 0
                                    if reminderOn {
                                        NotificationManager.shared.scheduleDailyReminder(hour: reminderHour, minute: reminderMinute)
                                    }
                                }
                            ),
                            displayedComponents: .hourAndMinute
                        )
                        .tint(.critNormal)
                    }
                    .padding(18)
                    .critGlassPanel()

                    VStack(alignment: .leading, spacing: 8) {
                        Text("You can receive daily reminders to review your builds. Notifications require permission.")
                            .font(.footnote)
                            .foregroundColor(.gray)
                        Text("Status: \(authStatusDescription)")
                            .font(.caption2)
                            .foregroundColor(.critNormal.opacity(0.85))
                    }
                    .padding(.horizontal, 4)
                }
                .padding(16)
            }
            .critDepthBackground()
            .navigationTitle("Reminders")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(.critNormal)
                }
            }
            .onAppear {
                refreshAuth()
            }
        }
    }

    private var authStatusDescription: String {
        switch authStatus {
        case .authorized: return "Authorized"
        case .denied: return "Denied"
        case .notDetermined: return "Not determined"
        case .provisional: return "Provisional"
        case .ephemeral: return "Ephemeral"
        @unknown default: return "Unknown"
        }
    }

    private func refreshAuth() {
        NotificationManager.shared.refreshAuthorizationStatus { status in
            authStatus = status
        }
    }
}
