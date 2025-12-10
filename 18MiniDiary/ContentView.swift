//
//  ContentView.swift

//

import SwiftUI

struct ContentView: View {
    let persistenceController = CoreDataManager.shared
    @StateObject private var diaryViewModel = DiaryViewModel()
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false
    var body: some View {
        if hasSeenOnboarding {
            MainTabView()
                .environment(\.managedObjectContext, persistenceController.viewContext)
                .environmentObject(diaryViewModel)
        } else {
            OnboardingView()
        }
    }
}

#Preview {
    ContentView()
}
