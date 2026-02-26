import SwiftUI

// The Insights screen is the analytics hub — every chart lives here.
// Charts are all hand-drawn with SwiftUI Path so no external dependencies needed.

struct InsightsScreen: View {
    @EnvironmentObject var store: CaffeineStore

    var body: some View {
        ZStack {
            AppTheme.bgPrimary.ignoresSafeArea()

            // subtle background watermark
            GeometryReader { geo in
                WatermarkBlob()
                    .fill(Color(hex: "C8A96E").opacity(0.04))
                    .frame(width: 300, height: 280)
                    .offset(x: geo.size.width * 0.35, y: 60)
                    .rotationEffect(.degrees(15))
                    .allowsHitTesting(false)
            }
            .ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // header
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Insights")
                                .font(AppFont.title(24))
                                .foregroundColor(AppTheme.textPrimary)
                            Text("Your caffeine story, by the numbers")
                                .font(AppFont.caption(12))
                                .foregroundColor(AppTheme.textMuted)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 60)
                    .padding(.bottom, 20)

                    VStack(spacing: 16) {
                        DecayCurveCard()
                        SleepImpactRow()
                        StreakCard()
                        HourOfDayChartCard()
                        DrinkTypeDonutCard()
                        MonthOverMonthCard()
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 120)
                }
            }
        }
    }
}

// ─────────────────────────────────────────────────────────
// MARK: - 1. Caffeine Decay Curve
// ─────────────────────────────────────────────────────────
// Shows how caffeine builds up and then clears throughout today.
// Safe threshold line at 50 mg. Current moment is a glowing dot.

struct DecayCurveCard: View {
    @EnvironmentObject var store: CaffeineStore
    @State private var drawProgress: CGFloat = 0

    private let safeThreshold = 50.0

    var points: [(hour: Double, mg: Double)] { store.decayCurvePoints() }
    var maxMg: Double { max(points.map { $0.mg }.max() ?? 100, 100) }

    var currentHour: Double {
        let c = Calendar.current.dateComponents([.hour, .minute], from: Date())
        return Double(c.hour ?? 0) + Double(c.minute ?? 0) / 60.0
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {

            // header row
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Caffeine Decay Curve")
                        .font(AppFont.headline(15))
                        .foregroundColor(AppTheme.textPrimary)
                    Text("Real-time clearance across today")
                        .font(AppFont.caption(11))
                        .foregroundColor(AppTheme.textMuted)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 1) {
                    Text(String(format: "%.0f mg", store.currentCaffeineLevel))
                        .font(AppFont.headline(14))
                        .foregroundColor(AppTheme.brand)
                        .monospacedDigit()
                    Text("active now")
                        .font(AppFont.caption(9))
                        .foregroundColor(AppTheme.textMuted)
                }
            }

