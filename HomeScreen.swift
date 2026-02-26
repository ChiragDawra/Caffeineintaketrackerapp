import SwiftUI

struct HomeScreen: View {
    @EnvironmentObject var store: CaffeineStore
    @Binding var showAddSheet: Bool
    @State private var showSettings    = false
    @State private var showWellnessLog = false

    var body: some View {
        ZStack {
            AppTheme.bgPrimary.ignoresSafeArea()
            GeometryReader { geo in
                ZStack {
                    WatermarkBlob()
                        .fill(RadialGradient(colors: [Color(hex: "C8A96E").opacity(0.07), Color(hex: "C8A96E").opacity(0.01)], center: .center, startRadius: 20, endRadius: 220))
                        .frame(width: 380, height: 360)
                        .offset(x: geo.size.width * 0.22, y: -50)
                        .rotationEffect(.degrees(20))
                    WatermarkBlob()
                        .fill(Color(hex: "C8A96E").opacity(0.03))
                        .frame(width: 260, height: 240)
                        .offset(x: -geo.size.width * 0.28, y: geo.size.height * 0.52)
                        .rotationEffect(.degrees(-20))
                }
                .allowsHitTesting(false)
            }
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    HomeHeader(showSettings: $showSettings)
                    VStack(spacing: 16) {
                        TodayGaugeCard()
                        HStack(spacing: 12) {
                            QuickStatCard(icon: "bolt.fill",  label: "Active Now",  value: String(format: "%.0f mg", store.currentCaffeineLevel), color: AppTheme.brandDark)
                            QuickStatCard(icon: "clock.fill", label: "Last Intake", value: store.lastEntryTime ?? "—",                            color: AppTheme.accentBlue)
                        }
                        if let cutoff = store.suggestedLastCoffeeTime(forDrinkMg: 95) {
                            LastCoffeeInsightCard(suggestedTime: cutoff)
                        }
                        WeeklyChartCard()
                        WellnessQuickLogCard(showWellnessLog: $showWellnessLog)
                        TodayLogSection(showAddSheet: $showAddSheet)
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 120)
                }
            }
        }
        .sheet(isPresented: $showSettings)    { SettingsScreen().environmentObject(store).preferredColorScheme(.dark) }
        .sheet(isPresented: $showWellnessLog) { WellnessLogSheet(isPresented: $showWellnessLog).environmentObject(store) }
    }
}

// MARK: - Header
struct HomeHeader: View {
    @EnvironmentObject var store: CaffeineStore
    @Binding var showSettings: Bool
    var greeting: String {
        let h = Calendar.current.component(.hour, from: Date())
        if h < 12 { return "Good Morning ☀️" }
        if h < 17 { return "Good Afternoon 🌤️" }
        return "Good Evening 🌙"
    }
    var body: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text(greeting).font(AppFont.caption(13)).foregroundColor(AppTheme.textSecondary)
                Text("Caffeine Tracker").font(AppFont.title(26)).foregroundColor(AppTheme.textPrimary)
            }
            Spacer()
            HStack(spacing: 10) {
                StatusPill(color: store.statusColor, label: store.statusLabel)
                Button { showSettings = true } label: {
                    ZStack {
                        Circle().fill(AppTheme.bgCard).frame(width: 38, height: 38)
                            .overlay(Circle().stroke(AppTheme.border, lineWidth: 1))
                        Image(systemName: "gearshape.fill").font(.system(size: 16)).foregroundColor(AppTheme.textSecondary)
                    }
                }.buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 16).padding(.top, 60).padding(.bottom, 16)
    }
}

struct StatusPill: View {
    let color: Color; let label: String
    var body: some View {
        HStack(spacing: 6) {
            Circle().fill(color).frame(width: 7, height: 7)
                .overlay(Circle().stroke(color.opacity(0.3), lineWidth: 4).scaleEffect(1.5))
            Text(label).font(AppFont.caption(12)).foregroundColor(color)
        }
        .padding(.horizontal, 12).padding(.vertical, 7)
        .background(color.opacity(0.12)).clipShape(Capsule())
        .overlay(Capsule().stroke(color.opacity(0.25), lineWidth: 1))
    }
}

