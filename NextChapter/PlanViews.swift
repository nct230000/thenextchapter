import SwiftUI
import EventKit
import EventKitUI

struct PlansView: View {
    @Environment(AppStore.self) private var store
    @State private var draft: Outing?
    @State private var showPast = false
    var body: some View {
        let upcoming = store.state.outings.filter { !$0.event.isPast }.sorted { $0.event.startDate < $1.event.startDate }
        let past = store.state.outings.filter { $0.event.isPast }.sorted { $0.event.startDate > $1.event.startDate }
        let visible = showPast ? past : upcoming
        ChapterPage {
            PageHeading(title: "Your plans")
            Button("Plan an outing", systemImage: "calendar") { draft = Outing() }.buttonStyle(ChapterButtonStyle(primary: true))
            Picker("Plans", selection: $showPast) {
                Text("Upcoming (\(upcoming.count))").tag(false)
                Text("Past (\(past.count))").tag(true)
            }.pickerStyle(.segmented)
            if visible.isEmpty {
                InfoCard(title: showPast ? "No past plans" : "No upcoming plans",
                         detail: showPast ? "Your completed outings will appear here." : "Tap Plan an outing to choose an event and arrange where to meet.")
            }
            ForEach(visible) { outing in
                NavigationLink { OutingDetailView(id: outing.id) } label: {
                    PlanCard(outing: outing)
                }.buttonStyle(.plain).accessibilityHint("View plan details and sharing options")
            }
        }.sheet(item: $draft) { OutingPlanner(initial: $0) }
    }
}

private struct PlanCard: View {
    let outing: Outing

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                Text(outing.name).font(ChapterTheme.heading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
                Image(systemName: "chevron.right").font(.caption.weight(.semibold))
                    .foregroundStyle(ChapterTheme.muted).padding(.top, 4)
                    .accessibilityHidden(true)
            }
            VStack(alignment: .leading, spacing: 5) {
                Text(outing.event.title).font(ChapterTheme.label)
                Label("\(outing.event.eventDate.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())) · \(outing.event.startTime)", systemImage: "calendar")
                    .font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
            }
            Divider()
            VStack(alignment: .leading, spacing: 7) {
                Label("Meet at \(outing.meetingDate?.formatted(date: .omitted, time: .shortened) ?? outing.meetingTime)", systemImage: "clock")
                Label(outing.meetingPoint, systemImage: "mappin.and.ellipse")
            }.font(ChapterTheme.small)
            HStack {
                Label(outing.people.isEmpty ? "Solo plan" : "\(outing.people.count) selected \(outing.people.count == 1 ? "guest" : "guests")", systemImage: outing.people.isEmpty ? "person" : "person.2")
                    .font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
                Spacer(minLength: 8)
                if outing.event.isPast { EventStatusBadge(isPast: true) }
            }
        }
        .chapterCard()
        .contentShape(RoundedRectangle(cornerRadius: 16))
    }
}