            // the chart itself
            GeometryReader { geo in
                let w = geo.size.width
                let h = geo.size.height
                let safeY = h - h * CGFloat(safeThreshold / maxMg)

                ZStack(alignment: .topLeading) {

                    // green safe-zone tint below the threshold
                    Rectangle()
                        .fill(AppTheme.statusGood.opacity(0.05))
                        .frame(width: w, height: h - safeY)
                        .offset(y: safeY)

                    // dashed safe-threshold line
                    thresholdLine(y: safeY, width: w)
                        .stroke(AppTheme.statusGood, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))

                    Text("50 mg safe zone")
                        .font(.system(size: 8, weight: .medium))
                        .foregroundColor(AppTheme.statusGood)
                        .offset(x: 4, y: safeY - 14)

                    // area fill (masked to animate left→right)
                    areaPath(in: geo.size)
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.brand.opacity(0.28), AppTheme.brand.opacity(0.01)],
                                startPoint: .top, endPoint: .bottom
                            )
                        )
                        .mask(
                            Rectangle()
                                .frame(width: w * drawProgress, height: h)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        )

                    // the curve line
                    curvePath(in: geo.size)
                        .trim(from: 0, to: drawProgress)
                        .stroke(
                            LinearGradient(
                                colors: [AppTheme.brand.opacity(0.7), AppTheme.brand],
                                startPoint: .leading, endPoint: .trailing
                            ),
                            style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                        )

                    // current-time vertical dashed line
                    let nowX = w * CGFloat(currentHour / 24.0)
                    Path { p in
                        p.move(to: CGPoint(x: nowX, y: 0))
                        p.addLine(to: CGPoint(x: nowX, y: h))
                    }
                    .stroke(AppTheme.textMuted.opacity(0.35), style: StrokeStyle(lineWidth: 1, dash: [3, 2]))

                    // glowing dot at current position
                    let nowMg  = store.currentCaffeineLevel
                    let nowY   = h - h * CGFloat(min(nowMg / maxMg, 1.0))
                    Circle()
                        .fill(AppTheme.brand)
                        .frame(width: 9, height: 9)
                        .shadow(color: AppTheme.brand.opacity(0.7), radius: 5)
                        .offset(x: nowX - 4.5, y: nowY - 4.5)
                }
            }
            .frame(height: 130)
            .onAppear {
                withAnimation(.easeOut(duration: 1.5)) { drawProgress = 1.0 }
            }

            // time axis labels
            HStack {
                ForEach(Array(["12 AM", "6 AM", "12 PM", "6 PM", "12 AM"].enumerated()), id: \.offset) { idx, label in
                    Text(label)
                        .font(.system(size: 8, weight: .medium, design: .rounded))
                        .foregroundColor(AppTheme.textMuted)
                    if idx != 4 { Spacer() }
                }
            }
        }
        .padding(16)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppTheme.border, lineWidth: 1))
    }

    // Smooth bezier curve through the data points
    private func curvePath(in size: CGSize) -> Path {
        var path = Path()
        let pts = cgPoints(in: size)
        guard pts.count > 1 else { return path }
        path.move(to: pts[0])
        for i in 1..<pts.count {
            let prev = pts[i - 1], curr = pts[i]
            let cp1  = CGPoint(x: prev.x + (curr.x - prev.x) * 0.5, y: prev.y)
            let cp2  = CGPoint(x: prev.x + (curr.x - prev.x) * 0.5, y: curr.y)
            path.addCurve(to: curr, control1: cp1, control2: cp2)
        }
        return path
    }

    // Filled area under the curve
    private func areaPath(in size: CGSize) -> Path {
        var path = Path()
        let pts  = cgPoints(in: size)
        guard pts.count > 1 else { return path }
        path.move(to: CGPoint(x: pts[0].x, y: size.height))
        path.addLine(to: pts[0])
        for i in 1..<pts.count {
            let prev = pts[i - 1], curr = pts[i]
            let cp1  = CGPoint(x: prev.x + (curr.x - prev.x) * 0.5, y: prev.y)
            let cp2  = CGPoint(x: prev.x + (curr.x - prev.x) * 0.5, y: curr.y)
            path.addCurve(to: curr, control1: cp1, control2: cp2)
        }
        path.addLine(to: CGPoint(x: pts.last!.x, y: size.height))
        path.closeSubpath()
        return path
    }

    private func cgPoints(in size: CGSize) -> [CGPoint] {
        points.map { pt in
            CGPoint(
                x: size.width  * CGFloat(pt.hour / 24.0),
                y: size.height - size.height * CGFloat(min(pt.mg / maxMg, 1.0))
            )
        }
    }

    private func thresholdLine(y: CGFloat, width: CGFloat) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: 0, y: y))
        p.addLine(to: CGPoint(x: width, y: y))
        return p
    }
}

// ─────────────────────────────────────────────────────────
// MARK: - 2. Sleep Impact Row (predictor + last-coffee time)
// ─────────────────────────────────────────────────────────

struct SleepImpactRow: View {
    @EnvironmentObject var store: CaffeineStore

    var sleepSafeTime: Date? { store.sleepSafeTime(threshold: 50) }
    var lastCoffeeTime: Date? { store.suggestedLastCoffeeTime(forDrinkMg: 95) }

    var body: some View {
        HStack(spacing: 12) {
            SleepImpactTile(
                icon: "bed.double.fill",
                iconColor: Color(hex: "818CF8"),
                title: "Sleep safe at",
                value: sleepSafeTime.map { timeString($0) } ?? "Already safe ✓",
                subtitle: "caffeine below 50 mg",
                isGood: sleepSafeTime == nil
            )
            SleepImpactTile(
                icon: "cup.and.saucer.fill",
                iconColor: AppTheme.brand,
                title: "Last coffee by",
                value: lastCoffeeTime.map { timeString($0) } ?? "—",
                subtitle: "for a 95 mg drink",
                isGood: lastCoffeeTime.map { $0 > Date() } ?? true
            )
        }
    }

    private func timeString(_ date: Date) -> String {
        let f = DateFormatter(); f.timeStyle = .short
        return f.string(from: date)
    }
}

