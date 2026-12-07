import Foundation
import Observation

enum EventSize: String, CaseIterable, Codable {
    case small = "Small group"
    case medium = "Medium group"
    case large = "Large group"
}

struct CommunityEvent: Identifiable, Hashable, Codable {
    let id: String
    let title: String
    let category: String
    let day: Int
    let startMinute: Int
    let duration: Int
    let venue: String
    let distance: Double
    let commuteMinutes: Int?
    let price: Int
    let size: EventSize
    let ageGroup: String
    let tags: [String]
    let languages: String
    let newcomers: Int
    let description: String
    let arrivalInfo: String
    let suggestedOutingName: String

    static let potluck = CommunityEvent(
        id: "potluck", title: "A table for new beginnings", category: "Food & culture",
        day: 20261024, startMinute: 17 * 60, duration: 120,
        venue: "Cedar Community Kitchen", distance: 2.1, commuteMinutes: 15, price: 0,
        size: .medium, ageGroup: "All ages", tags: ["Indoors", "Step-free entrance", "Vegetarian options"],
        languages: "Turkish & English", newcomers: 12,
        description: "Share a relaxed potluck, Turkish tea, and stories. Your host introduces the table, so you never have to break into a conversation.",
        arrivalInfo: "Indoors · Step-free entrance · Vegetarian options", suggestedOutingName: "Our first Dallas potluck")
    static let coffee = CommunityEvent(
        id: "coffee", title: "Coffee, conversation & connection", category: "Meet & mingle",
        day: 20261025, startMinute: 10 * 60, duration: 90,
        venue: "Chapter House Café", distance: 1.4, commuteMinutes: 10, price: 0,
        size: .small, ageGroup: "Adults", tags: ["Indoors", "Conversation", "Coffee", "Newcomers"],
        languages: "English", newcomers: 10,
        description: "Small tables and friendly conversation prompts make it easy to meet others making Dallas home. All English levels welcome.",
        arrivalInfo: "When you arrive, meet with the host and they will introduce you to everyone else!", suggestedOutingName: "Our first Dallas coffee")
    static let bingo = CommunityEvent(
        id: "bingo", title: "Bingo & Board Games", category: "Games",
        day: 20261101, startMinute: 19 * 60, duration: 90,
        venue: "Diner Café", distance: 1.1, commuteMinutes: 5, price: 5,
        size: .small, ageGroup: "All ages", tags: ["Indoors", "Board games", "Beginner-friendly"],
        languages: "English", newcomers: 8,
        description: "Join us for a night of bingo and board games! Play either or play both. Bring your own board game or play one of ours. Our hosts will be happy to fill you in on the rules.",
        arrivalInfo: "Indoor seating · Beginner-friendly · Food and drinks purchased separately", suggestedOutingName: "Dallas game night")
    static let walk = CommunityEvent(
        id: "walk", title: "Morning Walk Club", category: "Meet & mingle",
        day: 20261107, startMinute: 9 * 60, duration: 60,
        venue: "Local Park", distance: 1.4, commuteMinutes: 10, price: 0,
        size: .large, ageGroup: "Adults", tags: ["Outdoors", "Conversation", "Casual", "Newcomers"],
        languages: "English", newcomers: 16,
        description: "Get your steps in while getting to know members of your community. Perhaps you'll walk away with a new friend.",
        arrivalInfo: "Meet at the Gazebo · Walk begins promptly at 9:10AM", suggestedOutingName: "Morning Walk at the Park")
    static let brunch = CommunityEvent(
        id: "brunch", title: "Ladies' Brunch", category: "Meet & mingle",
        day: 20261108, startMinute: 12 * 60, duration: 120,
        venue: "Brunch Spot", distance: 2.4, commuteMinutes: 20, price: 30,
        size: .small, ageGroup: "Adults", tags: ["Indoors", "Conversation", "Women", "Brunch"],
        languages: "English", newcomers: 4,
        description: "Enjoy brunch while getting to know women in your local community.",
        arrivalInfo: "Free Street Parking · Pay for Yourself", suggestedOutingName: "Brunch with Dallas Women")
    static let puzzles = CommunityEvent(
        id: "puzzles", title: "Puzzles & Play", category: "Games & Movies",
        day: 20261108, startMinute: 18 * 60, duration: 90,
        venue: "Public Library", distance: 1.4, commuteMinutes: 10, price: 0,
        size: .small, ageGroup: "All Ages", tags: ["Indoors", "Puzzles", "Casual", "Movie", "Library"],
        languages: "English", newcomers: 5,
        description: "Work on jigsaw puzzles while a cozy fall movie plays. Bring your own puzzle or work on one of the library's. Come to connect (puzzle pieces) and/or enjoy a movie.",
        arrivalInfo: "First floor large meeting room 1 · Vote on a movie · Have fun connecting!", suggestedOutingName: "Puzzle Night at the Library")
    static let storytime = CommunityEvent(
        id: "storytime", title: "Children's Storytime", category: "Meet & mingle",
        day: 20261114, startMinute: 17 * 60, duration: 60,
        venue: "Public Library", distance: 1.4, commuteMinutes: 10, price: 0,
        size: .small, ageGroup: "All Ages", tags: ["Indoors", "Parents", "Casual", "Library"],
        languages: "English", newcomers: 6,
        description: "Bring your children to storytime and chat with other parents.",
        arrivalInfo: "Children's corner of library · Low volume please", suggestedOutingName: "Children's Storytime at the Library")

