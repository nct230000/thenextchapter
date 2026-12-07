import SwiftUI

struct DiscoverView: View {
    @Environment(AppStore.self) private var store
    @Binding var selectedTab: AppTab
    @State private var filters = DiscoveryFilters()
    @State private var showFilters = false
    @State private var creating = false
    @State private var showInterests = false
    var body: some View {
        let results = filters.results(in: store.cityEvents)
        ChapterPage {
            PageHeading(title: "Discover events", subtitle: "Find a welcoming start in \(store.city).")
            TextField("Search events, venues or interests", text: $filters.search)
                .textFieldStyle(.roundedBorder)
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(ChapterTheme.ink.opacity(0.4))).submitLabel(.search)
            ScrollView(.horizontal) {
                HStack {
                    Menu {
                        Button("Any price") { filters.maximumPrice = nil }
                        Button("Free") { filters.maximumPrice = 0 }
                        ForEach([10, 20, 50], id: \.self) { price in
                            Button("Up to $\(price)") { filters.maximumPrice = price }
                        }
                    } label: {
                        FilterPill(title: priceTitle, selected: filters.maximumPrice != nil)
                    }
                    Menu {
                        Button("Any distance") { filters.maximumDistance = nil }
                        ForEach([5, 10, 15, 20], id: \.self) { miles in
                            Button("Within \(miles) miles") { filters.maximumDistance = miles }
                        }
                    } label: {
                        FilterPill(title: filters.maximumDistance.map { "Within \($0) miles" } ?? "Distance",
                                   selected: filters.maximumDistance != nil)
                    }
                    Button { showInterests = true } label: {
                        FilterPill(title: filters.interests.isEmpty ? "Interests" : filters.interests.sorted().joined(separator: ", "),
                                   selected: !filters.interests.isEmpty)
                    }
                    Menu {
                        Button("Any date") { filters.date = nil }
                        Button("Today") { filters.date = Date() }
                        Button("Choose date…") { showFilters = true }
                    } label: {
                        FilterPill(title: filters.date?.formatted(.dateTime.month(.abbreviated).day()) ?? "Date",
                                   selected: filters.date != nil)
                    }
                    Button { showFilters = true } label: {
                        Label("Filters & sort", systemImage: "line.3.horizontal.decrease")
                            .font(ChapterTheme.label).padding(12)
                            .background(ChapterTheme.card, in: RoundedRectangle(cornerRadius: 16))
                    }.buttonStyle(.plain)
                }
            }
            activeFilters
            Text("\(results.count) events · \(filters.includePast ? "Includes past events" : "Upcoming only")")
                .font(ChapterTheme.label).accessibilityIdentifier("result-count")
            if results.isEmpty {
                InfoCard(title: "No events found", detail: "Try clearing filters, choosing Richardson for sample listings, or creating an event in your city.")
                Button("Clear filters") { filters = DiscoveryFilters() }.buttonStyle(ChapterButtonStyle())
            }
            ForEach(results) { EventListing(event: $0) }
            Button("Create an event", systemImage: "plus") { creating = true }.buttonStyle(ChapterButtonStyle(primary: true))
            Button("Edit preferences") { selectedTab = .profile }.buttonStyle(ChapterButtonStyle())
        }
        .sheet(isPresented: $showFilters) { DiscoveryFilterSheet(filters: $filters) }
        .sheet(isPresented: $creating) { CreateEventView() }
        .sheet(isPresented: $showInterests) {
            NavigationStack {
                Form { DiscoveryInterestOptions(interests: $filters.interests) }
                    .navigationTitle("Interests").navigationBarTitleDisplayMode(.inline)
                    .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { showInterests = false } } }
            }.presentationDetents([.medium, .large])
        }
    }
    private var priceTitle: String {
        guard let price = filters.maximumPrice else { return "Price" }
        return price == 0 ? "Free" : "Up to $\(price)"
    }

    private var activeFilters: some View {
        ScrollView(.horizontal) {
            HStack {
                if let price = filters.maximumPrice { chip(price == 0 ? "Free" : "Up to $\(price)") { filters.maximumPrice = nil } }
                if let miles = filters.maximumDistance { chip("Within \(miles) mi") { filters.maximumDistance = nil } }
                ForEach(filters.interests.sorted(), id: \.self) { interest in
                    chip(interest) { filters.interests.remove(interest) }
                }
                if !filters.language.isEmpty { chip(filters.language) { filters.language = "" } }
                if let date = filters.date { chip(date.formatted(date: .abbreviated, time: .omitted)) { filters.date = nil } }
                if !filters.category.isEmpty { chip(filters.category) { filters.category = "" } }
                if !filters.tag.isEmpty { chip(filters.tag) { filters.tag = "" } }
                if !filters.ageGroup.isEmpty { chip(filters.ageGroup) { filters.ageGroup = "" } }
                if let size = filters.size { chip(size.rawValue) { filters.size = nil } }
                if filters.time != nil { chip("Start time") { filters.time = nil } }
                if filters.includePast { chip("Past included") { filters.includePast = false } }
            }
        }
    }
    private func chip(_ title: String, clear: @escaping () -> Void) -> some View {
        Button(action: clear) { Label(title, systemImage: "xmark.circle.fill") }
            .buttonStyle(.plain).font(ChapterTheme.small)
            .padding(.horizontal, 12).padding(.vertical, 8)
            .background(ChapterTheme.soft, in: Capsule())
            .accessibilityLabel("Remove filter: " + title)
    }
}