private struct SleepImpactTile: View {
    let icon: String
    let iconColor: Color
    let title: String
    let value: String
    let subtitle: String
    let isGood: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                ZStack {
                    RoundedRectangle(cornerRadius: 9)
                        .fill(iconColor.opacity(0.15))
                        .frame(width: 32, height: 32)
                    Image(systemName: icon)
                        .font(.system(size: 14))
                        .foregroundColor(iconColor)
                }
                Spacer()
                Circle()
                    .fill(isGood ? AppTheme.statusGood : AppTheme.statusWarn)
                    .frame(width: 7, height: 7)
            }
            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(AppFont.caption(11))
                    .foregroundColor(AppTheme.textMuted)
                Text(value)
                    .font(AppFont.headline(16))
                    .foregroundColor(AppTheme.textPrimary)
                    .monospacedDigit()
                Text(subtitle)
                    .font(AppFont.caption(10))
                    .foregroundColor(AppTheme.textMuted)
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(AppTheme.border, lineWidth: 1))
    }
}

// ─────────────────────────────────────────────────────────
// MARK: - 3. Streak Card
// ─────────────────────────────────────────────────────────

struct StreakCard: View {
    @EnvironmentObject var store: CaffeineStore
    @State private var animateFlame = false

    var body: some View {
        HStack(spacing: 0) {
            StreakTile(
                value: store.currentStreak,
                label: "Current Streak",
                icon: "flame.fill",
                color: store.currentStreak > 0 ? AppTheme.statusWarn : AppTheme.textMuted,
                subtitle: store.currentStreak > 0 ? "days under limit" : "Start today!"
            )
            Divider()
                .frame(width: 1, height: 50)
                .background(AppTheme.border)
            StreakTile(
                value: store.bestStreak,
                label: "Best Streak",
                icon: "trophy.fill",
                color: Color(hex: "F59E0B"),
                subtitle: "personal best"
            )
            Divider()
                .frame(width: 1, height: 50)
                .background(AppTheme.border)
            StreakTile(
                value: store.totalLoggedDays,
                label: "Days Logged",
                icon: "calendar.badge.checkmark",
                color: AppTheme.accentBlue,
                subtitle: "total tracked"
            )
        }
        .padding(.vertical, 16)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(RoundedRectangle(cornerRadius: 18).stroke(AppTheme.border, lineWidth: 1))
    }
}

private struct StreakTile: View {
    let value: Int
    let label: String
    let icon: String
    let color: Color
    let subtitle: String

    var body: some View {
        VStack(spacing: 6) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 13))
                    .foregroundColor(color)
                Text("\(value)")
                    .font(.system(size: 26, weight: .bold, design: .rounded))
                    .foregroundColor(AppTheme.textPrimary)
                    .monospacedDigit()
            }
            Text(label)
                .font(AppFont.caption(11))
                .foregroundColor(AppTheme.textSecondary)
            Text(subtitle)
                .font(AppFont.caption(9))
                .foregroundColor(AppTheme.textMuted)
        }
        .frame(maxWidth: .infinity)
    }
}

// ─────────────────────────────────────────────────────────
// MARK: - 4. Hour-of-Day Consumption Chart
// ─────────────────────────────────────────────────────────
// Shows which hours you typically consume the most caffeine

struct HourOfDayChartCard: View {
    @EnvironmentObject var store: CaffeineStore
    @State private var animateBars = false

    var hourlyData: [Int: Double] { store.hourlyDistribution() }
    var maxMg: Double { max(hourlyData.values.max() ?? 1, 1) }

    // We show 5am–11pm which covers 99% of real usage (hours 5–23)
    var displayHours: [Int] { Array(5...23) }

