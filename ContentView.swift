import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: CaffeineStore
    @State private var selectedTab: Tab = .home
    @State private var showAddSheet  = false
    @State private var showSplash    = true

    enum Tab { case home, insights, calendar }

    var body: some View {
        ZStack {
            if showSplash {
                SplashScreen()
                    .transition(.opacity)
                    .zIndex(10)
            } else {
                AppTheme.bgPrimary.ignoresSafeArea()

                Group {
                    switch selectedTab {
                    case .home:     HomeScreen(showAddSheet: $showAddSheet)
                    case .insights: InsightsScreen()
                    case .calendar: CalendarScreen()
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .safeAreaInset(edge: .bottom, spacing: 0) {
                    FloatingTabBar(selectedTab: $selectedTab, showAddSheet: $showAddSheet)
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddIntakeSheet(isPresented: $showAddSheet)
                .environmentObject(store)
        }
        .preferredColorScheme(.dark)
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
                withAnimation(.easeInOut(duration: 0.45)) { showSplash = false }
            }
        }
    }
}

// ─────────────────────────────────────────────────────────
// MARK: - Floating Tab Bar
// ─────────────────────────────────────────────────────────
// Layout:  [ Home · Insights · History ]    [+]
//           grouped pill (left)         standalone add (right)

struct FloatingTabBar: View {
    @Binding var selectedTab: ContentView.Tab
    @Binding var showAddSheet: Bool

    var body: some View {
        HStack(alignment: .center, spacing: 14) {

            // ── LEFT PILL — three nav tabs grouped ─────────
            ZStack {
                // Pill shell
                Capsule()
                    .fill(Color(hex: "1C1C1E"))
                    .shadow(color: .black.opacity(0.55), radius: 24, y: 8)
                    .overlay(
                        Capsule()
                            .stroke(
                                LinearGradient(
                                    colors: [AppTheme.brand.opacity(0.35), AppTheme.border.opacity(0.5)],
                                    startPoint: .topLeading, endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )

                // Cream foam watermark
                CreamFoamShape()
                    .fill(AppTheme.brand.opacity(0.04))
                    .clipShape(Capsule())

                // Three tabs with thin dividers
                HStack(spacing: 0) {
                    FloatingTabItem(
                        icon: "house.fill",
                        label: "Home",
                        tab: .home,
                        selected: $selectedTab
                    )

                    Rectangle()
                        .fill(AppTheme.border.opacity(0.7))
                        .frame(width: 1, height: 20)

                    FloatingTabItem(
                        icon: "chart.bar.xaxis",
                        label: "Insights",
                        tab: .insights,
                        selected: $selectedTab
                    )

                    Rectangle()
                        .fill(AppTheme.border.opacity(0.7))
                        .frame(width: 1, height: 20)

                    FloatingTabItem(
                        icon: "calendar",
                        label: "History",
                        tab: .calendar,
                        selected: $selectedTab
                    )
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 10)
            }
            .frame(height: 66)
            .fixedSize()

            // ── STANDALONE + BUTTON ────────────────────────
            Button {
                showAddSheet = true
            } label: {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [AppTheme.brand, AppTheme.brandDark],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 56, height: 56)
                        .shadow(color: AppTheme.brand.opacity(0.55), radius: 14, y: 4)
                    Image(systemName: "plus")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.black)
                }
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
        .frame(maxWidth: .infinity, alignment: .center)
    }
}

// ─────────────────────────────────────────────────────────
// MARK: - Individual Tab Item
// ─────────────────────────────────────────────────────────

struct FloatingTabItem: View {
    let icon: String
    let label: String
    let tab: ContentView.Tab
    @Binding var selected: ContentView.Tab

    var isSelected: Bool { selected == tab }

    var body: some View {
        Button {
            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { selected = tab }
        } label: {
            VStack(spacing: 3) {
                ZStack {
                    if isSelected {
                        Capsule()
                            .fill(AppTheme.brand.opacity(0.18))
                            .frame(width: 36, height: 26)
                    }
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: isSelected ? .semibold : .regular))
                        .foregroundColor(isSelected ? AppTheme.brand : AppTheme.textMuted)
                        .scaleEffect(isSelected ? 1.08 : 1.0)
                        .animation(.spring(response: 0.3), value: isSelected)
                }
                Text(label)
                    .font(.system(size: 9, weight: .medium, design: .rounded))
                    .foregroundColor(isSelected ? AppTheme.brand : AppTheme.textMuted.opacity(0.7))
            }
            .frame(width: 62)
            .padding(.vertical, 2)
        }
        .buttonStyle(.plain)
    }
}

// ─────────────────────────────────────────────────────────
// MARK: - Cream Foam Shape (pill inner watermark)
// ─────────────────────────────────────────────────────────

struct CreamFoamShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width, h = rect.height
        path.move(to: CGPoint(x: 0, y: h * 0.6))
        path.addCurve(
            to:       CGPoint(x: w * 0.30, y: h * 0.30),
            control1: CGPoint(x: w * 0.05, y: h * 0.20),
            control2: CGPoint(x: w * 0.15, y: h * 0.10)
        )
        path.addCurve(
            to:       CGPoint(x: w * 0.65, y: h * 0.45),
            control1: CGPoint(x: w * 0.45, y: h * 0.50),
            control2: CGPoint(x: w * 0.50, y: h * 0.20)
        )
        path.addCurve(
            to:       CGPoint(x: w,         y: h * 0.35),
            control1: CGPoint(x: w * 0.80,  y: h * 0.70),
            control2: CGPoint(x: w * 0.90,  y: h * 0.20)
        )
        path.addLine(to: CGPoint(x: w, y: h))
        path.addLine(to: CGPoint(x: 0, y: h))
        path.closeSubpath()
        return path
    }
}
