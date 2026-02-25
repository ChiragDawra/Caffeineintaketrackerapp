import SwiftUI

struct HomeScreen: View {
    @EnvironmentObject var store: CaffeineStore
    @Binding var showAddSheet: Bool

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                HomeHeader()

                VStack(spacing: 16) {
                    TodayGaugeCard()

                    HStack(spacing: 12) {
                        QuickStatCard(
                            icon: "bolt.fill",
                            label: "Active Now",
                            value: String(format: "%.0f mg", store.currentCaffeineLevel),
                            color: AppTheme.brandDark
                        )
                        QuickStatCard(
                            icon: "clock.fill",
                            label: "Last Intake",
                            value: store.lastEntryTime ?? "—",
                            color: AppTheme.accentBlue
                        )
                    }

                    WeeklyChartCard()

                    TodayLogSection(showAddSheet: $showAddSheet)
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 120)
            }
        }
        .background(AppTheme.bgPrimary)
    }
}

// MARK: - Header

struct HomeHeader: View {
    @EnvironmentObject var store: CaffeineStore

    var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour < 12 { return "Good Morning ☀️" }
        if hour < 17 { return "Good Afternoon 🌤️" }
        return "Good Evening 🌙"
    }

    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting)
                    .font(AppFont.caption(13))
                    .foregroundColor(AppTheme.textSecondary)
                Text("Caffeine Tracker")
                    .font(AppFont.title(26))
                    .foregroundColor(AppTheme.textPrimary)
            }
            Spacer()
            StatusPill(color: store.statusColor, label: store.statusLabel)
        }
        .padding(.horizontal, 16)
        .padding(.top, 60)
        .padding(.bottom, 16)
    }
}

struct StatusPill: View {
    let color: Color
    let label: String

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(color)
                .frame(width: 7, height: 7)
                .overlay(
                    Circle()
                        .stroke(color.opacity(0.3), lineWidth: 4)
                        .scaleEffect(1.5)
                )
            Text(label)
                .font(AppFont.caption(12))
                .foregroundColor(color)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 7)
        .background(color.opacity(0.12))
        .clipShape(Capsule())
        .overlay(Capsule().stroke(color.opacity(0.25), lineWidth: 1))
    }
}

// MARK: - Today Gauge Card

struct TodayGaugeCard: View {
    @EnvironmentObject var store: CaffeineStore
    @State private var animateRing = false

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                // Glow background
                Circle()
                    .fill(store.statusColor.opacity(0.04))
                    .frame(width: 220, height: 220)

                // Background track
                Circle()
                    .stroke(AppTheme.bgTertiary, lineWidth: 18)
                    .frame(width: 190, height: 190)

                // Progress arc
                Circle()
                    .trim(from: 0, to: animateRing ? CGFloat(store.dailyLimitProgress) : 0)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: [
                                store.statusColor.opacity(0.4),
                                store.statusColor
                            ]),
                            center: .center,
                            startAngle: .degrees(-90),
                            endAngle: .degrees(270)
                        ),
                        style: StrokeStyle(lineWidth: 18, lineCap: .round)
                    )
                    .frame(width: 190, height: 190)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 1.0), value: animateRing)

                // Tick marks
                ForEach(0..<12) { i in
                    Rectangle()
                        .fill(AppTheme.border)
                        .frame(width: 2, height: 6)
                        .offset(y: -102)
                        .rotationEffect(.degrees(Double(i) * 30))
                }

                // Center content
                VStack(spacing: 2) {
                    Text(String(format: "%.0f", store.todayTotal))
                        .font(.system(size: 48, weight: .bold, design: .rounded))
                        .foregroundColor(AppTheme.textPrimary)
                        .monospacedDigit()
                    Text("mg today")
                        .font(AppFont.caption(12))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
            .onAppear { animateRing = true }

            // Stats row
            HStack(spacing: 0) {
                GaugeStatItem(
                    label: "Daily Limit",
                    value: String(format: "%.0f mg", store.settings.dailyLimit),
                    color: AppTheme.textMuted
                )
                Divider()
                    .background(AppTheme.border)
                    .frame(height: 30)
                GaugeStatItem(
                    label: "Remaining",
                    value: String(format: "%.0f mg", max(0, store.settings.dailyLimit - store.todayTotal)),
                    color: store.statusColor
                )
                Divider()
                    .background(AppTheme.border)
                    .frame(height: 30)
                GaugeStatItem(
                    label: "Entries",
                    value: "\(store.todayEntries.count)",
                    color: AppTheme.accentBlue
                )
            }
            .padding(.horizontal, 8)

            // Progress bar
            VStack(spacing: 6) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 5)
                            .fill(AppTheme.bgTertiary)
                            .frame(height: 8)
                        RoundedRectangle(cornerRadius: 5)
                            .fill(
                                LinearGradient(
                                    colors: [store.statusColor.opacity(0.6), store.statusColor],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(width: geo.size.width * CGFloat(store.dailyLimitProgress), height: 8)
                            .animation(.easeOut(duration: 0.8), value: store.dailyLimitProgress)
                    }
                }
                .frame(height: 8)
                HStack {
                    Text("0").font(AppFont.caption(10)).foregroundColor(AppTheme.textMuted)
                    Spacer()
                    Text(String(format: "%.0f mg", store.settings.dailyLimit))
                        .font(AppFont.caption(10)).foregroundColor(AppTheme.textMuted)
                }
            }
        }
        .padding(24)
        .background(
            ZStack {
                AppTheme.bgCard
                // Subtle gradient accent
                LinearGradient(
                    colors: [store.statusColor.opacity(0.05), .clear],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            }
        )
        .clipShape(RoundedRectangle(cornerRadius: 22))
        .overlay(
            RoundedRectangle(cornerRadius: 22)
                .stroke(store.statusColor.opacity(0.15), lineWidth: 1.5)
        )
    }
}