private struct DiscoveryFilterSheet: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Binding var filters: DiscoveryFilters
    var body: some View {
        NavigationStack {
            Form {
                Section("Event preferences") {
                    Picker("Event size", selection: $filters.size) {
                        Text("Any size").tag(nil as EventSize?)
                        ForEach(EventSize.allCases, id: \.self) { Text($0.rawValue).tag(Optional($0)) }
                    }
                    options("Age range", values: store.events.map(\.ageGroup), selection: $filters.ageGroup)
                    options("Event type", values: store.events.map(\.category), selection: $filters.category)
                    options("Event features", values: store.events.flatMap(\.tags), selection: $filters.tag)
                    options("Language", values: ["English", "Turkish", "Spanish"], selection: $filters.language)
                    Picker("Distance from central Richardson", selection: $filters.maximumDistance) {
                        Text("Any / unknown").tag(nil as Int?)
                        ForEach([5, 10, 15, 20], id: \.self) { Text("\($0) miles").tag(Optional($0)) }
                    }
                    Text("Distances are sample estimates. Locally created events have no distance estimate and are excluded by a distance filter.")
                        .font(.footnote)
                    Picker("Price", selection: $filters.maximumPrice) {
                        Text("Any price").tag(nil as Int?)
                        Text("Free").tag(Optional(0))
                        ForEach([10, 20, 50], id: \.self) { Text("Up to $\($0)").tag(Optional($0)) }
                    }
                }
                DiscoveryInterestOptions(interests: $filters.interests)
                Section("Date and time") {
                    Toggle("Include past events", isOn: $filters.includePast)
                    Toggle("Filter by date", isOn: enabled($filters.date))
                    if let date = Binding($filters.date) { DatePicker("Event date", selection: date, displayedComponents: .date) }
                    Toggle("Filter by start time", isOn: enabled($filters.time))
                    if let time = Binding($filters.time) {
                        Picker("Starts", selection: $filters.timeRule) {
                            ForEach(DiscoveryFilters.TimeRule.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                        }
                        DatePicker("Time", selection: time, displayedComponents: .hourAndMinute)
                    }
                }
                Picker("Sort by", selection: $filters.sort) {
                    ForEach(DiscoveryFilters.Sort.allCases, id: \.self) { Text($0.rawValue).tag($0) }
                }
                Button("Clear filters") { filters = DiscoveryFilters(search: filters.search) }
            }.navigationTitle("Filters & sort").navigationBarTitleDisplayMode(.inline)
                .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
    }
    private func options(_ title: String, values: [String], selection: Binding<String>) -> some View {
        Picker(title, selection: selection) {
            Text("Any").tag("")
            ForEach(Set(values).sorted(), id: \.self) { Text($0).tag($0) }
        }
    }
    private func enabled(_ value: Binding<Date?>) -> Binding<Bool> {
        Binding(get: { value.wrappedValue != nil }, set: { value.wrappedValue = $0 ? Date() : nil })
    }
}

struct EventDetailView: View {
    @Environment(AppStore.self) private var store
    let event: CommunityEvent
    @State private var planning = false
    @State private var leave = false
    @State private var removed = false
    var body: some View {
        ChapterPage {
            HStack(alignment: .top, spacing: 12) {
                PageHeading(title: event.title)
                Spacer(minLength: 0)
                EventStatusBadge(isPast: event.isPast).fixedSize()
            }
            Text("\(event.eventDate.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())) · \(event.time)").font(ChapterTheme.heading)
            PreferenceBadges(values: [event.priceLabel, event.category, event.languages])
            Text(event.venue + " · " + event.city).font(ChapterTheme.label)
            InfoCard(title: "Distance & travel", detail: event.travelLabel)
            Text(event.description)
            InfoCard(title: "Arrival", detail: event.arrivalInfo)
            Button(store.state.saved.contains(event.id) ? "♥ Saved for later · Remove" : "♡ Save for later") {
                removed = store.state.saved.contains(event.id)
                store.toggleSaved(event.id)
            }.buttonStyle(ChapterButtonStyle()).accessibilityIdentifier("save-event")
            if removed { Button("Undo removal") { store.toggleSaved(event.id); removed = false } }
            if store.state.joined.contains(event.id) {
                Button {
                    leave = true
                } label: {
                    Label(event.isPast ? "Marked as attended · Remove" : "You’re going · Leave event", systemImage: "checkmark.circle.fill")
                }
                .buttonStyle(ChapterButtonStyle())
            } else {
                Button("Mark as attending") { store.toggleJoined(event.id) }
                    .buttonStyle(ChapterButtonStyle(primary: true)).disabled(event.isPast).accessibilityIdentifier("join-event")
            }
            Button("Plan an outing", systemImage: "calendar") { planning = true }.buttonStyle(ChapterButtonStyle()).disabled(event.isPast)
            NavigationLink { AttendeesView(event: event) } label: { Text("View attendees") }
                .buttonStyle(ChapterButtonStyle(quiet: true))
        }.navigationTitle("Event details")
            .sheet(isPresented: $planning) { OutingPlanner(initial: Outing(eventID: event.id, eventSnapshot: event)) }
            .alert("Leave \(event.title)?", isPresented: $leave) {
                Button("Leave event", role: .destructive) { store.toggleJoined(event.id) }
                Button("Cancel", role: .cancel) {}
            }
    }
}

struct SavedView: View {
    @Environment(AppStore.self) private var store
    @State private var removedEvent: CommunityEvent?
    @State private var showPast = false

    var body: some View {
        let events = store.events.filter { showPast || !$0.isPast }.sorted { $0.startDate < $1.startDate }
        let attending = events.filter { store.state.joined.contains($0.id) }
        let favorites = events.filter { store.state.saved.contains($0.id) }
        ChapterPage {
            PageHeading(title: "Saved & attending")
            Button {
                showPast.toggle()
            } label: {
                Label(showPast ? "Hide past items" : "Show past items",
                      systemImage: showPast ? "line.3.horizontal.decrease.circle.fill" : "line.3.horizontal.decrease.circle")
            }
            .buttonStyle(.bordered).buttonBorderShape(.capsule)
            .accessibilityValue(showPast ? "Past items included" : "Upcoming items only")
            if let removedEvent {
                Button("Undo removing \(removedEvent.title)") {
                    store.toggleSaved(removedEvent.id)
                    self.removedEvent = nil
                }
            }
            Text("Attending").font(ChapterTheme.heading)
            if attending.isEmpty { Text(showPast ? "No attending events." : "No upcoming attending events.") }
            ForEach(attending) { EventListing(event: $0) }
            Text("Favorites").font(ChapterTheme.heading)
            if favorites.isEmpty { Text(showPast ? "No favorites yet." : "No upcoming favorites.") }
            ForEach(favorites) { event in
                HStack(spacing: 8) {
                    NavigationLink { EventDetailView(event: event) } label: {
                        HStack(spacing: 8) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(event.title).font(ChapterTheme.label)
                                Text("\(event.date) · \(event.startTime)").font(ChapterTheme.small)
                                Text(event.venue).font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
                            }
                            Spacer(minLength: 4)
                            if event.isPast { EventStatusBadge(isPast: true) }
                            Image(systemName: "chevron.right").font(.caption).accessibilityHidden(true)
                        }.frame(maxWidth: .infinity, alignment: .leading).contentShape(Rectangle())
                    }
                    .buttonStyle(.plain).accessibilityHint("Open event details")
                    Button {
                        store.toggleSaved(event.id)
                        removedEvent = event
                    } label: {
                        Image(systemName: "heart.fill").frame(width: 44, height: 44)
                    }
                    .buttonStyle(.plain).accessibilityLabel("Remove favorite: " + event.title)
                }
                .padding(12).background(ChapterTheme.card, in: RoundedRectangle(cornerRadius: 12))
            }
        }
    }
}

