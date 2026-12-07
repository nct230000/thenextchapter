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
    var body: some View {
        @Bindable var store = store
        TabView(selection: $store.selectedTab) {
            ForEach(AppTab.allCases, id: \.self) { tab in
                NavigationStack {
                    Group {
                        switch tab {
                        case .discover: DiscoverView(selectedTab: $store.selectedTab)
                        case .saved: SavedView()
                        case .plans: PlansView()
                        case .profile: ProfileView(selectedTab: $store.selectedTab, goToDiscoverHome: goToDiscoverHome)
                        }
                    }
                    .toolbar {
                        homeBranding
                        ToolbarItem(placement: .principal) {
                            Menu {
                                Picker("City", selection: Binding(get: { store.city }, set: { store.setCity($0) })) {
                                    ForEach(AppStore.cities, id: \.self) { city in
                                        Text(city).tag(city)
                                    }
                                }
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: "mappin.and.ellipse")
                                    Text(store.city).lineLimit(1)
                                    Image(systemName: "chevron.down").font(.caption2)
                                }.font(ChapterTheme.small).foregroundStyle(ChapterTheme.green)
                            }
                            .accessibilityLabel("Change city, currently " + store.city)
                            .accessibilityHint("Choose a Dallas-area city")
                        }
                        ToolbarItem(placement: .topBarTrailing) {
                            NavigationLink { PlanRequestsView() } label: {
                                Image(systemName: "bell")
                                    .overlay(alignment: .topTrailing) {
                                        if store.notificationCount > 0 {
                                            Text(store.notificationCount > 99 ? "99+" : "\(store.notificationCount)")
                                                .font(.system(size: 10, weight: .bold))
                                                .foregroundStyle(.white).frame(width: 20, height: 20)
                                                .background(.red, in: Circle()).offset(x: 8, y: -8)
                                                .accessibilityHidden(true)
                                        }
                                    }
                            }
                            .accessibilityLabel("Notifications, \(store.notificationCount) unread items")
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
        }.tint(ChapterTheme.green).font(ChapterTheme.body)
            .toolbarBackground(ChapterTheme.card, for: .tabBar)
            .toolbarBackground(.visible, for: .tabBar)
    }

    @ToolbarContentBuilder
    private var homeBranding: some ToolbarContent {
        if #available(iOS 26.0, *) {
            ToolbarItem(placement: .topBarLeading) { homeButton }
                .sharedBackgroundVisibility(.hidden)
        } else {
            ToolbarItem(placement: .topBarLeading) { homeButton }
        }
    }

    private var homeButton: some View {
        Button(action: goToDiscoverHome) {
            Text("tnc")
                .font(ChapterTheme.label)
                .foregroundStyle(ChapterTheme.ink)
                .fixedSize()
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Discover home")
    }

    private func goToDiscoverHome() {
        discoverStackID = UUID()
        store.selectedTab = .discover
    }

}
