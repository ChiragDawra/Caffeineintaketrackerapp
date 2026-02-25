import SwiftUI

struct CalendarScreen: View {
    @EnvironmentObject var store: CaffeineStore
    @State private var selectedDate: Date = Date()
    @State private var displayedMonth: Date = Date()

    var selectedEntries: [CaffeineEntry] {
        store.entries(for: selectedDate).sorted { $0.timestamp > $1.timestamp }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                CalendarHeader(displayedMonth: $displayedMonth)

                VStack(spacing: 16) {

                    // ── MONTHLY TREND GRAPH ───────────────────────────
                    MonthlyTrendGraph(displayedMonth: displayedMonth)

                    // ── CALENDAR GRID ─────────────────────────────────
                    CalendarGrid(
                        displayedMonth: $displayedMonth,
                        selectedDate: $selectedDate
                    )

                    // ── SELECTED DAY SUMMARY ──────────────────────────
                    DaySummaryCard(date: selectedDate, entries: selectedEntries)

                    // ── ENTRY LIST ────────────────────────────────────
                    if !selectedEntries.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Entries")
                                    .font(AppFont.headline(16))
                                    .foregroundColor(AppTheme.textPrimary)
                                Spacer()
                                Text("\(selectedEntries.count) drinks")
                                    .font(AppFont.caption(12))
                                    .foregroundColor(AppTheme.textMuted)
                            }
                            ForEach(selectedEntries) { entry in
                                EntryRow(entry: entry)
                            }
                        }
                    } else {
                        // Empty state for selected day
                        HStack(spacing: 12) {
                            Image(systemName: "cup.and.saucer")
                                .font(.system(size: 20))
                                .foregroundColor(AppTheme.textMuted)
                            Text("No entries for this day")
                                .font(AppFont.body(14))
                                .foregroundColor(AppTheme.textMuted)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(20)
                        .background(AppTheme.bgCard)
                        .clipShape(RoundedRectangle(cornerRadius: 14))
                        .overlay(
                            RoundedRectangle(cornerRadius: 14)
                                .stroke(AppTheme.border, lineWidth: 1)
                        )
                    }
                }
                .padding(.horizontal, 16)
                .padding(.bottom, 120)
            }
        }
        .background(AppTheme.bgPrimary)
    }
}

// MARK: - Monthly Trend Graph

struct MonthlyTrendGraph: View {
    @EnvironmentObject var store: CaffeineStore
    let displayedMonth: Date
    @State private var animateBars = false

    var monthlyData: [(day: Int, amount: Double)] {
        let calendar = Calendar.current
        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: displayedMonth))
        else { return [] }

        return range.compactMap { day -> (Int, Double)? in
            guard let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) else { return nil }
            // Only show up to today
            if date > Date() { return nil }
            let total = store.totalCaffeine(for: date)
            return (day, total)
        }
    }

    var maxAmount: Double {
        max(monthlyData.map { $0.amount }.max() ?? 1, store.settings.dailyLimit)
    }

    // Show only entries with data or space evenly for the month
    var displayData: [(day: Int, amount: Double)] { monthlyData }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Monthly Trend")
                    .font(AppFont.headline(15))
                    .foregroundColor(AppTheme.textPrimary)
                Spacer()
                let totalDays = monthlyData.filter { $0.amount > 0 }.count
                let avg = totalDays > 0
                    ? monthlyData.filter { $0.amount > 0 }.reduce(0) { $0 + $1.amount } / Double(totalDays)
                    : 0
                if avg > 0 {
                    Text(String(format: "Avg %.0f mg/day", avg))
                        .font(AppFont.caption(11))
                        .foregroundColor(AppTheme.textMuted)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .bottom, spacing: 3) {
                    ForEach(displayData, id: \.day) { item in
                        let barH = max(3, CGFloat(item.amount / maxAmount) * 70)
                        let overLimit = item.amount > store.settings.dailyLimit
                        let isToday = Calendar.current.isDateInToday(
                            Calendar.current.date(
                                byAdding: .day,
                                value: item.day - 1,
                                to: Calendar.current.date(from: Calendar.current.dateComponents([.year, .month], from: displayedMonth))!
                            )!
                        )

                        VStack(spacing: 3) {
                            RoundedRectangle(cornerRadius: 3)
                                .fill(
                                    overLimit
                                    ? LinearGradient(colors: [AppTheme.statusBad.opacity(0.5), AppTheme.statusBad], startPoint: .bottom, endPoint: .top)
                                    : (isToday
                                        ? LinearGradient(colors: [AppTheme.brand.opacity(0.5), AppTheme.brand], startPoint: .bottom, endPoint: .top)
                                        : (item.amount > 0
                                            ? LinearGradient(colors: [Color(hex: "3A3A3A"), Color(hex: "4A4A4A")], startPoint: .bottom, endPoint: .top)
                                            : LinearGradient(colors: [AppTheme.bgTertiary, AppTheme.bgTertiary], startPoint: .bottom, endPoint: .top)
                                          )
                                      )
                                )
                                .frame(width: 10, height: animateBars ? (item.amount > 0 ? barH : 3) : 3)
                                .animation(.spring(response: 0.4, dampingFraction: 0.7).delay(Double(item.day) * 0.02), value: animateBars)

                            if item.day % 7 == 1 || item.day == 1 {
                                Text("\(item.day)")
                                    .font(.system(size: 8, weight: .medium))
                                    .foregroundColor(AppTheme.textMuted)
                            } else {
                                Text(" ")
                                    .font(.system(size: 8))
                            }
                        }
                    }
                }
                .padding(.bottom, 4)
                .frame(minWidth: 200)
            }

            // Legend
            HStack(spacing: 16) {
                LegendDot(color: AppTheme.brand, label: "Today")
                LegendDot(color: Color(hex: "4A4A4A"), label: "Normal")
                LegendDot(color: AppTheme.statusBad, label: "Over limit")
            }
        }
        .padding(16)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(AppTheme.border, lineWidth: 1)
        )
        .onAppear { animateBars = true }
        .onChange(of: displayedMonth) { _ in
            animateBars = false
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { animateBars = true }
        }
    }
}