struct OutingPlanner: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var draft: Outing
    @State private var step = 0
    @State private var changeEvent = false
    @State private var pendingEvent: CommunityEvent?
    @State private var confirmChange = false
    @State private var confirmDiscard = false
    @State private var duplicateWarning = false
    @State private var error = ""
    @State private var showExtras = false
    let editing: Bool
    init(initial: Outing, editing: Bool = false) {
        var draft = initial
        if initial.eventSnapshot != nil || editing {
            if draft.name.isEmpty { draft.name = draft.event.title }
            if draft.meetingPoint.isEmpty { draft.meetingPoint = "At the venue entrance" }
            if draft.meetingTime.isEmpty { draft.meetingTime = draft.event.meetingTime }
            if draft.meetingDate == nil { draft.meetingDate = draft.event.startDate.addingTimeInterval(-900) }
            if draft.transport.isEmpty { draft.transport = "Decide later" }
        }
        _draft = State(initialValue: draft)
        _step = State(initialValue: initial.eventSnapshot != nil || editing ? 1 : 0)
        self.editing = editing
    }
    private var meetingDate: Binding<Date> {
        Binding(get: { draft.meetingDate ?? draft.event.startDate.addingTimeInterval(-900) }, set: {
            draft.meetingDate = $0
            draft.meetingTime = $0.formatted(date: .omitted, time: .shortened)
        })
    }
    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ChapterPage {
                    Color.clear.frame(height: 0).id("top")
                    stepIndicator
                    if step == 0 { eventSelection }
                    if step == 1 { arrangements }
                    if step == 2 {
                        review
                    }
                }
                .scrollDismissesKeyboard(.interactively)
                .onChange(of: step) { _, _ in proxy.scrollTo("top", anchor: .top) }
                .safeAreaInset(edge: .bottom, spacing: 0) { plannerActions }
            }.navigationTitle(editing ? "Edit outing" : "Plan an outing").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        if step > 0 {
                            Button("Back", systemImage: "chevron.backward") {
                                step -= 1; error = ""
                            }
                        }
                    }
                    ToolbarItem(placement: .topBarTrailing) { Button("Cancel") { confirmDiscard = true } }
                }
                .sheet(isPresented: $changeEvent) {
                    NavigationStack {
                        ChapterPage { eventSelection }
                            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { changeEvent = false } } }
                    }
                }
                .alert("Discard unsaved changes?", isPresented: $confirmDiscard) {
                    Button("Discard changes", role: .destructive) { dismiss() }
                    Button("Keep planning", role: .cancel) { }
                }
                .alert("An outing already uses this name", isPresented: $duplicateWarning) {
                    Button("Edit name", role: .cancel) { step = 1 }
                    Button("Save anyway") { save(allowDuplicateName: true) }
                } message: { Text("Use a distinct name to make your plans easier to recognize.") }
        }.tint(ChapterTheme.green).interactiveDismissDisabled()
    }
    private var stepIndicator: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(["Choose an event", "Meeting details", "Review your outing"][step])
                    .font(ChapterTheme.label)
                Spacer(minLength: 8)
                Text("Step \(step + 1) of 3")
                    .font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
            }
            ProgressView(value: Double(step + 1), total: 3)
                .tint(ChapterTheme.green)
                .animation(.easeInOut(duration: 0.25), value: step)
                .accessibilityLabel(["Choose an event", "Meeting details", "Review your outing"][step])
                .accessibilityValue("Step \(step + 1) of 3")
        }
    }

    private var plannerActions: some View {
        VStack(spacing: 10) {
            if !error.isEmpty {
                Label(error, systemImage: "exclamationmark.circle")
                    .font(ChapterTheme.small).foregroundStyle(.red)
                    .accessibilityIdentifier("planner-error")
            }
            Button(step == 2 ? (editing ? "Save changes" : "Create outing") : (step == 1 ? "Review outing" : "Continue")) { continuePlanning() }
                .buttonStyle(ChapterButtonStyle(primary: true)).accessibilityIdentifier("planner-continue")
            if step > 0 {
                Button("Change event") { changeEvent = true }
                    .font(ChapterTheme.label).frame(minHeight: 36)
            }
        }
        .frame(maxWidth: 560).padding(.horizontal, 24).padding(.vertical, 12)
        .frame(maxWidth: .infinity).background(ChapterTheme.cream)
        .overlay(alignment: .top) { Divider().overlay(ChapterTheme.green.opacity(0.08)) }
    }

    private var selectedEvent: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(draft.event.title).font(ChapterTheme.heading)
            Label("\(draft.event.date) · \(draft.event.time)", systemImage: "calendar")
            Label(draft.event.venue, systemImage: "mappin.and.ellipse")
        }.font(ChapterTheme.small).chapterCard()
    }

    private var review: some View {
        VStack(alignment: .leading, spacing: 18) {
            PageHeading(title: "Ready to make a plan?", subtitle: "Check the details. You can share your outing after saving.")
            selectedEvent
            VStack(alignment: .leading, spacing: 14) {
                Text(draft.name).font(ChapterTheme.heading)
                Divider()
                Label(draft.meetingDate?.formatted(date: .abbreviated, time: .shortened) ?? draft.meetingTime, systemImage: "clock")
                Label(draft.meetingPoint, systemImage: "mappin.and.ellipse")
                if !draft.people.isEmpty {
                    Label(draft.people.sorted().joined(separator: ", "), systemImage: "person.2")
                }
                if !draft.transport.isEmpty && draft.transport != "Decide later" {
                    Label(draft.transport, systemImage: "figure.walk")
                }
                if !draft.note.isEmpty { Divider(); Text(draft.note).foregroundStyle(ChapterTheme.muted) }
                Button("Edit details", systemImage: "pencil") { step = 1 }
                    .font(ChapterTheme.label).frame(minHeight: 44)
            }.font(ChapterTheme.small).chapterCard()
        }
    }

    private var eventSelection: some View {
        VStack(alignment: .leading, spacing: 12) {
            PageHeading(title: "Choose an event", subtitle: "Only upcoming events in \(store.city) are available.")
            let events = store.cityEvents.filter { !$0.isPast }
            if events.isEmpty { Text("No upcoming events. Create a listing in Discover or change your city.") }
            ForEach(events) { event in
                Button {
                    if draft.eventID != event.id && !draft.meetingTime.isEmpty {
                        pendingEvent = event
                        confirmChange = true
                    }
                    else { select(event); changeEvent = false }
                } label: {
                    ChoiceCard(title: event.title, detail: "\(event.date) · \(event.startTime)", selected: draft.eventID == event.id)
                }.buttonStyle(.plain)
            }
        }
        .alert("Change event?", isPresented: $confirmChange, presenting: pendingEvent) { event in
            Button("Change event") {
                select(event)
                pendingEvent = nil
                changeEvent = false
            }
            Button("Keep current event", role: .cancel) { pendingEvent = nil }
        } message: { _ in
            Text("Your name, guests, meeting place, transport and message will be kept. The meeting time will reset to 15 minutes before the new event. Any previously shared plan will need to be shared again.")
        }
    }
    private var arrangements: some View {
        VStack(alignment: .leading, spacing: 18) {
            PageHeading(title: "Make it your outing", subtitle: "Choose where and when to meet.")
            selectedEvent
            VStack(alignment: .leading, spacing: 14) {
                Label("The essentials", systemImage: "pencil.line").font(ChapterTheme.heading)
                Text("Outing name").font(ChapterTheme.label)
                TextField("Give your plan a name", text: $draft.name).chapterInput()
                    .accessibilityIdentifier("outing-name")
                Text("Meeting place").font(ChapterTheme.label)
                TextField("e.g. At the venue entrance", text: $draft.meetingPoint, axis: .vertical).chapterInput()
                Divider()
                Label("Meeting time", systemImage: "clock").font(ChapterTheme.label)
                DatePicker("Date", selection: meetingDate, displayedComponents: .date)
                DatePicker("Time", selection: meetingDate, displayedComponents: .hourAndMinute)
                Text("Local time · \(TimeZone.current.abbreviation() ?? "local")")
                    .font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
            }.chapterCard()
            DisclosureGroup(isExpanded: $showExtras) {
                VStack(alignment: .leading, spacing: 14) {
                    Divider().padding(.top, 8)
                    Text("Selected guests").font(ChapterTheme.label)
                    Text("Selected guests appear in Sent requests when you save.")
                        .font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
                    ForEach(["Maya R.", "Emre K.", "Priya S."], id: \.self) { name in
                        Button {
                            if draft.people.contains(name) { draft.people.remove(name) } else { draft.people.insert(name) }
                        } label: {
                            HStack {
                                Text(name)
                                Spacer()
                                Image(systemName: draft.people.contains(name) ? "checkmark.circle.fill" : "circle")
                            }.font(ChapterTheme.label).frame(minHeight: 44).contentShape(Rectangle())
                        }.buttonStyle(.plain)
                        .accessibilityAddTraits(draft.people.contains(name) ? .isSelected : [])
                    }
                    Divider()
                    Text("Transportation").font(ChapterTheme.label)
                    Picker("Transportation", selection: $draft.transport) {
                        ForEach(["Decide later", "Walk", "Public transit", "Car", "Carpool", "Rideshare", "Other"], id: \.self) { Text($0).tag($0) }
                    }.pickerStyle(.menu)
                    Text("Message to your group").font(ChapterTheme.label)
                    TextField("Anything they should know?", text: $draft.note, axis: .vertical).chapterInput()
                }
            } label: {
                VStack(alignment: .leading, spacing: 5) {
                    Label("A few extras", systemImage: "slider.horizontal.3").font(ChapterTheme.heading)
                    Text("Guests, transport & a message · Optional")
                        .font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
                }
            }.chapterCard()
        }
    }
    private func select(_ event: CommunityEvent) {
        let changedEvent = draft.eventID != event.id
        draft.eventID = event.id
        draft.eventSnapshot = event
        if draft.name.isEmpty { draft.name = event.title }
        if draft.meetingPoint.isEmpty { draft.meetingPoint = "At the venue entrance" }
        if changedEvent || draft.meetingDate == nil {
            draft.meetingDate = event.startDate.addingTimeInterval(-900)
            draft.meetingTime = event.meetingTime
        }
        if draft.transport.isEmpty { draft.transport = "Decide later" }
    }
    private func continuePlanning() {
        error = ""
        if draft.event.isPast { error = "Choose an upcoming event. This event has ended."; return }
        if step == 0 {
            guard store.cityEvents.contains(where: { $0.id == draft.eventID && !$0.isPast }) else {
                error = "Choose an upcoming event in your selected city to continue."
                return
            }
            select(draft.event)
            step = 1
            return
        }
        draft.name = draft.name.trimmingCharacters(in: .whitespacesAndNewlines)
        draft.meetingPoint = draft.meetingPoint.trimmingCharacters(in: .whitespacesAndNewlines)
        if !(3...80).contains(draft.name.count) { error = "Enter an outing name of 3–80 characters."; return }
        if draft.meetingPoint.isEmpty { error = "Enter a meeting place to continue."; return }
        guard let time = draft.meetingDate, time > Date(), time < draft.event.endDate else {
            error = "Choose a future meeting time before the event ends."; return
        }
        if step == 1 { step = 2; return }
        if store.duplicateName(draft.name, excluding: draft.id) { duplicateWarning = true } else { save() }
    }
    private func save(allowDuplicateName: Bool = false) {
        draft.sharedAt = nil
        if store.saveOuting(draft, allowDuplicateName: allowDuplicateName) { store.selectedTab = .plans; dismiss() }
        else { error = "Complete the meeting details and choose an upcoming event before saving." }
    }
}