struct ReminderView: View {
    let event: CommunityEvent
    var body: some View {
        ChapterPage {
            PageHeading(title: "Reminders", subtitle: event.title)
            InfoCard(title: "Coming soon", detail: "App notifications are unavailable. Add an outing to Calendar and choose an alert in the calendar editor instead.")
            ForEach(["1 day before", "2 hours before", "30 minutes before"], id: \.self) { option in
                Button(option) {}.buttonStyle(ChapterButtonStyle()).disabled(true)
            }
        }.navigationTitle("Reminders")
    }
}

struct AttendeesView: View {
    let event: CommunityEvent
    @State private var planning = false
    var body: some View {
        ChapterPage {
            PageHeading(title: "Attendees")
            ChoiceCard(title: "Maya R.", detail: "Coffee & art · English")
            ChoiceCard(title: "Emre K.", detail: "Food & music · Turkish & English")
            ChoiceCard(title: "Priya S.", detail: "Music & cooking · English")
            Button("Plan an outing", systemImage: "calendar") { planning = true }.buttonStyle(ChapterButtonStyle(primary: true)).disabled(event.isPast)
        }.navigationTitle("Attendees")
            .sheet(isPresented: $planning) { OutingPlanner(initial: Outing(eventID: event.id, eventSnapshot: event)) }
    }
}

