import SwiftUI

struct SettingsScreen: View {
    @EnvironmentObject var store: CaffeineStore
    @State private var dailyLimit: Double = 400
    @State private var sleepCutoff: Double = 22   // must match AppSettings default
    @State private var halfLife: Double = 5
    @State private var notificationsOn: Bool = true
    @State private var morningBriefingOn: Bool = true
    @State private var hydrationOn: Bool = true
    @State private var showResetAlert = false
    
    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Settings")
                        .font(AppFont.title(24))
                        .foregroundColor(AppTheme.textPrimary)
                    Spacer()
                }
                .padding(.horizontal, 16)
                .padding(.top, 60)
                .padding(.bottom, 16)
                
                VStack(spacing: 16) {
                    // Limits section
                    SettingsSection(title: "Intake Limits") {
                        VStack(spacing: 20) {
                            SettingsSlider(
                                label: "Daily Caffeine Limit",
                                value: $dailyLimit,
                                range: 100...800,
                                step: 25,
                                unit: "mg",
                                color: AppTheme.brand
                            )
                            Divider().background(AppTheme.border)
                            SettingsSlider(
                                label: "Sleep Cutoff Hour",
                                value: $sleepCutoff,
                                range: 10...22,
                                step: 1,
                                unit: ":00",
                                color: AppTheme.accentBlue,
                                formatter: { String(format: "%.0f:00", $0) }
                            )
                        }
                    }
                    
                    // Science section
                    SettingsSection(title: "Caffeine Science") {
                        SettingsSlider(
                            label: "Half-Life (hours)",
                            value: $halfLife,
                            range: 3...8,
                            step: 0.5,
                            unit: "hrs",
                            color: Color(hex: "A855F7")
                        )
                    }
                    
                    // Notifications
                    SettingsSection(title: "Notifications") {
                        VStack(spacing: 16) {
                            // master switch — disabling this dims the sub-options
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Enable Notifications")
                                        .font(AppFont.body(15))
                                        .foregroundColor(AppTheme.textPrimary)
                                    Text("Alerts when approaching your daily limit")
                                        .font(AppFont.caption(12))
                                        .foregroundColor(AppTheme.textMuted)
                                }
                                Spacer()
                                Toggle("", isOn: $notificationsOn)
                                    .tint(AppTheme.brand)
                            }
                            
                            Divider().background(AppTheme.border)
                            
                            // morning briefing sub-toggle
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Morning Briefing")
                                        .font(AppFont.body(15))
                                        .foregroundColor(notificationsOn ? AppTheme.textPrimary : AppTheme.textMuted)
                                    Text("Daily 8 AM summary of yesterday's intake")
                                        .font(AppFont.caption(12))
                                        .foregroundColor(AppTheme.textMuted)
                                }
                                Spacer()
                                Toggle("", isOn: $morningBriefingOn)
                                    .tint(AppTheme.brand)
                                    .disabled(!notificationsOn)
                                    .opacity(notificationsOn ? 1.0 : 0.4)
                            }
                            
                            Divider().background(AppTheme.border)
                            
                            // hydration reminders sub-toggle
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Hydration Reminders")
                                        .font(AppFont.body(15))
                                        .foregroundColor(notificationsOn ? AppTheme.textPrimary : AppTheme.textMuted)
                                    Text("3× daily water nudges at 10 AM, 1 PM, 4 PM")
                                        .font(AppFont.caption(12))
                                        .foregroundColor(AppTheme.textMuted)
                                }
                                Spacer()
                                Toggle("", isOn: $hydrationOn)
                                    .tint(AppTheme.accentBlue)
                                    .disabled(!notificationsOn)
                                    .opacity(notificationsOn ? 1.0 : 0.4)
                            }
                        }
                    }
                    
                    // About section
                    SettingsSection(title: "About") {
                        VStack(spacing: 0) {
                            AboutRow(label: "Version", value: "1.0.0")
                            Divider().background(AppTheme.border).padding(.vertical, 4)
                            AboutRow(label: "Daily Limit Source", value: "FDA Guideline")
                            Divider().background(AppTheme.border).padding(.vertical, 4)
                            AboutRow(label: "Half-Life Reference", value: "NIH Study")
                        }
                    }
                    
                    // Danger zone
                    SettingsSection(title: "Data") {
                        Button {
                            showResetAlert = true
                        } label: {
                            HStack {
                                Image(systemName: "trash")
                                    .foregroundColor(AppTheme.statusBad)
                                Text("Clear All Data")
                                    .font(AppFont.body(15))
                                    .foregroundColor(AppTheme.statusBad)
                                Spacer()
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 100)
            }
        }
        .background(AppTheme.bgPrimary)
        .onAppear {
            dailyLimit = store.settings.dailyLimit
            sleepCutoff = Double(store.settings.sleepCutoffHour)
            halfLife = store.settings.halfLifeHours
            notificationsOn = store.settings.notificationsEnabled
            morningBriefingOn = store.settings.morningBriefing
            hydrationOn = store.settings.hydrationReminders
        }
        .onChange(of: dailyLimit, perform: { val in
            store.settings.dailyLimit = val
            store.saveSettings()
        })
        .onChange(of: sleepCutoff, perform: { val in
            store.settings.sleepCutoffHour = Int(val)
            store.saveSettings()
        })
        .onChange(of: halfLife, perform: { val in
            store.settings.halfLifeHours = val
            store.saveSettings()
        })
        .onChange(of: notificationsOn, perform: { val in
            store.settings.notificationsEnabled = val
            store.saveSettings()
        })
        .onChange(of: morningBriefingOn, perform: { val in
            store.settings.morningBriefing = val
            store.saveSettings()
        })
        .onChange(of: hydrationOn, perform: { val in
            store.settings.hydrationReminders = val
            store.saveSettings()
        })
        .alert("Clear All Data?", isPresented: $showResetAlert) {
            Button("Cancel", role: .cancel) {}
            Button("Clear", role: .destructive) {
                store.entries.removeAll()
                store.wellnessLogs.removeAll()
                // Clear notification alert history so limit alerts fire fresh
                UserDefaults.standard.removeObject(forKey: "fired_limit_alerts")
                store.saveSettings()
            }
        } message: {
            Text("This will permanently delete all your caffeine entries. This action cannot be undone.")
        }
    }
}