struct OutingSummary: View {
    @Environment(AppStore.self) private var store
    let outing: Outing
    var body: some View {
        InfoCard(title: outing.event.title, detail: "\(outing.event.date) · \(outing.event.time)\n\(outing.event.venue), \(outing.event.city) · \(outing.event.priceLabel)")
        VStack(alignment: .leading, spacing: 14) {
            Label("Meeting arrangements", systemImage: "mappin.and.ellipse").font(ChapterTheme.heading)
            DetailRow(label: "Outing name", value: outing.name)
            Divider()
            DetailRow(label: "Meeting place", value: outing.meetingPoint)
            DetailRow(label: "Meeting time", value: outing.meetingDate?.formatted(date: .abbreviated, time: .shortened) ?? outing.meetingTime)
            DetailRow(label: "Transport", value: outing.transport.isEmpty ? "Decide later" : outing.transport)
        }.chapterCard()
        VStack(alignment: .leading, spacing: 14) {
            Label("Your group", systemImage: "person.2").font(ChapterTheme.heading)
            DetailRow(label: "Selected guests", value: outing.people.isEmpty ? "Just you" : outing.people.sorted().joined(separator: ", "))
            Divider()
            DetailRow(label: "Invitation status", value: store.invitationSummary(for: outing))
            if !outing.note.isEmpty { DetailRow(label: "Message", value: outing.note) }
        }.chapterCard()
    }
}

