import SwiftUI

struct ContentView: View {
    @EnvironmentObject var store: CaffeineStore
    @State private var selectedTab: Tab = .home
    @State private var showAddSheet = false

    enum Tab {
        case home, calendar, settings
    }

    var body: some View {
        ZStack {
            AppTheme.bgPrimary.ignoresSafeArea()

            Group {
                switch selectedTab {
                case .home:
                    HomeScreen(showAddSheet: $showAddSheet)
                case .calendar:
                    CalendarScreen()
                case .settings:
                    SettingsScreen()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            // Push content above tab bar using safeAreaInset
            .safeAreaInset(edge: .bottom, spacing: 0) {
                CustomTabBar(selectedTab: $selectedTab, showAddSheet: $showAddSheet)
            }
        }
        .sheet(isPresented: $showAddSheet) {
            AddIntakeSheet(isPresented: $showAddSheet)
                .environmentObject(store)
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Custom Tab Bar

struct CustomTabBar: View {
    @Binding var selectedTab: ContentView.Tab
    @Binding var showAddSheet: Bool

    var body: some View {
        VStack(spacing: 0) {
            // Top border line
            Rectangle()
                .fill(AppTheme.border)
                .frame(height: 0.5)

            HStack(spacing: 0) {
                TabBarItem(icon: "house.fill", label: "Home", tab: .home, selected: $selectedTab)

                Spacer()

                // Center Add Button — lifted above bar
                Button {
                    showAddSheet = true
                } label: {
                    ZStack {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [AppTheme.brand, AppTheme.brandDark],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(width: 58, height: 58)
                            .shadow(color: AppTheme.brand.opacity(0.5), radius: 14, y: 4)
                        Image(systemName: "plus")
                            .font(.system(size: 24, weight: .bold))
                            .foregroundColor(.black)
                    }
                }
                .offset(y: -14)

                Spacer()

                TabBarItem(icon: "calendar", label: "Calendar", tab: .calendar, selected: $selectedTab)
                TabBarItem(icon: "gearshape.fill", label: "Settings", tab: .settings, selected: $selectedTab)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 4)
            .background(AppTheme.tabBarBg)
        }
        // Extend background into home indicator area
        .background(AppTheme.tabBarBg.ignoresSafeArea(edges: .bottom))
    }
}

struct TabBarItem: View {
    let icon: String
    let label: String
    let tab: ContentView.Tab
    @Binding var selected: ContentView.Tab

    var isSelected: Bool { selected == tab }

    var body: some View {
        Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selected = tab
            }
        } label: {
            VStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? AppTheme.brand : AppTheme.textMuted)
                    .scaleEffect(isSelected ? 1.1 : 1.0)
                    .animation(.spring(response: 0.3), value: isSelected)
                Text(label)
                    .font(AppFont.caption(10))
                    .foregroundColor(isSelected ? AppTheme.brand : AppTheme.textMuted)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }
}