    var city = "Richardson"
    var isUserCreated = false
    static let archived = [potluck, coffee, bingo, walk, brunch, puzzles, storytime]
    // Keep the original listings available to previously saved events and outings.
    static let upcomingSamples: [CommunityEvent] = archived.enumerated().map { index, event in
        CommunityEvent(id: event.id + "-dec2026", title: event.title, category: event.category,
            day: 20261205 + index, startMinute: event.startMinute, duration: event.duration,
            venue: event.venue, distance: event.distance, commuteMinutes: event.commuteMinutes,
            price: event.price, size: event.size, ageGroup: event.ageGroup, tags: event.tags,
            languages: event.languages, newcomers: event.newcomers, description: event.description,
            arrivalInfo: event.arrivalInfo, suggestedOutingName: event.suggestedOutingName)
    }
    static let dallasEvents: [CommunityEvent] = [
        CommunityEvent(
            id: "dallas-art-dec2026", title: "Sketch & connect", category: "Art & culture",
            day: 20261212, startMinute: 11 * 60, duration: 90,
            venue: "Oak Lawn Community Art Room", distance: 3.2, commuteMinutes: 12, price: 0,
            size: .medium, ageGroup: "Adults", tags: ["Indoors", "Art", "Beginner-friendly", "Newcomers"],
            languages: "English & Spanish", newcomers: 12,
            description: "Meet fellow Dallas newcomers over simple sketching prompts. Materials are provided, and no drawing experience is needed.",
            arrivalInfo: "Meet inside the main entrance · Step-free access · Materials provided",
            suggestedOutingName: "Our first Dallas art morning", city: "Dallas"),
        CommunityEvent(
            id: "dallas-picnic-dec2026", title: "A picnic with new neighbors", category: "Food & culture",
            day: 20261213, startMinute: 12 * 60, duration: 120,
            venue: "Downtown Community Lawn", distance: 1.8, commuteMinutes: 8, price: 0,
            size: .large, ageGroup: "All ages", tags: ["Outdoors", "Food", "Family", "Newcomers"],
            languages: "English", newcomers: 20,
            description: "Bring your lunch and meet people making Dallas home. Friendly hosts introduce small groups, with lawn games for anyone who wants to join in.",
            arrivalInfo: "Meet by the picnic tables · Bring lunch and a blanket · Weather dependent",
            suggestedOutingName: "Lunch with our new Dallas neighbors", city: "Dallas"),
        CommunityEvent(
            id: "dallas-music-dec2026", title: "Acoustic evening & easy conversation", category: "Music",
            day: 20261214, startMinute: 18 * 60 + 30, duration: 90,
            venue: "Bishop Arts Neighborhood Lounge", distance: 4.5, commuteMinutes: 18, price: 10,
            size: .small, ageGroup: "Adults", tags: ["Indoors", "Music", "Conversation", "Newcomers"],
            languages: "English", newcomers: 8,
            description: "Settle in for a relaxed acoustic set and conversation between songs. A host welcomes everyone and helps introduce neighbors arriving on their own.",
            arrivalInfo: "Check in at the front desk · Seated event · Drinks purchased separately",
            suggestedOutingName: "Our Dallas acoustic night", city: "Dallas")
    ]
    static let all = archived + upcomingSamples + dallasEvents
    static let calendar = Calendar(identifier: .gregorian)
    static func find(_ id: String) -> CommunityEvent { all.first { $0.id == id } ?? potluck }