struct LegendDot: View {
    let color: Color
    let label: String

    var body: some View {
        HStack(spacing: 5) {
            RoundedRectangle(cornerRadius: 2)
                .fill(color)
                .frame(width: 10, height: 10)
            Text(label)
                .font(AppFont.caption(10))
                .foregroundColor(AppTheme.textMuted)
        }
    }
}

// MARK: - Calendar Header

struct CalendarHeader: View {
    @Binding var displayedMonth: Date

    var monthTitle: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM yyyy"
        return f.string(from: displayedMonth)
    }

    var body: some View {
        HStack {
            Text("Calendar")
                .font(AppFont.title(24))
                .foregroundColor(AppTheme.textPrimary)
            Spacer()
            HStack(spacing: 8) {
                Button {
                    displayedMonth = Calendar.current.date(byAdding: .month, value: -1, to: displayedMonth)!
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(AppTheme.textSecondary)
                        .frame(width: 32, height: 32)
                        .background(AppTheme.bgCard)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(AppTheme.border, lineWidth: 1))
                }

                Text(monthTitle)
                    .font(AppFont.caption(13))
                    .foregroundColor(AppTheme.textSecondary)
                    .frame(minWidth: 100)

                Button {
                    displayedMonth = Calendar.current.date(byAdding: .month, value: 1, to: displayedMonth)!
                } label: {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(AppTheme.textSecondary)
                        .frame(width: 32, height: 32)
                        .background(AppTheme.bgCard)
                        .clipShape(Circle())
                        .overlay(Circle().stroke(AppTheme.border, lineWidth: 1))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 60)
        .padding(.bottom, 16)
    }
}

// MARK: - Calendar Grid

struct CalendarGrid: View {
    @EnvironmentObject var store: CaffeineStore
    @Binding var displayedMonth: Date
    @Binding var selectedDate: Date

    let calendar = Calendar.current
    let dayColumns = Array(repeating: GridItem(.flexible(), spacing: 0), count: 7)
    let weekdays = ["Su", "Mo", "Tu", "We", "Th", "Fr", "Sa"]

    var daysInMonth: [Date?] {
        guard let range = calendar.range(of: .day, in: .month, for: displayedMonth),
              let firstDay = calendar.date(from: calendar.dateComponents([.year, .month], from: displayedMonth))
        else { return [] }

        let firstWeekday = calendar.component(.weekday, from: firstDay) - 1
        var days: [Date?] = Array(repeating: nil, count: firstWeekday)

        for day in range {
            if let date = calendar.date(byAdding: .day, value: day - 1, to: firstDay) {
                days.append(date)
            }
        }
        return days
    }