// MARK: - Last Coffee Insight Card
struct LastCoffeeInsightCard: View {
    @EnvironmentObject var store: CaffeineStore
    let suggestedTime: Date
    var isPast: Bool { suggestedTime < Date() }
    var timeString: String { let f = DateFormatter(); f.timeStyle = .short; return f.string(from: suggestedTime) }

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill((isPast ? AppTheme.statusBad : AppTheme.brand).opacity(0.15))
                    .frame(width: 44, height: 44)
                Text("⏰").font(.system(size: 22))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(isPast ? "Caffeine cutoff passed" : "Last coffee by")
                    .font(AppFont.caption(11)).foregroundColor(AppTheme.textMuted)
                Text(timeString)
                    .font(AppFont.headline(16))
                    .foregroundColor(isPast ? AppTheme.statusBad : AppTheme.brand)
                Text(isPast ? "New caffeine now risks disrupting sleep" : "Based on your \(store.settings.sleepCutoffHour):00 cutoff")
                    .font(AppFont.caption(10)).foregroundColor(AppTheme.textMuted)
            }
            Spacer()
            if store.currentStreak > 0 {
                VStack(spacing: 1) {
                    Text("🔥").font(.system(size: 18))
                    Text("\(store.currentStreak)").font(AppFont.headline(13)).foregroundColor(AppTheme.statusWarn)
                    Text("days").font(AppFont.caption(9)).foregroundColor(AppTheme.textMuted)
                }
            }
        }
        .padding(14)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(isPast ? AppTheme.statusBad.opacity(0.3) : AppTheme.border, lineWidth: 1))
    }
}

// MARK: - Today Gauge Card
struct TodayGaugeCard: View {
    @EnvironmentObject var store: CaffeineStore
    @State private var animateRing = false
    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle().fill(store.statusColor.opacity(0.04)).frame(width: 220, height: 220)
                Circle().stroke(AppTheme.bgTertiary, lineWidth: 18).frame(width: 190, height: 190)
                Circle()
                    .trim(from: 0, to: animateRing ? CGFloat(store.dailyLimitProgress) : 0)
                    .stroke(AngularGradient(gradient: Gradient(colors: [store.statusColor.opacity(0.4), store.statusColor]), center: .center, startAngle: .degrees(-90), endAngle: .degrees(270)),
                            style: StrokeStyle(lineWidth: 18, lineCap: .round))
                    .frame(width: 190, height: 190)
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 1.0), value: animateRing)
                ForEach(0..<12) { i in
                    Rectangle().fill(AppTheme.border).frame(width: 2, height: 6).offset(y: -102).rotationEffect(.degrees(Double(i) * 30))
                }
                VStack(spacing: 2) {
                    Text(String(format: "%.0f", store.todayTotal))
                        .font(.system(size: 48, weight: .bold, design: .rounded)).foregroundColor(AppTheme.textPrimary).monospacedDigit()
                    Text("mg today").font(AppFont.caption(12)).foregroundColor(AppTheme.textSecondary)
                }
            }
            .onAppear { animateRing = true }

            HStack(spacing: 0) {
                GaugeStatItem(label: "Daily Limit", value: String(format: "%.0f mg", store.settings.dailyLimit), color: AppTheme.textMuted)
                Divider().background(AppTheme.border).frame(height: 30)
                GaugeStatItem(label: "Remaining",   value: String(format: "%.0f mg", max(0, store.settings.dailyLimit - store.todayTotal)), color: store.statusColor)
                Divider().background(AppTheme.border).frame(height: 30)
                GaugeStatItem(label: "Entries",      value: "\(store.todayEntries.count)", color: AppTheme.accentBlue)
            }.padding(.horizontal, 8)

            VStack(spacing: 6) {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 5).fill(AppTheme.bgTertiary).frame(height: 8)
                        RoundedRectangle(cornerRadius: 5)
                            .fill(LinearGradient(colors: [store.statusColor.opacity(0.6), store.statusColor], startPoint: .leading, endPoint: .trailing))
                            .frame(width: geo.size.width * CGFloat(store.dailyLimitProgress), height: 8)
                            .animation(.easeOut(duration: 0.8), value: store.dailyLimitProgress)
                    }
                }.frame(height: 8)
                HStack {
                    Text("0").font(AppFont.caption(10)).foregroundColor(AppTheme.textMuted)
                    Spacer()
                    Text(String(format: "%.0f mg", store.settings.dailyLimit)).font(AppFont.caption(10)).foregroundColor(AppTheme.textMuted)
                }
            }
        }
        .padding(20)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(AppTheme.border, lineWidth: 1))
    }
}

