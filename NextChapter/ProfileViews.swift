import SwiftUI

struct ProfileView: View {
    @Environment(AppStore.self) private var store
    @Binding var selectedTab: AppTab
    let goToDiscoverHome: () -> Void
    @State private var editor: PreferenceField?
    @State private var name = ""
    @State private var bio = ""
    var body: some View {
        ChapterPage {
            PageHeading(title: "Your profile")
            VStack(alignment: .leading, spacing: 14) {
                Label("About you", systemImage: "person.crop.circle").font(ChapterTheme.heading)
                TextField("Display name (optional)", text: $name).chapterInput()
                    .onChange(of: name) { _, value in store.setProfile(name: String(value.prefix(80)), bio: bio) }
                TextField("A little about you (optional)", text: $bio, axis: .vertical).chapterInput()
                    .onChange(of: bio) { _, value in store.setProfile(name: name, bio: String(value.prefix(500))) }
            }.chapterCard()
            Text("Event preferences").font(ChapterTheme.heading).accessibilityAddTraits(.isHeader)
            preference(.culture, label: "Culture you’d like to explore", value: store.state.preferences.culture)
            preference(.language, label: "Event language", value: store.state.preferences.language)
            preference(.interest, label: "Interests", value: store.state.preferences.interest)
            preference(.distance, label: "Distance from central \(store.city)", value: store.state.preferences.distance)
            preference(.budget, label: "Budget", value: store.state.preferences.budget)
            Label("Saved automatically", systemImage: "checkmark.circle")
                .font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
            NavigationLink { MatchesView() } label: { Label("See events for you", systemImage: "sparkles") }.buttonStyle(ChapterButtonStyle(primary: true))
            NavigationLink { HelpView() } label: { Label("Help & settings", systemImage: "questionmark.circle") }.buttonStyle(ChapterButtonStyle())
        }
        .onAppear { name = store.state.displayName ?? ""; bio = store.state.bio ?? "" }
        .sheet(item: $editor) { field in PreferenceEditor(field: field) }
    }
    private func preference(_ field: PreferenceField, label: String, value: String) -> some View {
        Button { editor = field } label: {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(label).font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
                    Text(value).font(ChapterTheme.label)
                }
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.caption.weight(.semibold))
                    .foregroundStyle(ChapterTheme.muted).accessibilityHidden(true)
            }.chapterCard()
        }.buttonStyle(.plain).accessibilityHint("Edit preference")
    }
}

struct PreferenceEditor: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let field: PreferenceField
    var body: some View {
        NavigationStack {
            ChapterPage {
                PageHeading(title: title)
                if field == .interest {
                    ForEach(field.choices, id: \.self) { choice in
                        Button {
                            var preferences = store.state.preferences
                            var interests = preferences.selectedInterests
                            if interests.contains(choice) { interests.remove(choice) } else { interests.insert(choice) }
                            preferences.selectedInterests = interests
                            store.setPreferences(preferences)
                        } label: { ChoiceCard(title: choice, selected: store.state.preferences.selectedInterests.contains(choice)) }.buttonStyle(.plain)
                    }
                    Button("Clear interests") {
                        var preferences = store.state.preferences
                        preferences.selectedInterests = []
                        store.setPreferences(preferences)
                    }
                } else {
                    ForEach(choices, id: \.self) { choice in
                        Button {
                            var preferences = store.state.preferences
                            preferences[keyPath: field.value] = choice
                            store.setPreferences(preferences)
                        } label: { ChoiceCard(title: choice, selected: current == choice) }.buttonStyle(.plain)
                    }
                }
            }.navigationTitle("Edit preference").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }.tint(ChapterTheme.green)
    }
    private var title: String {
        switch field {
        case .culture: "Culture you’d like to explore"
        case .language: "Preferred event language"
        case .interest: "Your interests"
        case .distance: "Preferred distance"
        case .budget: "Preferred budget"
        }
    }
    private var current: String { store.state.preferences[keyPath: field.value] }
    private var choices: [String] { field.choices.contains(current) ? field.choices : [current] + field.choices }
}

struct MatchesView: View {
    @Environment(AppStore.self) private var store
    var body: some View {
        let preferences = store.state.preferences
        let events = preferences.matches(in: store.cityEvents)
        ChapterPage {
            PageHeading(title: "Events for you", subtitle: "Upcoming events in \(store.city) that meet your selected preferences.")
            InfoCard(title: "Your preferences", detail: "\(preferences.culture) · \(preferences.language)\n\(preferences.interest) · \(preferences.distance) · \(preferences.budget)")
            Text("\(events.count) matching events").font(ChapterTheme.label)
            if events.isEmpty { InfoCard(title: "No matches yet", detail: "Use Back to edit preferences, or browse Discover for more events.") }
            ForEach(events) { event in
                EventListing(event: event)
                Text("Why this event · " + preferences.reasons(for: event)).font(ChapterTheme.small)
            }
        }.navigationTitle("Events for you")
    }
}

struct HelpView: View {
    @Environment(AppStore.self) private var store
    @State private var reset = false
    var body: some View {
        ChapterPage {
            PageHeading(title: "Help & settings")
            InfoCard(title: "Find an event", detail: "Choose your city in the top bar. Search by title, venue or feature. Quick filters narrow upcoming listings. Tap a filter chip to remove it. Filters & sort contains date, time, language and more.")
            InfoCard(title: "Save or attend", detail: "The heart saves an event for later. Mark as attending records your intent on this device. Both are available in Saved. Contact the venue for admission. Leaving asks for confirmation.")
            InfoCard(title: "Plan an outing", detail: "Choose an event, enter a meeting place and time, then review and confirm. Guests, transport and your message are optional. The progress bar shows your current step. Use Back to edit earlier answers. Change event preserves your details and asks before resetting meeting time.")
            InfoCard(title: "Invite others", detail: "Select guests and save an outing to add their requests to Notifications → Sent. Use Share invitations to send the outing details through your messaging app.")
            InfoCard(title: "Calendar and reminders", detail: "Open a plan, tap Add to calendar, then use Add in Apple’s calendar editor. Cancel leaves your calendar unchanged. App reminders are coming soon and send no notifications.")
            InfoCard(title: "Preferences and privacy", detail: "Profile changes save automatically. Interests support multiple selections. Events for you applies your preferences and explains each result. This prototype uses a local profile without an online account. Your data stays on this device unless you share it.")
            InfoCard(title: "Create an event", detail: "Discover → Create an event adds a local listing with your city, venue, date, price and description. Public publishing, online sign-up, live maps and live attendance require a connected service and are unavailable in this prototype.")
            Button("Clear local app data", role: .destructive) { reset = true }.buttonStyle(ChapterButtonStyle())
        }.navigationTitle("Help")
            .confirmationDialog("Clear all local app data?", isPresented: $reset, titleVisibility: .visible) {
                Button("Clear data", role: .destructive) { store.reset(); store.selectedTab = .discover }
            } message: { Text("Deletes saved events, attendance, preferences, created listings and outing plans from this device.") }
    }
}