struct OutingDetailView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let id: UUID
    @State private var draft: Outing?
    @State private var cancel = false
    @State private var sharing = false
    @State private var shareError = false
    var body: some View {
        ChapterPage {
            if let outing = store.state.outings.first(where: { $0.id == id }) {
                PageHeading(title: outing.name)
                OutingSummary(outing: outing)
                if let sharedAt = outing.sharedAt { Text("Last shared \(sharedAt.formatted()). Delivery and replies are handled in the app you chose.").font(ChapterTheme.small) }
                Button("Share invitations", systemImage: "square.and.arrow.up") { sharing = true }
                    .buttonStyle(ChapterButtonStyle(primary: true)).disabled(outing.event.isPast)
                NavigationLink { CalendarPreview(outing: outing) } label: { Label("Add to calendar", systemImage: "calendar.badge.plus") }.buttonStyle(ChapterButtonStyle())
                Button("Edit arrangements", systemImage: "pencil") { draft = outing }.buttonStyle(ChapterButtonStyle()).disabled(outing.event.isPast)
                Button("Cancel outing", systemImage: "xmark.circle", role: .destructive) { cancel = true }.buttonStyle(ChapterButtonStyle(quiet: true))
                if outing.event.isPast { Text("This event has ended.") }
            }
        }.navigationTitle("Outing details")
            .sheet(item: $draft) { OutingPlanner(initial: $0, editing: true) }
            .sheet(isPresented: $sharing) {
                if let outing = store.state.outings.first(where: { $0.id == id }) {
                    InvitationShareSheet(text: outing.invitationText) { completed, failed in
                        if completed { store.markShared(id) }
                        shareError = failed
                        sharing = false
                    }
                }
            }
            .alert("Invitation could not be shared", isPresented: $shareError) { Button("OK", role: .cancel) {} }
                message: { Text("Try another sharing app or check its connection.") }
            .confirmationDialog("Cancel this outing?", isPresented: $cancel, titleVisibility: .visible) {
                Button("Cancel outing", role: .destructive) { store.cancelOuting(id); dismiss() }
            }
    }
}