struct GaugeStatItem: View {
    let label: String; let value: String; let color: Color
    var body: some View {
        VStack(spacing: 4) {
            Text(value).font(AppFont.headline(15)).foregroundColor(color).monospacedDigit()
            Text(label).font(AppFont.caption(11)).foregroundColor(AppTheme.textMuted)
        }.frame(maxWidth: .infinity)
    }
}

// MARK: - Quick Stat Card
struct QuickStatCard: View {
    let icon: String; let label: String; let value: String; let color: Color
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(color.opacity(0.15)).frame(width: 42, height: 42)
                Image(systemName: icon).font(.system(size: 18)).foregroundColor(color)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(value).font(AppFont.headline(15)).foregroundColor(AppTheme.textPrimary).monospacedDigit()
                Text(label).font(AppFont.caption(11)).foregroundColor(AppTheme.textMuted)
            }
            Spacer()
        }
        .padding(14)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppTheme.border, lineWidth: 1))
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Weekly Chart with Trend Line
struct WeeklyChartCard: View {
    @EnvironmentObject var store: CaffeineStore
    @State private var animateBars  = false
    @State private var animateTrend = false

    var weekData:  [(day: String, amount: Double)] { store.weeklyData() }
    var trendLine: [Double]                        { store.weeklyMovingAverage() }
    var maxAmount: Double                          { max(weekData.map { $0.amount }.max() ?? 1, 1) }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("7-Day Overview").font(AppFont.headline(15)).foregroundColor(AppTheme.textPrimary)
                    Text("Bars = daily total  ·  Line = 3-day avg").font(AppFont.caption(10)).foregroundColor(AppTheme.textMuted)
                }
                Spacer()
            }

            GeometryReader { geo in
                let w = geo.size.width
                let barH: CGFloat = 110
                ZStack(alignment: .bottom) {
                    HStack(alignment: .bottom, spacing: 8) {
                        ForEach(Array(weekData.enumerated()), id: \.offset) { idx, item in
                            let isToday = idx == weekData.count - 1
                            let bh      = max(4, CGFloat(item.amount / maxAmount) * barH)
                            VStack(spacing: 6) {
                                if item.amount > 0 {
                                    Text(String(format: "%.0f", item.amount)).font(AppFont.caption(9))
                                        .foregroundColor(isToday ? AppTheme.brand : AppTheme.textMuted)
                                        .opacity(animateBars ? 1 : 0)
                                        .animation(.easeIn(duration: 0.4).delay(Double(idx) * 0.08), value: animateBars)
                                } else {
                                    Text("—").font(AppFont.caption(9)).foregroundColor(AppTheme.border)
                                }
                                VStack { Spacer()
                                    RoundedRectangle(cornerRadius: 7)
                                        .fill(isToday
                                              ? LinearGradient(colors: [AppTheme.brand.opacity(0.5), AppTheme.brand], startPoint: .bottom, endPoint: .top)
                                              : item.amount > store.settings.dailyLimit
                                                  ? LinearGradient(colors: [AppTheme.statusBad.opacity(0.3), AppTheme.statusBad.opacity(0.7)], startPoint: .bottom, endPoint: .top)
                                                  : LinearGradient(colors: [AppTheme.bgTertiary, Color(hex: "333333")], startPoint: .bottom, endPoint: .top))
                                        .frame(height: animateBars ? bh : 4)
                                        .animation(.spring(response: 0.5, dampingFraction: 0.7).delay(Double(idx) * 0.08), value: animateBars)
                                }.frame(height: barH)
                                Text(item.day).font(AppFont.caption(10))
                                    .foregroundColor(isToday ? AppTheme.brand : AppTheme.textMuted)
                                    .fontWeight(isToday ? .semibold : .regular)
                            }.frame(maxWidth: .infinity)
                        }
                    }

                    if animateTrend {
                        trendPath(values: trendLine, max: maxAmount, w: w, h: barH)
                            .trim(from: 0, to: 1)
                            .stroke(
                                LinearGradient(colors: [AppTheme.accentBlue.opacity(0.5), AppTheme.accentBlue], startPoint: .leading, endPoint: .trailing),
                                style: StrokeStyle(lineWidth: 1.8, lineCap: .round, dash: [4, 3])
                            )
                            .frame(height: barH).frame(maxWidth: .infinity, alignment: .bottom)
                            .transition(.opacity)
                    }
                }
                .frame(height: barH + 36)
            }
            .frame(height: 160)

            HStack(spacing: 14) {
                HStack(spacing: 5) {
                    RoundedRectangle(cornerRadius: 2).fill(AppTheme.brand).frame(width: 12, height: 6)
                    Text("Today").font(AppFont.caption(10)).foregroundColor(AppTheme.textMuted)
                }
                HStack(spacing: 5) {
                    Rectangle().fill(AppTheme.accentBlue).frame(width: 12, height: 2)
                    Text("3-day avg").font(AppFont.caption(10)).foregroundColor(AppTheme.textMuted)
                }
            }
        }
        .padding(20)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppTheme.border, lineWidth: 1))
        .onAppear {
            animateBars = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.9) {
                withAnimation(.easeOut(duration: 0.7)) { animateTrend = true }
            }
        }
    }

    private func trendPath(values: [Double], max: Double, w: CGFloat, h: CGFloat) -> Path {
        var path = Path()
        let n = values.count; guard n > 1 else { return path }
        let sw = w / CGFloat(n)
        let pts: [CGPoint] = values.enumerated().compactMap { (i, v) -> CGPoint? in
            guard v > 0 else { return nil }
            return CGPoint(x: sw * CGFloat(i) + sw / 2, y: h - h * CGFloat(min(v / max, 1.0)))
        }
        guard pts.count > 1 else { return path }
        path.move(to: pts[0])
        for i in 1..<pts.count {
            let p = pts[i-1], c = pts[i]
            path.addCurve(to: c, control1: CGPoint(x: p.x + (c.x-p.x)*0.5, y: p.y), control2: CGPoint(x: p.x + (c.x-p.x)*0.5, y: c.y))
        }
        return path
    }
}