    var startDate: Date {
        calendarDate(year: day / 10000, month: day / 100 % 100, day: day % 100, minute: startMinute)
    }
    var endDate: Date { startDate.addingTimeInterval(Double(duration * 60)) }
    var isPast: Bool { endDate <= Date() }
    var travelLabel: String {
        guard !isUserCreated else { return "Travel estimate unavailable · Check your route" }
        return String(format: "%.1f miles · ~%d min driving from central %@ (sample)", distance, commuteMinutes ?? 0, city)
    }
    var interests: Set<String> {
        var values = Set(tags)
        if category.contains("Food") || tags.contains("Brunch") { values.insert("Food") }
        if category.contains("Games") { values.insert("Games") }
        if tags.contains("Outdoors") { values.insert("Outdoors") }
        if tags.contains("Parents") { values.insert("Family") }
        return values
    }
    var eventDate: Date {
        calendarDate(year: day / 10000, month: day / 100 % 100, day: day % 100, minute: 12 * 60)
    }
    var date: String { eventDate.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()) }
    var startTime: String { formattedTime(startMinute) }
    var time: String { "\(startTime)–\(formattedTime(startMinute + duration))" }
    var meetingTime: String { formattedTime(startMinute - 15) }
    var priceLabel: String { price == 0 ? "Free" : "$\(price)" }
    private func formattedTime(_ minute: Int) -> String {
        calendarDate(year: 2000, month: 1, day: 1, minute: minute).formatted(.dateTime.hour().minute())
    }
    private func calendarDate(year: Int, month: Int, day: Int, minute: Int) -> Date {
        Self.calendar.date(from: DateComponents(year: year, month: month, day: day, hour: minute / 60, minute: minute % 60))!
    }
}

struct Preferences: Codable, Equatable {
    var culture = "No preference"
    var language = "Any language"
    var interest = "Choose interests"
    var distance = "10 miles"
    var budget = "Any price"

    private enum CodingKeys: String, CodingKey { case culture, language, interest, distance, budget, nearby }