struct GaugeStatItem: View {
    let label: String
    let value: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(AppFont.headline(14))
                .foregroundColor(color)
                .monospacedDigit()
            Text(label)
                .font(AppFont.caption(10))
                .foregroundColor(AppTheme.textMuted)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Quick Stat Card

struct QuickStatCard: View {
    let icon: String
    let label: String
    let value: String
    let color: Color

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(color.opacity(0.15))
                    .frame(width: 42, height: 42)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(label)
                    .font(AppFont.caption(11))
                    .foregroundColor(AppTheme.textMuted)
                Text(value)
                    .font(AppFont.headline(15))
                    .foregroundColor(AppTheme.textPrimary)
                    .monospacedDigit()
            }
            Spacer()
        }
        .padding(14)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(AppTheme.border, lineWidth: 1)
        )
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Weekly Chart Card

struct WeeklyChartCard: View {
    @EnvironmentObject var store: CaffeineStore
    @State private var animateBars = false

    var weekData: [(day: String, amount: Double)] {
        store.weeklyData()
    }

    var maxAmount: Double {
        max(weekData.map { $0.amount }.max() ?? 1, store.settings.dailyLimit)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Weekly Overview")
                        .font(AppFont.headline(16))
                        .foregroundColor(AppTheme.textPrimary)
                    Text("Last 7 days")
                        .font(AppFont.caption(11))
                        .foregroundColor(AppTheme.textMuted)
                }
                Spacer()
                // Week total badge
                let weekTotal = weekData.reduce(0) { $0 + $1.amount }
                Text(String(format: "%.0f mg total", weekTotal))
                    .font(AppFont.caption(11))
                    .foregroundColor(AppTheme.brand)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(AppTheme.brand.opacity(0.1))
                    .clipShape(Capsule())
            }

            // Limit guideline overlay + bars
            ZStack(alignment: .bottom) {
                // Limit line
                GeometryReader { geo in
                    let limitY = geo.size.height - (geo.size.height * CGFloat(store.settings.dailyLimit / maxAmount))
                    Rectangle()
                        .fill(AppTheme.statusWarn.opacity(0.35))
                        .frame(height: 1)
                        .offset(y: limitY - 10) // offset to chart area
                    Text("Limit")
                        .font(AppFont.caption(9))
                        .foregroundColor(AppTheme.statusWarn.opacity(0.7))
                        .offset(x: 4, y: limitY - 18)
                }

                // Bars
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(Array(weekData.enumerated()), id: \.offset) { idx, item in
                        let isToday = idx == weekData.count - 1
                        let barHeight = max(4, CGFloat(item.amount / maxAmount) * 110)

                        VStack(spacing: 6) {
                            if item.amount > 0 {
                                Text(String(format: "%.0f", item.amount))
                                    .font(AppFont.caption(9))
                                    .foregroundColor(isToday ? AppTheme.brand : AppTheme.textMuted)
                                    .opacity(animateBars ? 1 : 0)
                                    .animation(.easeIn(duration: 0.4).delay(Double(idx) * 0.08), value: animateBars)
                            } else {
                                Text("—")
                                    .font(AppFont.caption(9))
                                    .foregroundColor(AppTheme.border)
                            }

                            VStack {
                                Spacer()
                                RoundedRectangle(cornerRadius: 7)
                                    .fill(
                                        isToday
                                        ? LinearGradient(
                                            colors: [AppTheme.brand.opacity(0.5), AppTheme.brand],
                                            startPoint: .bottom,
                                            endPoint: .top
                                          )
                                        : (item.amount > store.settings.dailyLimit
                                            ? LinearGradient(
                                                colors: [AppTheme.statusBad.opacity(0.3), AppTheme.statusBad.opacity(0.7)],
                                                startPoint: .bottom,
                                                endPoint: .top
                                              )
                                            : LinearGradient(
                                                colors: [AppTheme.bgTertiary, Color(hex: "333333")],
                                                startPoint: .bottom,
                                                endPoint: .top
                                              ))
                                    )
                                    .frame(height: animateBars ? barHeight : 4)
                                    .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(Double(idx) * 0.08), value: animateBars)
                            }
                            .frame(height: 110)

                            Text(item.day)
                                .font(AppFont.caption(10))
                                .foregroundColor(isToday ? AppTheme.brand : AppTheme.textMuted)
                                .fontWeight(isToday ? .semibold : .regular)
                        }
                        .frame(maxWidth: .infinity)
                    }
                }
            }
            .frame(height: 150)
        }
        .padding(20)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(AppTheme.border, lineWidth: 1)
        )
        .onAppear { animateBars = true }
    }
}

