import SwiftUI

// The wellness log sheet lets users rate their sleep and energy levels.
// We store it against the current date and later use it to show
// correlations between caffeine habits and how the user feels.

struct WellnessLogSheet: View {
    @EnvironmentObject var store: CaffeineStore
    @Binding var isPresented: Bool

    // pre-fill today's existing log if it exists
    @State private var sleepQuality: Int    = 0
    @State private var morningEnergy: Int   = 0
    @State private var afternoonEnergy: Int = 0
    @State private var notes: String        = ""
    @State private var savePressed          = false

    private let today = Calendar.current.startOfDay(for: Date())

    // yesterday's caffeine — shown as context so the user
    // can see what they're rating themselves against
    private var yesterdayMg: Double {
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: Date())!
        return store.totalCaffeine(for: yesterday)
    }

    var body: some View {
        NavigationView {
            ZStack {
                AppTheme.bgSecondary.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 0) {
                        // drag handle
                        RoundedRectangle(cornerRadius: 3)
                            .fill(AppTheme.border)
                            .frame(width: 36, height: 4)
                            .padding(.top, 12)
                            .padding(.bottom, 20)

                        VStack(spacing: 20) {

                            // ── CONTEXT CARD ──────────────────────────────
                            if yesterdayMg > 0 {
                                HStack(spacing: 14) {
                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(AppTheme.brand.opacity(0.12))
                                            .frame(width: 40, height: 40)
                                        Text("☕")
                                            .font(.system(size: 20))
                                    }
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("Yesterday's caffeine")
                                            .font(AppFont.caption(11))
                                            .foregroundColor(AppTheme.textMuted)
                                        Text(String(format: "%.0f mg", yesterdayMg))
                                            .font(AppFont.headline(16))
                                            .foregroundColor(AppTheme.brand)
                                    }
                                    Spacer()
                                    Text(yesterdayMg > store.settings.dailyLimit
                                         ? "Over limit"
                                         : yesterdayMg > store.settings.dailyLimit * 0.75
                                             ? "Moderate"
                                             : "Under limit")
                                        .font(AppFont.caption(11))
                                        .foregroundColor(yesterdayMg > store.settings.dailyLimit
                                            ? AppTheme.statusBad
                                            : yesterdayMg > store.settings.dailyLimit * 0.75
                                                ? AppTheme.statusWarn
                                                : AppTheme.statusGood)
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 5)
                                        .background((yesterdayMg > store.settings.dailyLimit
                                            ? AppTheme.statusBad
                                            : yesterdayMg > store.settings.dailyLimit * 0.75
                                                ? AppTheme.statusWarn
                                                : AppTheme.statusGood).opacity(0.12))
                                        .clipShape(Capsule())
                                }
                                .padding(14)
                                .background(AppTheme.bgCard)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppTheme.border, lineWidth: 1))
                                .padding(.horizontal, 16)
                            }

                            // ── SLEEP QUALITY ─────────────────────────────
                            WellnessSection(
                                icon: "moon.stars.fill",
                                iconColor: Color(hex: "818CF8"),
                                title: "Last Night's Sleep",
                                subtitle: "How well did you sleep?"
                            ) {
                                StarRating(value: $sleepQuality, labels: [
                                    "Awful", "Poor", "Okay", "Good", "Great"
                                ])
                            }

                            // ── MORNING ENERGY ────────────────────────────
                            WellnessSection(
                                icon: "sunrise.fill",
                                iconColor: AppTheme.brand,
                                title: "Morning Energy",
                                subtitle: "How do you feel this morning?"
                            ) {
                                StarRating(value: $morningEnergy, labels: [
                                    "Exhausted", "Low", "Okay", "Energised", "Amazing"
                                ])
                            }

                            // ── AFTERNOON ENERGY ──────────────────────────
                            WellnessSection(
                                icon: "sun.max.fill",
                                iconColor: AppTheme.statusWarn,
                                title: "Afternoon Energy",
                                subtitle: "How are you feeling mid-afternoon?"
                            ) {
                                StarRating(value: $afternoonEnergy, labels: [
                                    "Crashing", "Low", "Steady", "Good", "Buzzing"
                                ])
                            }

                            // ── NOTES ─────────────────────────────────────
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Notes (optional)")
                                    .font(AppFont.caption(11))
                                    .foregroundColor(AppTheme.textMuted)
                                    .textCase(.uppercase)
                                    .kerning(0.6)
                                    .padding(.horizontal, 16)

                                ZStack(alignment: .topLeading) {
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(AppTheme.bgCard)
                                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(AppTheme.border, lineWidth: 1))
                                        .frame(minHeight: 80)

                                    if notes.isEmpty {
                                        Text("e.g. felt jittery after cold brew, slept through alarms…")
                                            .font(AppFont.body(13))
                                            .foregroundColor(AppTheme.textMuted.opacity(0.6))
                                            .padding(12)
                                    }

                                    TextEditor(text: $notes)
                                        .font(AppFont.body(14))
                                        .foregroundColor(AppTheme.textPrimary)
                                        .background(Color.clear)
                                        .frame(minHeight: 80)
                                        .padding(8)
                                }
                                .padding(.horizontal, 16)
                            }

                            // ── SAVE BUTTON ───────────────────────────────
                            Button {
                                savePressed = true
                                UIImpactFeedbackGenerator(style: .medium).impactOccurred()

                                var log = store.wellnessLog(for: today) ?? WellnessLog(date: today)
                                if sleepQuality   > 0 { log.sleepQuality   = sleepQuality }
                                if morningEnergy  > 0 { log.morningEnergy  = morningEnergy }
                                if afternoonEnergy > 0 { log.afternoonEnergy = afternoonEnergy }
                                if !notes.isEmpty      { log.notes          = notes }

                                store.saveWellnessLog(log)

                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                                    savePressed = false
                                    isPresented = false
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 14, weight: .bold))
                                    Text("Save Today's Log")
                                        .font(AppFont.headline(15))
                                }
                                .foregroundColor(.black)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        colors: [AppTheme.brand, AppTheme.brandDark],
                                        startPoint: .leading, endPoint: .trailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                                .shadow(color: AppTheme.brand.opacity(0.3), radius: 10, y: 4)
                                .scaleEffect(savePressed ? 0.97 : 1.0)
                                .animation(.spring(response: 0.2), value: savePressed)
                            }
                            .padding(.horizontal, 16)
                            .padding(.bottom, 40)
                        }
                    }
                }
            }
            .navigationTitle("How are you feeling?")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { isPresented = false }
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            // pre-fill any existing log for today
            if let existing = store.wellnessLog(for: today) {
                sleepQuality    = existing.sleepQuality    ?? 0
                morningEnergy   = existing.morningEnergy   ?? 0
                afternoonEnergy = existing.afternoonEnergy ?? 0
                notes           = existing.notes           ?? ""
            }
        }
    }
}