    init() {}

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        culture = try values.decodeIfPresent(String.self, forKey: .culture) ?? culture
        language = try values.decodeIfPresent(String.self, forKey: .language) ?? language
        interest = try values.decodeIfPresent(String.self, forKey: .interest) ?? interest
        let legacy = try values.decodeIfPresent(String.self, forKey: .nearby)?.components(separatedBy: " · ") ?? []
        distance = try values.decodeIfPresent(String.self, forKey: .distance) ?? legacy.first ?? distance
        budget = try values.decodeIfPresent(String.self, forKey: .budget) ?? legacy.dropFirst().first ?? budget
    }

    func encode(to encoder: Encoder) throws {
        var values = encoder.container(keyedBy: CodingKeys.self)
        try values.encode(culture, forKey: .culture)
        try values.encode(language, forKey: .language)
        try values.encode(interest, forKey: .interest)
        try values.encode(distance, forKey: .distance)
        try values.encode(budget, forKey: .budget)
    }

    var selectedInterests: Set<String> {
        get { interest == "Choose interests" || interest == "No preference" ? [] : Set(interest.components(separatedBy: " · ")) }
        set { interest = newValue.isEmpty ? "Choose interests" : newValue.sorted().joined(separator: " · ") }
    }
    func matches(in events: [CommunityEvent], now: Date = Date()) -> [CommunityEvent] {
        let maximumDistance = Double(distance.split(separator: " ").first ?? "")
        let maximumPrice = budget == "Free only" ? 0 : budget.split(separator: "$").dropFirst().first.flatMap { Int($0) }
        return events.filter { event in
            event.endDate > now && (maximumDistance.map { !event.isUserCreated && event.distance <= $0 } ?? true)
                && (maximumPrice.map { event.price <= $0 } ?? true)
                && (language == "Any language" || event.languages.localizedStandardContains(language))
                && (culture == "No preference" || event.languages.localizedStandardContains(culture) || event.tags.contains(culture))
                && (selectedInterests.isEmpty || !selectedInterests.isDisjoint(with: event.interests))
        }.sorted { $0.startDate < $1.startDate }
    }
    var matches: [CommunityEvent] { matches(in: CommunityEvent.all) }
    func reasons(for event: CommunityEvent) -> String {
        var reasons = [event.priceLabel, event.languages + " spoken"]
        if !event.isUserCreated { reasons.append(String(format: "%.1f miles from central %@", event.distance, event.city)) }
        reasons += selectedInterests.intersection(event.interests).sorted()
        if culture != "No preference", event.languages.contains(culture) { reasons.append(culture + " cultural connection") }
        return reasons.joined(separator: " · ")
    }
}

struct Outing: Identifiable, Codable, Equatable {
    var id = UUID()
    var eventID = "potluck-dec2026"
    var name = ""
    var people: Set<String> = []
    var meetingPoint = ""
    var meetingTime = ""
    var transport = ""
    var note = ""
    var visibility = "Invite-only"
    var reminder = "1 day before"
    var eventSnapshot: CommunityEvent?
    var meetingDate: Date?
    var sharedAt: Date?
    var event: CommunityEvent { eventSnapshot ?? CommunityEvent.find(eventID) }
    var status: String {
        if sharedAt != nil { return "Plan shared · replies not tracked" }
        return people.isEmpty ? "Just you" : "Selected invitees · not sent"
    }
    var invitationText: String {
        "Join me for \(name)!\n\(event.title)\n\(event.date) · \(event.time)\n\(event.venue), \(event.city)\nMeet at \(meetingPoint), \(meetingTime).\nTransport: \(transport)\n\(note)\nPlease reply to the sender to coordinate. This message does not reserve event admission."
    }
    var isComplete: Bool {
        (3...80).contains(name.trimmingCharacters(in: .whitespacesAndNewlines).count) &&
        !meetingPoint.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !meetingTime.isEmpty && name.count <= 80
    }
}

enum InvitationResponse: String, Codable, CaseIterable {
    case pending = "Awaiting reply"
    case accepted = "Accepted"
    case declined = "Declined"
    case cancelled = "Cancelled"
}

struct PlanInvitation: Identifiable, Codable, Equatable {
    var id = UUID()
    var outing: Outing
    var person: String
    var incoming: Bool
    var response = InvitationResponse.pending
    var read = false
}

struct DemoState: Codable {
    var saved: Set<String> = []
    var joined: Set<String> = []
    var reminders: [String: String] = [:]
    var preferences = Preferences()
    var outings: [Outing] = []
    var city: String?
    var customEvents: [CommunityEvent]?
    var invitations: [PlanInvitation]?
    var displayName: String?
    var bio: String?
}

@Observable final class AppStore {
    static let cities = ["Dallas", "Richardson", "Plano", "Garland", "Irving",
                         "Frisco", "Allen", "McKinney", "Carrollton", "Addison"]
    var selectedTab: AppTab = .discover
    private(set) var state: DemoState
    private let defaults: UserDefaults
    private let now: () -> Date
    private let key = "NextChapter.demo.v1"