    func intensity(for date: Date) -> Double {
        let total = store.totalCaffeine(for: date)
        return min(total / store.settings.dailyLimit, 1.0)
    }

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 0) {
                ForEach(weekdays, id: \.self) { day in
                    Text(day)
                        .font(AppFont.caption(11))
                        .foregroundColor(AppTheme.textMuted)
                        .frame(maxWidth: .infinity)
                }
            }

            LazyVGrid(columns: dayColumns, spacing: 4) {
                ForEach(Array(daysInMonth.enumerated()), id: \.offset) { _, date in
                    if let date = date {
                        CalendarDayCell(
                            date: date,
                            isSelected: calendar.isDate(date, inSameDayAs: selectedDate),
                            isToday: calendar.isDateInToday(date),
                            intensity: intensity(for: date)
                        ) {
                            withAnimation(.easeInOut(duration: 0.15)) {
                                selectedDate = date
                            }
                        }
                    } else {
                        Color.clear.frame(height: 44)
                    }
                }
            }
        }
        .padding(16)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(AppTheme.border, lineWidth: 1)
        )
    }
}

struct CalendarDayCell: View {
    let date: Date
    let isSelected: Bool
    let isToday: Bool
    let intensity: Double
    let action: () -> Void

    var dayNumber: String {
        let f = DateFormatter()
        f.dateFormat = "d"
        return f.string(from: date)
    }

    var bgColor: Color {
        if isSelected { return AppTheme.brand }
        if intensity > 0 { return AppTheme.brand.opacity(0.08 + intensity * 0.28) }
        return .clear
    }

    var textColor: Color {
        if isSelected { return .black }
        if isToday { return AppTheme.brand }
        return AppTheme.textSecondary
    }

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 10)
                    .fill(bgColor)

                if isToday && !isSelected {
                    RoundedRectangle(cornerRadius: 10)
                        .stroke(AppTheme.brand.opacity(0.6), lineWidth: 1.5)
                }

                VStack(spacing: 3) {
                    Text(dayNumber)
                        .font(AppFont.caption(isSelected ? 14 : 13))
                        .fontWeight(isToday || isSelected ? .bold : .medium)
                        .foregroundColor(textColor)

                    if intensity > 0 && !isSelected {
                        Circle()
                            .fill(intensity > 1 ? AppTheme.statusBad : AppTheme.brand.opacity(0.7))
                            .frame(width: 4, height: 4)
                    }
                }
            }
            .frame(height: 44)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Day Summary Card

struct DaySummaryCard: View {
    @EnvironmentObject var store: CaffeineStore
    let date: Date
    let entries: [CaffeineEntry]

    var totalCaffeine: Double {
        entries.reduce(0) { $0 + $1.caffeineAmount }
    }

    var dateTitle: String {
        if Calendar.current.isDateInToday(date) { return "Today" }
        if Calendar.current.isDateInYesterday(date) { return "Yesterday" }
        let f = DateFormatter()
        f.dateFormat = "EEEE, MMM d"
        return f.string(from: date)
    }

    var statusColor: Color {
        if totalCaffeine == 0 { return AppTheme.textMuted }
        if totalCaffeine < store.settings.dailyLimit * 0.5 { return AppTheme.statusGood }
        if totalCaffeine < store.settings.dailyLimit { return AppTheme.statusWarn }
        return AppTheme.statusBad
    }

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 6) {
                Text(dateTitle)
                    .font(AppFont.headline(16))
                    .foregroundColor(AppTheme.textPrimary)
                HStack(spacing: 8) {
                    Text("\(entries.count) entries")
                        .font(AppFont.caption(12))
                        .foregroundColor(AppTheme.textMuted)
                    if entries.count > 0 {
                        Text("·")
                            .foregroundColor(AppTheme.border)
                        Text(entries.map { $0.drinkType.icon }.prefix(3).joined())
                            .font(.system(size: 13))
                    }
                }
            }
            Spacer()
            VStack(alignment: .trailing, spacing: 4) {
                Text(String(format: "%.0f mg", totalCaffeine))
                    .font(AppFont.headline(22))
                    .foregroundColor(statusColor)
                    .monospacedDigit()
                Text(totalCaffeine > store.settings.dailyLimit ? "over limit" : "total")
                    .font(AppFont.caption(11))
                    .foregroundColor(AppTheme.textMuted)
            }
        }
        .padding(16)
        .background(AppTheme.bgCard)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(totalCaffeine > store.settings.dailyLimit ? AppTheme.statusBad.opacity(0.3) : AppTheme.border, lineWidth: 1)
        )
    }
}