struct InvitationShareSheet: UIViewControllerRepresentable {
    let text: String
    let completion: (Bool, Bool) -> Void
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: [text], applicationActivities: nil)
        controller.completionWithItemsHandler = { activity, completed, _, error in
            let shared = completed && error == nil && activity != .copyToPasteboard && activity != .saveToCameraRoll
            completion(shared, error != nil)
        }
        return controller
    }
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

struct CalendarPreview: View {
    @Environment(\.dismiss) private var dismiss
    let outing: Outing
    @State private var editing = false
    @State private var added = false
    var body: some View {
        ChapterPage {
            PageHeading(title: "Add to calendar", subtitle: "Review the event in Apple’s calendar editor, then tap Add to save it.")
            InfoCard(title: outing.event.title, detail: "\(outing.event.date) · \(outing.event.time)\n\(outing.event.venue)")
            if added { InfoCard(title: "Added to calendar", detail: "The event was saved using the calendar editor.") }
            Button(added ? "Added to calendar" : "Add to calendar", systemImage: added ? "checkmark.circle" : "calendar.badge.plus") { editing = true }
                .buttonStyle(ChapterButtonStyle(primary: true)).disabled(added || outing.event.isPast)
            Button("Done") { dismiss() }.buttonStyle(ChapterButtonStyle())
        }.navigationTitle("Calendar")
            .sheet(isPresented: $editing) {
                CalendarEventEditor(outing: outing) { saved in added = saved; editing = false }
            }
    }
}

