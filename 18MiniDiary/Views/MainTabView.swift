import SwiftUI


struct MainTabView: View {
    @EnvironmentObject var viewModel: DiaryViewModel
    @StateObject private var themeManager = ThemeManager.shared
    @State private var selectedTab = 0
    @State private var animateTabs = false
    
    var body: some View {
        TabView(selection: $selectedTab) {
            CalendarView()
                .environmentObject(viewModel)
                .tabItem {
                    Image(systemName: "calendar")
                    Text("Calendar")
                }
                .tag(0)
            
            WriteEntryView()
                .environmentObject(viewModel)
                .tabItem {
                    Image(systemName: "pencil.circle")
                    Text("Write")
                }
                .tag(1)
            
            AllEntriesView()
                .environmentObject(viewModel)
                .tabItem {
                    Image(systemName: "book")
                    Text("Entries")
                }
                .tag(2)
            
            StatsView()
                .environmentObject(viewModel)
                .tabItem {
                    Image(systemName: "chart.bar")
                    Text("Stats")
                }
                .tag(3)
            
            SettingsView()
                .environmentObject(viewModel)
                .tabItem {
                    Image(systemName: "gearshape")
                    Text("Settings")
                }
                .tag(4)
        }
        .accentColor(Color("AccentColor"))
        .onAppear {
            withAnimation(.easeInOut(duration: 0.8)) {
                animateTabs = true
            }
        }
        .onChange(of: selectedTab) { newValue in
            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                // Add haptic feedback for tab changes
                let impactFeedback = UIImpactFeedbackGenerator(style: .light)
                impactFeedback.impactOccurred()
            }
        }
                        .preferredColorScheme(themeManager.currentColorScheme)
    }
}

#Preview {
    MainTabView()
}