    var peakHour: Int? {
        hourlyData.max(by: { $0.value < $1.value })?.key
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("When You Drink")
                        .font(AppFont.headline(15))
                        .foregroundColor(AppTheme.textPrimary)
                    if let peak = peakHour {
                        Text("Peak hour: \(hourLabel(peak))")
                            .font(AppFont.caption(11))
                            .foregroundColor(AppTheme.textMuted)
                    }
                }
                Spacer()
                Text("All time")
                    .font(AppFont.caption(10))
                    .foregroundColor(AppTheme.textMuted)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(AppTheme.bgTertiary)
                    .clipShape(Capsule())
            }

            // bar chart
            HStack(alignment: .bottom, spacing: 2) {
                ForEach(displayHours, id: \.self) { hour in
                    let mg    = hourlyData[hour] ?? 0
                    let isPeak = hour == peakHour
                    let barH   = mg > 0 ? max(4, CGFloat(mg / maxMg) * 80) : 2

                    VStack(spacing: 0) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(
                                isPeak
                                ? LinearGradient(colors: [AppTheme.brand.opacity(0.7), AppTheme.brand], startPoint: .bottom, endPoint: .top)
                                : LinearGradient(colors: [Color(hex: "2A2A2A"), Color(hex: "3A3A3A")], startPoint: .bottom, endPoint: .top)
                            )
                            .frame(width: 14, height: animateBars ? barH : 2)
                            .animation(.spring(response: 0.5, dampingFraction: 0.7)
                                .delay(Double(displayHours.firstIndex(of: hour) ?? 0) * 0.03), value: animateBars)
                    }
                    .frame(height: 80, alignment: .bottom)
                    .frame(maxWidth: .infinity)
                }
            }

            // hour labels — show every 3 hours
            HStack {
                ForEach([6, 9, 12, 15, 18, 21], id: \.self) { hr in
                    Text(hourLabel(hr))
                        .font(.system(size: 8, weight: .medium, design: .rounded))
                        .foregroundColor(AppTheme.textMuted)
                    if hr != 21 { Spacer() }
                }
            }
        }
        .padding(16)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppTheme.border, lineWidth: 1))
        .onAppear { animateBars = true }
    }

    private func hourLabel(_ hour: Int) -> String {
        if hour == 0  { return "12 AM" }
        if hour == 12 { return "12 PM" }
        if hour < 12  { return "\(hour) AM" }
        return "\(hour - 12) PM"
    }
}

// ─────────────────────────────────────────────────────────
// MARK: - 5. Drink Type Donut Chart
// ─────────────────────────────────────────────────────────

struct DrinkTypeDonutCard: View {
    @EnvironmentObject var store: CaffeineStore
    @State private var animateSweep = false

    var breakdown: [(type: DrinkType, total: Double, count: Int)] {
        store.drinkTypeBreakdown()
    }

    var totalMg: Double {
        breakdown.reduce(0) { $0 + $1.total }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Drink Breakdown")
                .font(AppFont.headline(15))
                .foregroundColor(AppTheme.textPrimary)

            if breakdown.isEmpty {
                Text("Log some drinks to see your breakdown")
                    .font(AppFont.caption(12))
                    .foregroundColor(AppTheme.textMuted)
            } else {
                HStack(spacing: 20) {
                    // the donut
                    ZStack {
                        DonutChart(
                            slices: breakdown.map { (value: $0.total, color: $0.type.color) },
                            animateSweep: animateSweep
                        )
                        .frame(width: 120, height: 120)

                        VStack(spacing: 2) {
                            Text("\(breakdown.count)")
                                .font(.system(size: 24, weight: .bold, design: .rounded))
                                .foregroundColor(AppTheme.textPrimary)
                            Text("types")
                                .font(AppFont.caption(10))
                                .foregroundColor(AppTheme.textMuted)
                        }
                    }

                    // legend
                    VStack(alignment: .leading, spacing: 8) {
                        ForEach(breakdown.prefix(5), id: \.type) { item in
                            HStack(spacing: 8) {
                                RoundedRectangle(cornerRadius: 3)
                                    .fill(item.type.color)
                                    .frame(width: 10, height: 10)

                                Text(item.type.rawValue)
                                    .font(AppFont.caption(12))
                                    .foregroundColor(AppTheme.textSecondary)

                                Spacer()

                                Text(String(format: "%.0f%%", totalMg > 0 ? item.total / totalMg * 100 : 0))
                                    .font(.system(size: 11, weight: .semibold, design: .rounded))
                                    .foregroundColor(AppTheme.textPrimary)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .padding(16)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppTheme.border, lineWidth: 1))
        .onAppear {
            withAnimation(.easeOut(duration: 1.0).delay(0.1)) { animateSweep = true }
        }
    }
}

// A simple donut drawn with arc paths
struct DonutChart: View {
    let slices: [(value: Double, color: Color)]
    let animateSweep: Bool

    var total: Double { slices.reduce(0) { $0 + $1.value } }

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            let radius = min(size.width, size.height) / 2 - 6
            let innerR  = radius * 0.58
            var startAngle = Angle.degrees(-90)

            for slice in slices {
                let fraction = total > 0 ? slice.value / total : 0
                let sweep    = Angle.degrees(360 * fraction * (animateSweep ? 1.0 : 0.0))
                let endAngle = startAngle + sweep

                var path = Path()
                path.move(to: center)
                path.addArc(center: center, radius: radius,
                            startAngle: startAngle, endAngle: endAngle, clockwise: false)
                path.closeSubpath()

                // inner cutout (makes it a donut)
                var inner = Path()
                inner.addArc(center: center, radius: innerR,
                             startAngle: .degrees(0), endAngle: .degrees(360), clockwise: false)

                context.fill(path, with: .color(slice.color))
                startAngle = endAngle
            }

            // white inner circle to create the hole
            var hole = Path()
            hole.addArc(center: center, radius: innerR,
                        startAngle: .degrees(0), endAngle: .degrees(360), clockwise: false)
            context.fill(hole, with: .color(Color(hex: "1E1E1E")))
        }
        .animation(.easeOut(duration: 1.0), value: animateSweep)
    }
}

// ─────────────────────────────────────────────────────────
// MARK: - 6. Month-over-Month Comparison
// ─────────────────────────────────────────────────────────

struct MonthOverMonthCard: View {
    @EnvironmentObject var store: CaffeineStore

