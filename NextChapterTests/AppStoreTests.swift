import XCTest
@testable import NextChapter

final class AppStoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private var suite: String!
    override func setUp() {
        suite = "NextChapterTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)!
    }
    override func tearDown() { defaults.removePersistentDomain(forName: suite) }

    func testSavedJoinedAndPreferencesSurviveRelaunch() {
        let store = AppStore(defaults: defaults)
        store.toggleSaved("potluck")
        store.toggleJoined("coffee-dec2026")
        store.setReminder("2 hours before", for: "potluck")
        var preferences = Preferences()
        preferences.culture = "Turkish"
        store.setPreferences(preferences)
        let relaunched = AppStore(defaults: defaults)
        XCTAssertEqual(relaunched.state.saved, ["potluck"])
        XCTAssertEqual(relaunched.state.joined, ["coffee-dec2026"])
        XCTAssertEqual(relaunched.state.reminders["potluck"], "2 hours before")
        XCTAssertEqual(relaunched.state.preferences.culture, "Turkish")
        relaunched.toggleSaved("potluck")
        XCTAssertTrue(AppStore(defaults: defaults).state.saved.isEmpty)
    }

    func testInvalidOutingCannotBeSaved() {
        let store = AppStore(defaults: defaults)
        XCTAssertFalse(store.saveOuting(Outing()))
        var outing = validOuting()
        outing.name = "  \n "
        XCTAssertFalse(store.saveOuting(outing))
        XCTAssertTrue(store.state.outings.isEmpty)
    }

    func testLegacyPreferencesPreserveSavedEventsAndMigrateDistanceAndBudget() {
        let legacyState = """
        {
          "saved": ["coffee"],
          "joined": [],
          "reminders": {},
          "preferences": {
            "culture": "Turkish", "language": "Any language",
            "interest": "Choose interests", "nearby": "5 miles · Free only"
          },
          "outings": []
        }
        """
        defaults.set(Data(legacyState.utf8), forKey: "NextChapter.demo.v1")

        let store = AppStore(defaults: defaults)
        XCTAssertEqual(store.state.saved, ["coffee"])
        XCTAssertEqual(store.state.preferences.culture, "Turkish")
        XCTAssertEqual(store.state.preferences.distance, "5 miles")
        XCTAssertEqual(store.state.preferences.budget, "Free only")

        var preferences = store.state.preferences
        preferences.distance = "15 miles"
        store.setPreferences(preferences)
        XCTAssertEqual(AppStore(defaults: defaults).state.preferences, preferences)
    }

    func testDiscoveryFiltersCombineAndKeepSampleWeekendSeparate() {
        var filters = DiscoveryFilters()
        XCTAssertEqual(filters.results(in: CommunityEvent.all).map(\.id), CommunityEvent.upcomingSamples.map(\.id))
        filters.size = .small
        filters.maximumPrice = 0
        XCTAssertEqual(Set(filters.results(in: CommunityEvent.all).map(\.id)), ["coffee-dec2026", "puzzles-dec2026", "storytime-dec2026"])
        filters.maximumPrice = nil
        filters.date = CommunityEvent.upcomingSamples[2].eventDate
        filters.search = "diner"
        XCTAssertEqual(filters.results(in: CommunityEvent.all).map(\.id), ["bingo-dec2026"])
        XCTAssertEqual(EventFilter.free.events.map(\.id), ["potluck", "coffee"])
    }

    func testBingoOutingRetainsItsEventAfterRelaunch() {
        let store = AppStore(defaults: defaults)
        var outing = validOuting()
        outing.eventID = "bingo-dec2026"
        outing.meetingTime = CommunityEvent.bingo.meetingTime
        XCTAssertTrue(store.saveOuting(outing))

        let saved = AppStore(defaults: defaults).state.outings.first
        XCTAssertEqual(saved?.event.id, "bingo-dec2026")
        XCTAssertEqual(saved?.meetingTime, CommunityEvent.bingo.meetingTime)
        XCTAssertNotEqual(saved?.meetingTime, CommunityEvent.coffee.meetingTime)
    }

    func testCreateEditCancelOutingAndPersistence() {
        let store = AppStore(defaults: defaults)
        var outing = validOuting()
        XCTAssertTrue(store.saveOuting(outing))
        outing.transport = "Car"
        XCTAssertTrue(store.saveOuting(outing))
        let relaunched = AppStore(defaults: defaults)
        XCTAssertEqual(relaunched.state.outings.count, 1)
        XCTAssertEqual(relaunched.state.outings.first?.transport, "Car")
        XCTAssertEqual(relaunched.state.outings.first?.people, ["Maya R."])
        relaunched.cancelOuting(outing.id)
        XCTAssertTrue(AppStore(defaults: defaults).state.outings.isEmpty)
    }

    func testResetClearsOnlyDemoState() {
        defaults.set("keep", forKey: "unrelated")
        let store = AppStore(defaults: defaults)
        store.toggleSaved("potluck")
        store.toggleJoined("potluck")
        store.saveOuting(validOuting())
        store.reset()
        let relaunched = AppStore(defaults: defaults)
        XCTAssertTrue(relaunched.state.saved.isEmpty)
        XCTAssertTrue(relaunched.state.joined.isEmpty)
        XCTAssertTrue(relaunched.state.outings.isEmpty)
        XCTAssertEqual(defaults.string(forKey: "unrelated"), "keep")
    }
    func testPastEventsCannotBeJoinedOrUsedForNewOutings() {
        let store = AppStore(defaults: defaults)
        store.toggleJoined("potluck")
        XCTAssertTrue(store.state.joined.isEmpty)
        var outing = validOuting()
        outing.eventID = "potluck"
        XCTAssertFalse(store.saveOuting(outing))
        var filters = DiscoveryFilters()
        XCTAssertFalse(filters.results(in: CommunityEvent.all).contains { $0.isPast })
        filters.includePast = true
        XCTAssertTrue(filters.results(in: CommunityEvent.all).contains { $0.id == "potluck" })
    }

    func testMultipleInterestsAndLanguageFiltering() {
        var preferences = Preferences()
        preferences.selectedInterests = ["Coffee", "Games"]
        let ids = Set(preferences.matches.map(\.id))
        XCTAssertTrue(ids.contains("coffee-dec2026"))
        XCTAssertTrue(ids.contains("bingo-dec2026"))
        XCTAssertFalse(ids.contains("walk-dec2026"))
        let store = AppStore(defaults: defaults)
        store.setPreferences(preferences)
        XCTAssertEqual(AppStore(defaults: defaults).state.preferences.selectedInterests, ["Coffee", "Games"])
        var filters = DiscoveryFilters()
        filters.language = "Turkish"
        XCTAssertEqual(filters.results(in: CommunityEvent.all).map(\.id), ["potluck-dec2026"])
    }

    func testDuplicateNamesAndMeetingValidation() {
        let store = AppStore(defaults: defaults)
        let original = validOuting()
        XCTAssertTrue(store.saveOuting(original))
        var duplicate = validOuting()
        duplicate.name = original.name.uppercased()
        XCTAssertFalse(store.saveOuting(duplicate))
        XCTAssertTrue(store.saveOuting(duplicate, allowDuplicateName: true))
        var invalid = original
        invalid.meetingDate = original.event.endDate.addingTimeInterval(60)
        XCTAssertFalse(store.saveOuting(invalid))
    }

    func testLocalEventProfileAndShareStateSurviveRelaunch() {
        let store = AppStore(defaults: defaults)
        var event = CommunityEvent.upcomingSamples[0]
        event.city = "Plano"
        event.isUserCreated = true
        store.addEvent(event)
        store.setCity("Plano")
        store.setProfile(name: "Sam", bio: "New in town")
        var outing = validOuting()
        outing.eventSnapshot = event
        outing.people = []
        XCTAssertTrue(store.saveOuting(outing))
        XCTAssertEqual(outing.status, "Just you")
        store.markShared(outing.id)
        let relaunched = AppStore(defaults: defaults)
        XCTAssertEqual(relaunched.cityEvents.count, 1)
        XCTAssertEqual(relaunched.state.displayName, "Sam")
        XCTAssertEqual(relaunched.state.bio, "New in town")
        XCTAssertEqual(relaunched.state.outings.first?.event.city, "Plano")
        XCTAssertEqual(relaunched.state.outings.first?.status, "Plan shared · replies not tracked")
    }

    private func validOuting() -> Outing {
        Outing(name: "Our first Dallas potluck", people: ["Maya R."], meetingPoint: "At the venue entrance", meetingTime: "4:45 PM", transport: "Public transit", note: "Looking forward to meeting everyone!")
    }
}