    init(defaults: UserDefaults = .standard, reset: Bool = false, now: @escaping () -> Date = Date.init) {
        self.defaults = defaults
        self.now = now
        if reset { defaults.removeObject(forKey: key) }
        if let data = defaults.data(forKey: key), let decoded = try? JSONDecoder().decode(DemoState.self, from: data) {
            state = decoded
        } else { state = DemoState() }
    }
    var city: String { state.city ?? "Richardson" }
    var events: [CommunityEvent] { CommunityEvent.all + (state.customEvents ?? []) }
    var cityEvents: [CommunityEvent] { events.filter { $0.city.localizedCaseInsensitiveCompare(city) == .orderedSame } }
    func setCity(_ city: String) {
        state.city = city.trimmingCharacters(in: .whitespacesAndNewlines)
        persist()
    }
    func setProfile(name: String, bio: String) { state.displayName = name; state.bio = bio; persist() }
    func addEvent(_ event: CommunityEvent) { state.customEvents = (state.customEvents ?? []) + [event]; persist() }
    func markShared(_ id: UUID) {
        guard let index = state.outings.firstIndex(where: { $0.id == id }) else { return }
        state.outings[index].sharedAt = Date()
        persist()
    }
    var invitations: [PlanInvitation] { state.invitations ?? [] }
    var notificationCount: Int {
        unreadNotificationCount(incoming: true) + unreadNotificationCount(incoming: false)
    }
    func unreadNotificationCount(incoming: Bool) -> Int {
        invitations.filter { $0.incoming == incoming && !$0.read && $0.response != .cancelled && $0.outing.event.endDate > now() }.count
    }
    func markNotificationsRead(incoming: Bool? = nil) {
        state.invitations = invitations.map { invitation in
            var updated = invitation
            if incoming == nil || updated.incoming == incoming { updated.read = true }
            return updated
        }
        persist()
    }
    func invitationSummary(for outing: Outing) -> String {
        if let received = invitations.first(where: { $0.incoming && $0.outing.id == outing.id }) {
            return "\(received.response.rawValue) invitation from \(received.person)"
        }
        let requests = invitations.filter { !$0.incoming && $0.outing.id == outing.id }
        guard !requests.isEmpty else { return outing.status }
        if requests.allSatisfy({ $0.response == .cancelled }) { return "Requests cancelled" }
        let accepted = requests.filter { $0.response == .accepted }.count
        let declined = requests.filter { $0.response == .declined }.count
        let pending = requests.filter { $0.response == .pending }.count
        return "\(accepted) accepted · \(declined) declined · \(pending) awaiting reply"
    }
    @discardableResult func respondToInvitation(_ id: UUID, response: InvitationResponse) -> Bool {
        guard response == .accepted || response == .declined,
              let index = invitations.firstIndex(where: { $0.id == id }),
              invitations[index].response == .pending, invitations[index].outing.event.endDate > now() else { return false }
        var updated = invitations
        updated[index].response = response
        updated[index].read = updated[index].incoming
        let invitation = updated[index]
        if invitation.incoming && response == .accepted && !state.outings.contains(where: { $0.id == invitation.outing.id }) {
            state.outings.append(invitation.outing)
        }
        state.invitations = updated
        persist()
        return true
    }
    func loadSampleRequests() {
        guard !invitations.contains(where: { $0.incoming }) else { return }
        guard let event = cityEvents.filter({ $0.startDate > now().addingTimeInterval(3600) })
            .sorted(by: { $0.startDate < $1.startDate }).first else { return }
        var outing = Outing(eventID: event.id, name: "Meet for " + event.title, people: ["Maya R."],
            meetingPoint: "At the venue entrance", meetingTime: event.meetingTime,
            transport: "Decide later", eventSnapshot: event,
            meetingDate: event.startDate.addingTimeInterval(-900))
        let maya = PlanInvitation(outing: outing, person: "Maya R.", incoming: true)
        outing.id = UUID()
        outing.name = "A new neighborhood outing"
        outing.people = ["Emre K."]
        let emre = PlanInvitation(outing: outing, person: "Emre K.", incoming: true)
        state.invitations = invitations + [maya, emre]
        persist()
    }
    func duplicateName(_ name: String, excluding id: UUID) -> Bool {
        state.outings.contains { $0.id != id && $0.name.localizedCaseInsensitiveCompare(name.trimmingCharacters(in: .whitespacesAndNewlines)) == .orderedSame }
    }
    private func persist() {
        if let data = try? JSONEncoder().encode(state) { defaults.set(data, forKey: key) }
    }
    func toggleSaved(_ id: String) {
        if state.saved.contains(id) { state.saved.remove(id) } else { state.saved.insert(id) }
        persist()
    }
    func toggleJoined(_ id: String) {
        guard state.joined.contains(id) || events.contains(where: { $0.id == id && $0.endDate > now() }) else { return }
        if state.joined.contains(id) { state.joined.remove(id) } else { state.joined.insert(id) }
        persist()
    }
    func setReminder(_ value: String, for id: String) { state.reminders[id] = value; persist() }
    func setPreferences(_ value: Preferences) { state.preferences = value; persist() }
    @discardableResult func saveOuting(_ outing: Outing, allowDuplicateName: Bool = false) -> Bool {
        guard outing.isComplete, outing.event.endDate > now(),
              allowDuplicateName || !duplicateName(outing.name, excluding: outing.id) else { return false }
        if let meeting = outing.meetingDate, meeting <= now() || meeting >= outing.event.endDate { return false }
        let previous = state.outings.first { $0.id == outing.id }
        if let index = state.outings.firstIndex(where: { $0.id == outing.id }) {
            state.outings[index] = outing
        } else { state.outings.append(outing) }
        syncSentInvitations(for: outing, previous: previous)
        persist()
        return true
    }
    private func syncSentInvitations(for outing: Outing, previous: Outing?) {
        // Sharing or changing the guest list alone must not erase existing replies.
        var previousDetails = previous
        previousDetails?.people = outing.people
        previousDetails?.sharedAt = outing.sharedAt
        let detailsChanged = previousDetails != outing
        var requests = invitations
        for index in requests.indices where !requests[index].incoming && requests[index].outing.id == outing.id {
            requests[index].outing = outing
            if !outing.people.contains(requests[index].person) {
                requests[index].response = .cancelled
                requests[index].read = true
            } else if detailsChanged || requests[index].response == .cancelled {
                requests[index].response = .pending
                requests[index].read = false
            }
        }
        for person in outing.people.sorted() where !requests.contains(where: { !$0.incoming && $0.outing.id == outing.id && $0.person == person }) {
            requests.append(PlanInvitation(outing: outing, person: person, incoming: false))
        }
        state.invitations = requests
    }
    private func cancelInvitations(for id: UUID) {
        state.invitations = invitations.map { invitation in
            var updated = invitation
            if updated.outing.id == id { updated.response = .cancelled }
            return updated
        }
    }
    func cancelOuting(_ id: UUID) {
        cancelInvitations(for: id)
        state.outings.removeAll { $0.id == id }
        persist()
    }
    func reset() { state = DemoState(); persist() }
}