struct CalendarEventEditor: UIViewControllerRepresentable {
    let outing: Outing
    let completion: (Bool) -> Void
    func makeCoordinator() -> Coordinator { Coordinator(completion: completion) }
    func makeUIViewController(context: Context) -> EKEventEditViewController {
        let controller = EKEventEditViewController()
        let eventStore = EKEventStore()
        let event = EKEvent(eventStore: eventStore)
        event.title = outing.event.title
        event.location = outing.event.venue + ", " + outing.event.city
        event.startDate = outing.event.startDate
        event.endDate = outing.event.endDate
        event.notes = outing.invitationText
        controller.eventStore = eventStore
        controller.event = event
        controller.editViewDelegate = context.coordinator
        return controller
    }
    func updateUIViewController(_ uiViewController: EKEventEditViewController, context: Context) {}
    final class Coordinator: NSObject, EKEventEditViewDelegate {
        let completion: (Bool) -> Void
        init(completion: @escaping (Bool) -> Void) { self.completion = completion }
        func eventEditViewController(_ controller: EKEventEditViewController, didCompleteWith action: EKEventEditViewAction) {
            completion(action == .saved)
        }
    }
}

struct PlanRequestsView: View {
    @Environment(AppStore.self) private var store
    @State private var incoming = true
    @State private var error = false

    var body: some View {
        ChapterPage {
            PageHeading(title: "Plan requests")
            HStack(spacing: 4) {
                requestTab("Received", isIncoming: true)
                requestTab("Sent", isIncoming: false)
            }
            .padding(4).background(ChapterTheme.green.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
            let requests = store.invitations.filter { $0.incoming == incoming }
            if requests.isEmpty {
                InfoCard(title: incoming ? "No received requests" : "No sent requests", detail: "Your plan requests will appear here.")
            }
            ForEach(requests) { invitation in
                VStack(alignment: .leading, spacing: 10) {
                    Text((incoming ? "From " : "To ") + invitation.person).font(ChapterTheme.label)
                    Text(invitation.outing.name).font(ChapterTheme.heading)
                    Text(invitation.outing.event.title)
                    Label("\(invitation.outing.event.date) · \(invitation.outing.event.startTime)", systemImage: "calendar")
                        .font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
                    Divider()
                    Label("Meet at \(invitation.outing.meetingTime)", systemImage: "clock").font(ChapterTheme.small)
                    Label(invitation.outing.meetingPoint, systemImage: "mappin.and.ellipse").font(ChapterTheme.small)
                    Text(invitation.outing.event.isPast ? "Event ended" : invitation.response.rawValue)
                        .font(ChapterTheme.label).foregroundStyle(ChapterTheme.green)
                    if incoming && invitation.response == .accepted {
                        NavigationLink("View accepted plan") { OutingDetailView(id: invitation.outing.id) }
                    }
                    if invitation.response == .pending && !invitation.outing.event.isPast {
                        if incoming {
                            HStack {
                                Button("Accept") { respond(invitation.id, .accepted) }.buttonStyle(.borderedProminent)
                                Button("Decline") { respond(invitation.id, .declined) }.buttonStyle(.bordered)
                            }
                        }
                    }
                }.chapterCard()
            }
        }.navigationTitle("Notifications").onAppear { store.markNotificationsRead(incoming: incoming) }
            .onChange(of: incoming) { _, value in store.markNotificationsRead(incoming: value) }
            .alert("Request unavailable", isPresented: $error) { Button("OK", role: .cancel) {} }
                message: { Text("This request has changed or its event has ended.") }
    }
    private func requestTab(_ title: String, isIncoming: Bool) -> some View {
        let count = store.unreadNotificationCount(incoming: isIncoming)
        return Button { incoming = isIncoming } label: {
            HStack(spacing: 8) {
                Text(title).font(ChapterTheme.label)
                if count > 0 {
                    Text(count > 99 ? "99+" : "\(count)")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white).frame(width: 20, height: 20)
                        .background(.red, in: Circle()).accessibilityHidden(true)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(incoming == isIncoming ? ChapterTheme.card : .clear, in: RoundedRectangle(cornerRadius: 12))
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title), \(count) unread items")
        .accessibilityAddTraits(incoming == isIncoming ? .isSelected : [])
    }
    private func respond(_ id: UUID, _ response: InvitationResponse) {
        error = !store.respondToInvitation(id, response: response)
    }
}
