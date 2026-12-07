import XCTest
@testable import NextChapter

final class AppStoreTests: XCTestCase {
    private static let referenceDate = CommunityEvent.calendar.date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 12))!
    private var defaults: UserDefaults!
    private var suite: String!
    override func setUp() {
        suite = "NextChapterTests.\(UUID().uuidString)"
        defaults = UserDefaults(suiteName: suite)!
    }
    override func tearDown() { defaults.removePersistentDomain(forName: suite) }

    func testSavedJoinedAndPreferencesSurviveRelaunch() {
        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
        store.toggleSaved("potluck")
        store.toggleJoined("coffee-dec2026")
        store.setReminder("2 hours before", for: "potluck")
        var preferences = Preferences()
        preferences.culture = "Turkish"
        store.setPreferences(preferences)
        let relaunched = AppStore(defaults: defaults, now: { Self.referenceDate })
        XCTAssertEqual(relaunched.state.saved, ["potluck"])
        XCTAssertEqual(relaunched.state.joined, ["coffee-dec2026"])
        XCTAssertEqual(relaunched.state.reminders["potluck"], "2 hours before")
        XCTAssertEqual(relaunched.state.preferences.culture, "Turkish")
        relaunched.toggleSaved("potluck")
        XCTAssertTrue(AppStore(defaults: defaults, now: { Self.referenceDate }).state.saved.isEmpty)
    }

    func testInvalidOutingCannotBeSaved() {
        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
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

        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
        XCTAssertEqual(store.state.saved, ["coffee"])
        XCTAssertEqual(store.state.preferences.culture, "Turkish")
        XCTAssertEqual(store.state.preferences.distance, "5 miles")
        XCTAssertEqual(store.state.preferences.budget, "Free only")

        var preferences = store.state.preferences
        preferences.distance = "15 miles"
        store.setPreferences(preferences)
        XCTAssertEqual(AppStore(defaults: defaults, now: { Self.referenceDate }).state.preferences, preferences)
    }

    func testDiscoveryFiltersCombineAndKeepSampleWeekendSeparate() {
        var filters = DiscoveryFilters()
        XCTAssertEqual(filters.results(in: CommunityEvent.all, now: Self.referenceDate).map(\.id), (CommunityEvent.upcomingSamples + CommunityEvent.dallasEvents).map(\.id))
        filters.size = .small
        filters.maximumPrice = 0
        XCTAssertEqual(Set(filters.results(in: CommunityEvent.all, now: Self.referenceDate).map(\.id)), ["coffee-dec2026", "puzzles-dec2026", "storytime-dec2026"])
        filters.maximumPrice = nil
        filters.date = CommunityEvent.upcomingSamples[2].eventDate
        filters.search = "diner"
        XCTAssertEqual(filters.results(in: CommunityEvent.all, now: Self.referenceDate).map(\.id), ["bingo-dec2026"])
        XCTAssertEqual(EventFilter.free.events.map(\.id), ["potluck", "coffee"])
    }

    func testBingoOutingRetainsItsEventAfterRelaunch() {
        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
        var outing = validOuting()
        outing.eventID = "bingo-dec2026"
        outing.meetingTime = CommunityEvent.bingo.meetingTime
        XCTAssertTrue(store.saveOuting(outing))

        let saved = AppStore(defaults: defaults, now: { Self.referenceDate }).state.outings.first
        XCTAssertEqual(saved?.event.id, "bingo-dec2026")
        XCTAssertEqual(saved?.meetingTime, CommunityEvent.bingo.meetingTime)
        XCTAssertNotEqual(saved?.meetingTime, CommunityEvent.coffee.meetingTime)
    }

    func testCreateEditCancelOutingAndPersistence() {
        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
        var outing = validOuting()
        XCTAssertTrue(store.saveOuting(outing))
        outing.transport = "Car"
        XCTAssertTrue(store.saveOuting(outing))
        let relaunched = AppStore(defaults: defaults, now: { Self.referenceDate })
        XCTAssertEqual(relaunched.state.outings.count, 1)
        XCTAssertEqual(relaunched.state.outings.first?.transport, "Car")
        XCTAssertEqual(relaunched.state.outings.first?.people, ["Maya R."])
        relaunched.cancelOuting(outing.id)
        XCTAssertTrue(AppStore(defaults: defaults, now: { Self.referenceDate }).state.outings.isEmpty)
    }

    func testResetClearsOnlyDemoState() {
        defaults.set("keep", forKey: "unrelated")
        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
        store.toggleSaved("potluck")
        store.toggleJoined("potluck")
        store.saveOuting(validOuting())
        store.reset()
        let relaunched = AppStore(defaults: defaults, now: { Self.referenceDate })
        XCTAssertTrue(relaunched.state.saved.isEmpty)
        XCTAssertTrue(relaunched.state.joined.isEmpty)
        XCTAssertTrue(relaunched.state.outings.isEmpty)
        XCTAssertEqual(defaults.string(forKey: "unrelated"), "keep")
    }
    func testPastEventsCannotBeJoinedOrUsedForNewOutings() {
        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
        store.toggleJoined("potluck")
        XCTAssertTrue(store.state.joined.isEmpty)
        var outing = validOuting()
        outing.eventID = "potluck"
        XCTAssertFalse(store.saveOuting(outing))
        var filters = DiscoveryFilters()
        XCTAssertFalse(filters.results(in: CommunityEvent.all, now: Self.referenceDate).contains { $0.endDate <= Self.referenceDate })
        filters.includePast = true
        XCTAssertTrue(filters.results(in: CommunityEvent.all, now: Self.referenceDate).contains { $0.id == "potluck" })
    }

    func testMultipleInterestsAndLanguageFiltering() {
        var preferences = Preferences()
        preferences.selectedInterests = ["Coffee", "Games"]
        let ids = Set(preferences.matches(in: CommunityEvent.all, now: Self.referenceDate).map(\.id))
        XCTAssertTrue(ids.contains("coffee-dec2026"))
        XCTAssertTrue(ids.contains("bingo-dec2026"))
        XCTAssertFalse(ids.contains("walk-dec2026"))
        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
        store.setPreferences(preferences)
        XCTAssertEqual(AppStore(defaults: defaults, now: { Self.referenceDate }).state.preferences.selectedInterests, ["Coffee", "Games"])
        var filters = DiscoveryFilters()
        filters.language = "Turkish"
        XCTAssertEqual(filters.results(in: CommunityEvent.all, now: Self.referenceDate).map(\.id), ["potluck-dec2026"])
    }

    func testDuplicateNamesAndMeetingValidation() {
        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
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
        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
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
        let relaunched = AppStore(defaults: defaults, now: { Self.referenceDate })
        XCTAssertEqual(relaunched.cityEvents.count, 1)
        XCTAssertEqual(relaunched.state.displayName, "Sam")
        XCTAssertEqual(relaunched.state.bio, "New in town")
        XCTAssertEqual(relaunched.state.outings.first?.event.city, "Plano")
        XCTAssertEqual(relaunched.state.outings.first?.status, "Plan shared · replies not tracked")
    }

    func testDiscoveryMatchesAnySelectedInterestAlongsideOtherFilters() {
        var filters = DiscoveryFilters()
        filters.interests = ["Coffee", "Games"]
        let ids = Set(filters.results(in: CommunityEvent.all, now: Self.referenceDate).map(\.id))
        XCTAssertEqual(ids, ["coffee-dec2026", "bingo-dec2026", "puzzles-dec2026"])
        filters.maximumPrice = 0
        XCTAssertEqual(Set(filters.results(in: CommunityEvent.all, now: Self.referenceDate).map(\.id)),
                       ["coffee-dec2026", "puzzles-dec2026"])
        filters.interests.remove("Coffee")
        XCTAssertEqual(filters.results(in: CommunityEvent.all, now: Self.referenceDate).map(\.id), ["puzzles-dec2026"])
    }

    func testIncomingDemoRequestAcceptanceAndDeclinePersist() {
        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
        store.loadSampleRequests()
        XCTAssertEqual(store.invitations.count, 2)
        XCTAssertEqual(store.notificationCount, 2)
        let accepted = store.invitations[0]
        XCTAssertTrue(store.respondToInvitation(accepted.id, response: .accepted))
        XCTAssertEqual(store.state.outings.first?.id, accepted.outing.id)
        XCTAssertFalse(store.respondToInvitation(accepted.id, response: .declined))
        let declined = store.invitations[1]
        XCTAssertTrue(store.respondToInvitation(declined.id, response: .declined))
        let relaunched = AppStore(defaults: defaults, now: { Self.referenceDate })
        XCTAssertEqual(relaunched.invitations.map(\.response), [.accepted, .declined])
        XCTAssertEqual(relaunched.notificationCount, 0)
        relaunched.loadSampleRequests()
        XCTAssertEqual(relaunched.invitations.count, 2)
    }

    func testOutgoingDemoRepliesAndCancellation() {
        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
        let outing = validOuting()
        XCTAssertTrue(store.saveOuting(outing))
        let invitation = store.invitations[0]
        XCTAssertTrue(store.respondToInvitation(invitation.id, response: .accepted))
        XCTAssertEqual(store.notificationCount, 1)
        XCTAssertTrue(store.invitationSummary(for: outing).contains("1 accepted"))
        store.markNotificationsRead()
        XCTAssertEqual(store.notificationCount, 0)
        store.cancelOuting(outing.id)
        XCTAssertEqual(store.invitations[0].response, .cancelled)
        XCTAssertFalse(store.respondToInvitation(invitation.id, response: .declined))
    }

    func testSavingOutingCreatesSentRequestsForSelectedGuests() {
        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
        var outing = validOuting()
        outing.people = ["Maya R.", "Emre K.", "Priya S."]
        XCTAssertTrue(store.saveOuting(outing))
        let requests = store.invitations.filter { !$0.incoming && $0.outing.id == outing.id }
        XCTAssertEqual(Set(requests.map(\.person)), outing.people)
        XCTAssertTrue(requests.allSatisfy { $0.response == .pending })
        XCTAssertEqual(AppStore(defaults: defaults, now: { Self.referenceDate }).invitations, requests)
        XCTAssertTrue(store.saveOuting(outing))
        XCTAssertEqual(store.invitations, requests)

        let maya = requests.first { $0.person == "Maya R." }!
        XCTAssertTrue(store.respondToInvitation(maya.id, response: .accepted))
        outing.people.remove("Priya S.")
        XCTAssertTrue(store.saveOuting(outing))
        XCTAssertEqual(store.invitations.first { $0.id == maya.id }?.response, .accepted)
        XCTAssertEqual(store.invitations.first { $0.person == "Priya S." }?.response, .cancelled)
        outing.meetingPoint = "Beside the front desk"
        XCTAssertTrue(store.saveOuting(outing))
        XCTAssertEqual(store.invitations.first { $0.id == maya.id }?.response, .pending)
        XCTAssertEqual(store.invitations.first { $0.id == maya.id }?.outing.meetingPoint, outing.meetingPoint)
        XCTAssertEqual(store.invitations.count, 3)
    }

    func testInvalidOrSoloOutingDoesNotCreateSentRequests() {
        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
        var outing = validOuting()
        outing.name = ""
        XCTAssertFalse(store.saveOuting(outing))
        XCTAssertTrue(store.invitations.isEmpty)
        outing = validOuting()
        outing.people = []
        XCTAssertTrue(store.saveOuting(outing))
        XCTAssertTrue(store.invitations.isEmpty)
    }

    func testNotificationBadgeTracksNewItemsAndPersistsReadState() {
        let store = AppStore(defaults: defaults, now: { Self.referenceDate })
        var outing = validOuting()
        outing.people = ["Maya R.", "Emre K.", "Priya S."]
        XCTAssertTrue(store.saveOuting(outing))
        XCTAssertEqual(store.notificationCount, 3)
        XCTAssertEqual(AppStore(defaults: defaults, now: { Self.referenceDate }).notificationCount, 3)
        store.loadSampleRequests()
        XCTAssertEqual(store.notificationCount, 5)
        XCTAssertEqual(store.unreadNotificationCount(incoming: true), 2)
        XCTAssertEqual(store.unreadNotificationCount(incoming: false), 3)
        store.markNotificationsRead(incoming: true)
        XCTAssertEqual(store.unreadNotificationCount(incoming: true), 0)
        XCTAssertEqual(store.notificationCount, 3)
        XCTAssertEqual(AppStore(defaults: defaults, now: { Self.referenceDate }).unreadNotificationCount(incoming: false), 3)
        store.markNotificationsRead(incoming: false)
        XCTAssertEqual(store.notificationCount, 0)
        XCTAssertEqual(AppStore(defaults: defaults, now: { Self.referenceDate }).notificationCount, 0)
        XCTAssertTrue(store.saveOuting(outing))
        XCTAssertEqual(store.notificationCount, 0)
        let sent = store.invitations.first { !$0.incoming }!
        XCTAssertTrue(store.respondToInvitation(sent.id, response: .accepted))
        XCTAssertEqual(store.notificationCount, 1)
        store.markNotificationsRead()
        outing.meetingPoint = "Inside the entrance"
        XCTAssertTrue(store.saveOuting(outing))
        XCTAssertEqual(store.notificationCount, 3)
        store.cancelOuting(outing.id)
        XCTAssertEqual(store.notificationCount, 0)
    }

    private func validOuting() -> Outing {
        Outing(name: "Our first Dallas potluck", people: ["Maya R."], meetingPoint: "At the venue entrance", meetingTime: "4:45 PM", transport: "Public transit", note: "Looking forward to meeting everyone!")
    }
}