enum AppTab: String, CaseIterable { case discover = "Discover", saved = "Saved", plans = "Plans", profile = "Profile"
    var glyph: String { switch self { case .discover: "magnifyingglass"; case .saved: "heart"; case .plans: "calendar"; case .profile: "person.crop.circle" } }
}
enum EventFilter: String, CaseIterable, Identifiable {
    case all = "All nearby events", free = "Free & indoors this weekend", food = "Food & culture"
    var id: Self { self }
    var subtitle: String { switch self { case .all: "Clear the filters"; case .free: "Two welcoming events near Richardson"; case .food: "Discover a shared table" } }
    var events: [CommunityEvent] {
        switch self {
        case .all: CommunityEvent.all
        case .free: CommunityEvent.all.filter { (20261024...20261025).contains($0.day) && $0.price == 0 && $0.tags.contains("Indoors") }
        case .food: CommunityEvent.all.filter { $0.category == "Food & culture" }
        }
    }
}

struct DiscoveryFilters: Equatable {
    enum Sort: String, CaseIterable {
        case soonest = "Soonest first", distance = "Nearest first", price = "Lowest price first"
    }
    enum TimeRule: String, CaseIterable {
        case at = "At", before = "Before", after = "After"
    }

    var language = ""
    var interests: Set<String> = []
    var includePast = false
    var search = ""
    var size: EventSize?
    var ageGroup = ""
    var category = ""
    var tag = ""
    var maximumDistance: Int?
    var maximumPrice: Int?
    var date: Date?
    var time: Date?
    var timeRule = TimeRule.after
    var sort = Sort.soonest

