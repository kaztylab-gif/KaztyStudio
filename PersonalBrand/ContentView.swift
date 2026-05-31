import SwiftUI

struct ContentView: View {
    @StateObject private var diaryStore = DiaryStore()
    @StateObject private var loungeStore = LoungeStore()

    var body: some View {
        TabView {
            NavigationStack {
                HomeView()
            }
            .tabItem {
                Label("ホーム", systemImage: "house.fill")
            }

            NavigationStack {
                DiaryListView()
            }
            .tabItem {
                Label("ジャーナル", systemImage: "book.closed.fill")
            }

            NavigationStack {
                ProfileView()
            }
            .tabItem {
                Label("ラウンジ", systemImage: "person.crop.circle.fill")
            }
        }
        .tint(BrandStyle.accent)
        .environmentObject(diaryStore)
        .environmentObject(loungeStore)
        .onAppear {
            Task {
                await diaryStore.fetchEntries()
            }

            Task {
                await loungeStore.fetchContent()
            }
        }
    }
}