// MARK: - Today Log Section

struct TodayLogSection: View {
    @EnvironmentObject var store: CaffeineStore
    @Binding var showAddSheet: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Log")
                    .font(AppFont.headline(16))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                if !store.todayEntries.isEmpty {
                    Text("\(store.todayEntries.count) entries")
                        .font(AppFont.caption(12))
                        .foregroundColor(AppTheme.textMuted)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(AppTheme.bgCard)
                        .clipShape(Capsule())
                }
            }

            if store.todayEntries.isEmpty {
                EmptyLogPlaceholder(showAddSheet: $showAddSheet)
            } else {
                VStack(spacing: 10) {
                    ForEach(store.todayEntries) { entry in
                        EntryRow(entry: entry)
                    }
                }
            }
        }
    }
}

struct EmptyLogPlaceholder: View {
    @Binding var showAddSheet: Bool

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(AppTheme.brand.opacity(0.08))
                    .frame(width: 80, height: 80)
                Text("☕")
                    .font(.system(size: 36))
            }
            VStack(spacing: 6) {
                Text("No caffeine logged today")
                    .font(AppFont.headline(15))
                    .foregroundColor(AppTheme.textSecondary)
                Text("Tap + to add your first drink")
                    .font(AppFont.caption(13))
                    .foregroundColor(AppTheme.textMuted)
            }
            Button {
                showAddSheet = true
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "plus")
                        .font(.system(size: 13, weight: .bold))
                    Text("Add Intake")
                        .font(AppFont.headline(14))
                }
                .foregroundColor(.black)
                .padding(.horizontal, 28)
                .padding(.vertical, 12)
                .background(AppTheme.brand)
                .clipShape(Capsule())
                .shadow(color: AppTheme.brand.opacity(0.3), radius: 8, y: 3)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(36)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(AppTheme.border, lineWidth: 1)
        )
    }
}

// MARK: - Entry Row

struct EntryRow: View {
    @EnvironmentObject var store: CaffeineStore
    let entry: CaffeineEntry

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(entry.drinkType.color.opacity(0.18))
                    .frame(width: 46, height: 46)
                Text(entry.drinkType.icon)
                    .font(.system(size: 22))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(entry.drinkName)
                    .font(AppFont.headline(14))
                    .foregroundColor(AppTheme.textPrimary)
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.system(size: 10))
                        .foregroundColor(AppTheme.textMuted)
                    Text(entry.timeString)
                        .font(AppFont.caption(12))
                        .foregroundColor(AppTheme.textMuted)
                }
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 3) {
                Text(String(format: "%.0f mg", entry.caffeineAmount))
                    .font(AppFont.headline(14))
                    .foregroundColor(AppTheme.brand)
                Text(entry.drinkType.rawValue)
                    .font(AppFont.caption(11))
                    .foregroundColor(AppTheme.textMuted)
            }
        }
        .padding(14)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(AppTheme.border, lineWidth: 1)
        )
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) {
                withAnimation { store.deleteEntry(entry) }
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}