// MARK: - Wellness Quick Log Card
struct WellnessQuickLogCard: View {
    @EnvironmentObject var store: CaffeineStore
    @Binding var showWellnessLog: Bool
    private var todayLog: WellnessLog? { store.wellnessLog(for: Date()) }

    var body: some View {
        Button { showWellnessLog = true } label: {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 12).fill(Color(hex: "818CF8").opacity(0.14)).frame(width: 46, height: 46)
                    Text(todayLog != nil ? "😊" : "🌙").font(.system(size: 22))
                }
                VStack(alignment: .leading, spacing: 4) {
                    Text("How are you feeling?").font(AppFont.headline(14)).foregroundColor(AppTheme.textPrimary)
                    if let log = todayLog, let avg = log.averageScore {
                        HStack(spacing: 6) {
                            HStack(spacing: 2) {
                                ForEach(1...5, id: \.self) { s in
                                    Image(systemName: Double(s) <= avg ? "star.fill" : "star")
                                        .font(.system(size: 9))
                                        .foregroundColor(Double(s) <= avg ? AppTheme.brand : AppTheme.border)
                                }
                            }
                            Text(String(format: "%.1f avg", avg)).font(AppFont.caption(11)).foregroundColor(AppTheme.textMuted)
                        }
                    } else {
                        Text("Tap to log your sleep & energy").font(AppFont.caption(12)).foregroundColor(AppTheme.textMuted)
                    }
                }
                Spacer()
                Image(systemName: "chevron.right").font(.system(size: 12, weight: .semibold)).foregroundColor(AppTheme.textMuted.opacity(0.5))
            }
            .padding(14)
            .background(AppTheme.bgCard)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(todayLog != nil ? Color(hex: "818CF8").opacity(0.3) : AppTheme.border, lineWidth: 1))
        }.buttonStyle(.plain)
    }
}

