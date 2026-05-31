import SwiftUI

struct ContentView: View {
    @StateObject private var diaryStore = DiaryStore()
    @StateObject private var loungeStore = LoungeStore()
    @State private var isShowingOpening = true

    var body: some View {
        ZStack {
            MainTabView()
                .environmentObject(diaryStore)
                .environmentObject(loungeStore)
                .opacity(isShowingOpening ? 0 : 1)

            if isShowingOpening {
                OpeningView()
                    .transition(.opacity)
            }
        }
        .onAppear {
            Task {
                await diaryStore.fetchEntries()
            }

            Task {
                await loungeStore.fetchContent()
            }
        }
        .task {
            try? await Task.sleep(for: .seconds(1.4))
            withAnimation(.easeOut(duration: 0.35)) {
                isShowingOpening = false
            }
        }
    }
}

struct MainTabView: View {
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
    }
}

struct OpeningView: View {
    var body: some View {
        ZStack {
            BrandBackground()

            Image("OpeningLogo")
                .resizable()
                .scaledToFit()
                .frame(width: 132, height: 132)
                .accessibilityLabel("Opening logo")
        }
        .ignoresSafeArea()
    }
}