    func results(in events: [CommunityEvent], now: Date = Date()) -> [CommunityEvent] {
        let calendar = CommunityEvent.calendar
        let query = search.trimmingCharacters(in: .whitespacesAndNewlines)
        let minute = time.map { calendar.component(.hour, from: $0) * 60 + calendar.component(.minute, from: $0) }
        return events.filter { event in
            let searchable = [event.title, event.venue, event.category] + event.tags
            return (includePast || event.endDate > now)
                && (language.isEmpty || event.languages.localizedStandardContains(language))
                && (interests.isEmpty || !event.interests.isDisjoint(with: interests))
                && (query.isEmpty || searchable.contains { $0.localizedStandardContains(query) })
                && (size == nil || event.size == size)
                && (ageGroup.isEmpty || event.ageGroup == ageGroup)
                && (category.isEmpty || event.category == category)
                && (tag.isEmpty || event.tags.contains(tag))
                && (maximumDistance.map { (event.isUserCreated ? false : event.distance <= Double($0)) } ?? true)
                && (maximumPrice.map { event.price <= $0 } ?? true)
                && (date.map { calendar.isDate($0, inSameDayAs: event.eventDate) } ?? true)
                && (minute.map { matchesTime(event.startMinute, $0) } ?? true)
        }.sorted { first, second in
            let firstDistance = first.isUserCreated ? Double.infinity : first.distance
            let secondDistance = second.isUserCreated ? Double.infinity : second.distance
            if sort == .distance && firstDistance != secondDistance { return firstDistance < secondDistance }
            if sort == .price && first.price != second.price { return first.price < second.price }
            return (first.day, first.startMinute) < (second.day, second.startMinute)
        }
    }

    private func matchesTime(_ start: Int, _ minute: Int) -> Bool {
        switch timeRule {
        case .at: start == minute
        case .before: start < minute
        case .after: start > minute
        }
    }
}

enum PreferenceField: String, Identifiable {
    case culture, language, interest, distance, budget
    var id: Self { self }
    var value: WritableKeyPath<Preferences, String> {
        switch self {
        case .culture: \.culture
        case .language: \.language
        case .interest: \.interest
        case .distance: \.distance
        case .budget: \.budget
        }
    }
    var title: String { switch self { case .culture: "A connection to culture."; case .language: "A language you enjoy."; case .interest: "What brings you joy?"; case .distance: "Your kind of nearby."; case .budget: "What’s your budget?" } }
    var eyebrow: String { switch self { case .culture: "FEEL A LITTLE AT HOME"; case .language: "YOUR COMFORT"; case .interest: "FIND COMMON GROUND"; case .distance, .budget: "MAKE IT MANAGEABLE" } }
    var subtitle: String { switch self { case .culture: "Choose a culture you’d enjoy exploring. This is always optional."; case .language: "Language helps you know what to expect before you arrive."; case .interest: "Choose a starting point for your recommendations."; case .distance: "Choose a travel range that works for you."; case .budget: "Choose a budget that works for you." } }
    var choices: [String] {
        switch self {
        case .culture: ["Turkish", "No preference"]
        case .language: ["Turkish", "English", "Any language"]
        case .interest: ["Food", "Coffee", "Games", "Outdoors", "Family", "Music", "Art"]
        case .distance: ["Any distance", "10 miles", "15 miles", "20 miles"]
        case .budget: ["Free only", "Up to $10", "Up to $20", "Up to $50", "Any price"]
        }
    }
}