// MARK: - Section Wrapper

private struct WellnessSection<Content: View>: View {
    let icon: String
    let iconColor: Color
    let title: String
    let subtitle: String
    let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 10) {
                ZStack {
                    RoundedRectangle(cornerRadius: 9)
                        .fill(iconColor.opacity(0.15))
                        .frame(width: 34, height: 34)
                    Image(systemName: icon)
                        .font(.system(size: 15))
                        .foregroundColor(iconColor)
                }
                VStack(alignment: .leading, spacing: 1) {
                    Text(title)
                        .font(AppFont.headline(14))
                        .foregroundColor(AppTheme.textPrimary)
                    Text(subtitle)
                        .font(AppFont.caption(11))
                        .foregroundColor(AppTheme.textMuted)
                }
            }

            content()
        }
        .padding(16)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppTheme.border, lineWidth: 1))
        .padding(.horizontal, 16)
    }
}

// MARK: - Star Rating

struct StarRating: View {
    @Binding var value: Int
    let labels: [String]   // one label per star (1–5)

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 10) {
                ForEach(1...5, id: \.self) { star in
                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.6)) {
                            value = (value == star) ? 0 : star  // tap same star to deselect
                        }
                        UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    } label: {
                        Image(systemName: star <= value ? "star.fill" : "star")
                            .font(.system(size: 28))
                            .foregroundColor(star <= value ? AppTheme.brand : AppTheme.border)
                            .scaleEffect(star <= value ? 1.08 : 1.0)
                    }
                    .buttonStyle(.plain)
                }
            }

            // label for the selected star count
            if value > 0, let label = labels[safe: value - 1] {
                Text(label)
                    .font(AppFont.caption(12))
                    .foregroundColor(AppTheme.brand)
                    .transition(.opacity.combined(with: .scale))
            } else {
                Text("Tap to rate")
                    .font(AppFont.caption(12))
                    .foregroundColor(AppTheme.textMuted)
            }
        }
    }
}

// MARK: - Safe Collection Access

private extension Collection {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