// MARK: - Settings Section

struct SettingsSection<Content: View>: View {
    let title: String
    let content: () -> Content
    
    init(title: String, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.content = content
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(AppFont.caption(12))
                .foregroundColor(AppTheme.textMuted)
                .textCase(.uppercase)
                .kerning(0.8)
                .padding(.horizontal, 4)
            
            content()
                .padding(16)
                .background(AppTheme.bgCard)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(AppTheme.border, lineWidth: 1)
                )
        }
    }
}

// MARK: - Settings Slider

struct SettingsSlider: View {
    let label: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let unit: String
    let color: Color
    var formatter: ((Double) -> String)? = nil
    
    var displayValue: String {
        if let formatter = formatter {
            return formatter(value)
        }
        return String(format: "%.0f \(unit)", value)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(label)
                    .font(AppFont.body(15))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                Text(displayValue)
                    .font(AppFont.headline(14))
                    .foregroundColor(color)
                    .monospacedDigit()
            }
            Slider(value: $value, in: range, step: step)
                .tint(color)
            HStack {
                Text(String(format: "%.0f", range.lowerBound))
                    .font(AppFont.caption(10))
                    .foregroundColor(AppTheme.textMuted)
                Spacer()
                Text(String(format: "%.0f", range.upperBound))
                    .font(AppFont.caption(10))
                    .foregroundColor(AppTheme.textMuted)
            }
        }
    }
}

// MARK: - About Row

struct AboutRow: View {
    let label: String
    let value: String
    
    var body: some View {
        HStack {
            Text(label)
                .font(AppFont.body(14))
                .foregroundColor(AppTheme.textSecondary)
            Spacer()
            Text(value)
                .font(AppFont.caption(13))
                .foregroundColor(AppTheme.textMuted)
        }
        .padding(.vertical, 2)
    }
}