struct CreateEventView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var title = ""
    @State private var venue = ""
    @State private var city = "Richardson"
    @State private var details = ""
    @State private var arrival = ""
    @State private var date = Date().addingTimeInterval(86400)
    @State private var price = 0
    @State private var category = "Meet & mingle"
    @State private var language = "English"
    @State private var error = ""
    @State private var discard = false
    var body: some View {
        NavigationStack {
            Form {
                Section("Required details") {
                    TextField("Event title", text: $title)
                    TextField("Venue and address", text: $venue)
                    Picker("City", selection: $city) {
                        ForEach(AppStore.cities, id: \.self) { Text($0).tag($0) }
                    }.pickerStyle(.menu)
                    DatePicker("Starts", selection: $date, in: Date()...)
                    TextField("Description", text: $details, axis: .vertical)
                    Picker("Event type", selection: $category) {
                        ForEach(["Meet & mingle", "Food & culture", "Games", "Outdoors", "Music", "Art", "Family"], id: \.self) { Text($0).tag($0) }
                    }
                    TextField("Languages spoken", text: $language)
                    Stepper("Price $\(price)", value: $price, in: 0...500)
                }
                Section("Optional arrival details") { TextField("Meeting point, parking and accessibility", text: $arrival, axis: .vertical) }
                if !error.isEmpty {
                    Section { Text(error).foregroundStyle(.red) }
                }
            }.navigationTitle("Create an event").navigationBarTitleDisplayMode(.inline)
                .onAppear { city = AppStore.cities.contains(store.city) ? store.city : "Richardson" }
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) { Button("Cancel") { discard = true } }
                    ToolbarItem(placement: .confirmationAction) { Button("Create event") { save() } }
                }
                .confirmationDialog("Discard this event?", isPresented: $discard, titleVisibility: .visible) {
                    Button("Discard", role: .destructive) { dismiss() }
                }
        }.interactiveDismissDisabled()
    }
    private func save() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanCity = city.trimmingCharacters(in: .whitespacesAndNewlines)
        guard (3...80).contains(cleanTitle.count), !venue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !cleanCity.isEmpty, !details.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty,
              !language.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty, date > Date() else {
            error = "Enter a title of 3–80 characters, venue, city, description and language, and choose a future start time."
            return
        }
        let c = CommunityEvent.calendar.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        let event = CommunityEvent(id: UUID().uuidString, title: cleanTitle, category: category,
            day: c.year! * 10000 + c.month! * 100 + c.day!, startMinute: c.hour! * 60 + c.minute!, duration: 90,
            venue: venue, distance: 0, commuteMinutes: nil, price: price, size: .small, ageGroup: "All ages",
            tags: [category], languages: language, newcomers: 0, description: details,
            arrivalInfo: arrival.isEmpty ? "Contact the organizer for arrival details." : arrival,
            suggestedOutingName: cleanTitle, city: cleanCity, isUserCreated: true)
        store.addEvent(event)
        store.setCity(cleanCity)
        dismiss()
    }
}

private struct FilterPill: View {
    let title: String
    let selected: Bool

    var body: some View {
        HStack(spacing: 6) {
            if selected { Image(systemName: "checkmark").accessibilityHidden(true) }
            Text(title)
            Image(systemName: "chevron.down").font(.caption).accessibilityHidden(true)
        }
        .font(ChapterTheme.label).foregroundStyle(ChapterTheme.green)
        .padding(.horizontal, 12).frame(minHeight: 44)
        .background(selected ? ChapterTheme.soft.opacity(0.6) : ChapterTheme.card,
                    in: RoundedRectangle(cornerRadius: 16))
        .overlay(RoundedRectangle(cornerRadius: 16)
            .stroke(selected ? ChapterTheme.green : .clear, lineWidth: 1))
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

private struct DiscoveryInterestOptions: View {
    @Binding var interests: Set<String>

    var body: some View {
        Section {
            ForEach(PreferenceField.interest.choices, id: \.self) { interest in
                Toggle(interest, isOn: Binding(
                    get: { interests.contains(interest) },
                    set: { selected in
                        if selected { interests.insert(interest) } else { interests.remove(interest) }
                    }))
            }
            Button("Clear interests") { interests.removeAll() }.disabled(interests.isEmpty)
        } header: { Text("Choose multiple interests") }
          footer: { Text("Events can match any selected interest. Other filters still apply.") }
    }
}
