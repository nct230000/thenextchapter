import SwiftUI

@main struct NextChapterApp: App {
    @State private var store = AppStore(reset: ProcessInfo.processInfo.arguments.contains("--reset-demo"))
    var body: some Scene {
        WindowGroup { RootView().environment(store).preferredColorScheme(.light) }
    }
}

struct RootView: View {
    @Environment(AppStore.self) private var store
    @State private var discoverStackID = UUID()
    @State private var location = false
    var body: some View {
        @Bindable var store = store
        TabView(selection: $store.selectedTab) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                NavigationStack {
                    Group {
                        switch tab {
                        case .discover: DiscoverView(selectedTab: $store.selectedTab)
                        case .saved: SavedView(selectedTab: $store.selectedTab)
                        case .plans: PlansView()
                        case .profile: ProfileView(selectedTab: $store.selectedTab, goToDiscoverHome: goToDiscoverHome)
                        }
                    }
                    .toolbar {
                        ToolbarItem(placement: .principal) {
                            Text("the next chapter.").font(ChapterTheme.label).foregroundStyle(ChapterTheme.ink).fixedSize()
                        }
                        ToolbarItem(placement: .topBarTrailing) {
                            Button { location = true } label: {
                                Text(store.city).font(ChapterTheme.small).fixedSize()
                            }.accessibilityLabel("Change city, currently " + store.city)
                        }
                    }
                    .toolbarBackground(ChapterTheme.cream, for: .navigationBar)
                    .toolbarBackground(.visible, for: .navigationBar)
                    .navigationBarTitleDisplayMode(.inline)
                }
                .id(tab == .discover ? discoverStackID : nil)
                .tabItem {
                    Label(tab.rawValue, systemImage: tab.glyph)
                }.tag(tab)
            }
        }.sheet(isPresented: $location) { LocationEditor() }
            .tint(ChapterTheme.green).font(ChapterTheme.body)
            .toolbarBackground(ChapterTheme.card, for: .tabBar)
            .toolbarBackground(.visible, for: .tabBar)
    }

    private func goToDiscoverHome() {
        discoverStackID = UUID()
        store.selectedTab = .discover
    }

}