// MARK: - Today Log Section
struct TodayLogSection: View {
    @EnvironmentObject var store: CaffeineStore
    @Binding var showAddSheet: Bool
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Today's Log").font(AppFont.headline(16)).foregroundColor(AppTheme.textPrimary)
                Spacer()
                if !store.todayEntries.isEmpty {
                    Text("\(store.todayEntries.count) entries").font(AppFont.caption(12)).foregroundColor(AppTheme.textMuted)
                        .padding(.horizontal, 10).padding(.vertical, 4).background(AppTheme.bgCard).clipShape(Capsule())
                }
            }
            if store.todayEntries.isEmpty { EmptyLogPlaceholder(showAddSheet: $showAddSheet) }
            else { VStack(spacing: 10) { ForEach(store.todayEntries) { EntryRow(entry: $0) } } }
        }
    }
}

struct EmptyLogPlaceholder: View {
    @Binding var showAddSheet: Bool
    var body: some View {
        VStack(spacing: 16) {
            ZStack { Circle().fill(AppTheme.brand.opacity(0.08)).frame(width: 80, height: 80); Text("☕").font(.system(size: 36)) }
            VStack(spacing: 6) {
                Text("No caffeine logged today").font(AppFont.headline(15)).foregroundColor(AppTheme.textSecondary)
                Text("Tap + to add your first drink").font(AppFont.caption(13)).foregroundColor(AppTheme.textMuted)
            }
            Button { showAddSheet = true } label: {
                HStack(spacing: 6) { Image(systemName: "plus").font(.system(size: 13, weight: .bold)); Text("Add Intake").font(AppFont.headline(14)) }
                .foregroundColor(.black).padding(.horizontal, 28).padding(.vertical, 12).background(AppTheme.brand).clipShape(Capsule())
                .shadow(color: AppTheme.brand.opacity(0.3), radius: 8, y: 3)
            }
        }
        .frame(maxWidth: .infinity).padding(36)
        .background(AppTheme.bgCard).clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppTheme.border, lineWidth: 1))
    }
}

struct EntryRow: View {
    @EnvironmentObject var store: CaffeineStore
    let entry: CaffeineEntry
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(entry.drinkType.color.opacity(0.18)).frame(width: 46, height: 46)
                Text(entry.drinkType.icon).font(.system(size: 22))
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(entry.drinkName).font(AppFont.headline(14)).foregroundColor(AppTheme.textPrimary)
                HStack(spacing: 4) {
                    Image(systemName: "clock").font(.system(size: 10)).foregroundColor(AppTheme.textMuted)
                    Text(entry.timeString).font(AppFont.caption(12)).foregroundColor(AppTheme.textMuted)
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 3) {
                Text(String(format: "%.0f mg", entry.caffeineAmount)).font(AppFont.headline(14)).foregroundColor(AppTheme.brand)
                Text(entry.drinkType.rawValue).font(AppFont.caption(11)).foregroundColor(AppTheme.textMuted)
            }
        }
        .padding(14).background(AppTheme.bgCard).clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(AppTheme.border, lineWidth: 1))
        .swipeActions(edge: .trailing) {
            Button(role: .destructive) { withAnimation { store.deleteEntry(entry) } } label: { Label("Delete", systemImage: "trash") }
        }
    }
}