    var thisMonth: Date { Date() }
    var lastMonth: Date {
        Calendar.current.date(byAdding: .month, value: -1, to: Date())!
    }

    var thisAvg: Double { store.monthlyAverage(for: thisMonth) }
    var lastAvg: Double { store.monthlyAverage(for: lastMonth) }

    // positive % = went up (bad for caffeine)
    var changePct: Double? {
        guard lastAvg > 0 else { return nil }
        return ((thisAvg - lastAvg) / lastAvg) * 100
    }

    var thisMonthName: String { monthName(thisMonth) }
    var lastMonthName: String { monthName(lastMonth) }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Month-over-Month")
                .font(AppFont.headline(15))
                .foregroundColor(AppTheme.textPrimary)

            HStack(spacing: 12) {
                MonthStatBox(
                    month: lastMonthName,
                    avg: lastAvg,
                    overLimitDays: store.overLimitDays(in: lastMonth),
                    isHighlighted: false
                )
                // trend arrow
                VStack(spacing: 4) {
                    if let pct = changePct {
                        Image(systemName: pct < 0 ? "arrow.down" : "arrow.up")
                            .font(.system(size: 18, weight: .semibold))
                            .foregroundColor(pct < 0 ? AppTheme.statusGood : AppTheme.statusBad)
                        Text(String(format: "%.0f%%", abs(pct)))
                            .font(AppFont.caption(11))
                            .foregroundColor(pct < 0 ? AppTheme.statusGood : AppTheme.statusBad)
                    } else {
                        Image(systemName: "minus")
                            .font(.system(size: 18))
                            .foregroundColor(AppTheme.textMuted)
                    }
                }
                .frame(width: 44)

                MonthStatBox(
                    month: thisMonthName,
                    avg: thisAvg,
                    overLimitDays: store.overLimitDays(in: thisMonth),
                    isHighlighted: true
                )
            }

            if let pct = changePct {
                HStack(spacing: 6) {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 11))
                        .foregroundColor(AppTheme.textMuted.opacity(0.6))
                    Text(pct < 0
                         ? String(format: "You're drinking %.0f%% less caffeine this month — nice work.", abs(pct))
                         : String(format: "Caffeine is up %.0f%% vs last month. Worth keeping an eye on.", abs(pct)))
                        .font(AppFont.caption(11))
                        .foregroundColor(AppTheme.textSecondary)
                }
            }
        }
        .padding(16)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(AppTheme.border, lineWidth: 1))
    }

    private func monthName(_ date: Date) -> String {
        let f = DateFormatter(); f.dateFormat = "MMM"
        return f.string(from: date)
    }
}

private struct MonthStatBox: View {
    let month: String
    let avg: Double
    let overLimitDays: Int
    let isHighlighted: Bool

    var body: some View {
        VStack(spacing: 8) {
            Text(month)
                .font(AppFont.caption(11))
                .foregroundColor(isHighlighted ? AppTheme.brand : AppTheme.textMuted)

            Text(avg > 0 ? String(format: "%.0f", avg) : "—")
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(AppTheme.textPrimary)
                .monospacedDigit()

            Text("mg / day")
                .font(AppFont.caption(10))
                .foregroundColor(AppTheme.textMuted)

            if overLimitDays > 0 {
                Text("\(overLimitDays) over-limit days")
                    .font(AppFont.caption(9))
                    .foregroundColor(AppTheme.statusBad)
            } else if avg > 0 {
                Text("All days within limit")
                    .font(AppFont.caption(9))
                    .foregroundColor(AppTheme.statusGood)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(12)
        .background(isHighlighted ? AppTheme.brand.opacity(0.08) : AppTheme.bgTertiary)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isHighlighted ? AppTheme.brand.opacity(0.3) : AppTheme.border, lineWidth: 1)
        )
    }
}
