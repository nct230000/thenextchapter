import SwiftUI
import EventKit
import EventKitUI

struct PlansView: View {
    @Environment(AppStore.self) private var store
    @State private var draft: Outing?
    var body: some View {
        ChapterPage {
            PageHeading(title: "Your plans", subtitle: "Meeting arrangements for events you want to attend together.")
            if store.state.outings.isEmpty { InfoCard(title: "No outings yet", detail: "Choose an event and organize a meeting place. You can plan on your own or share with others.") }
            ForEach(store.state.outings.sorted { $0.event.startDate < $1.event.startDate }) { outing in
                NavigationLink { OutingDetailView(id: outing.id) } label: {
                    VStack(alignment: .leading, spacing: 8) {
                        Text(store.invitationSummary(for: outing)).font(ChapterTheme.small)
                        HStack {
                            Text(outing.name).font(ChapterTheme.heading)
                            Spacer()
                            Image(systemName: "chevron.right")
                        }
                        Text(outing.event.title)
                        Text("\(outing.event.date) · \(outing.event.startTime)")
                        Text("Meet \(outing.meetingTime) · \(outing.meetingPoint)")
                        if outing.event.isPast { Text("Past event").font(ChapterTheme.label) }
                    }.padding(18).frame(maxWidth: .infinity, alignment: .leading)
                        .background(ChapterTheme.soft, in: RoundedRectangle(cornerRadius: 12))
                }.buttonStyle(.plain)
            }
            Button("Plan an outing", systemImage: "plus") { draft = Outing() }.buttonStyle(ChapterButtonStyle(primary: true))
        }.sheet(item: $draft) { OutingPlanner(initial: $0) }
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
                    HStack {
                        ForEach(0..<3) { index in
                            Button(["Event", "Arrangements", "Review"][index]) {
                                if index < step { step = index; error = "" }
                            }.disabled(index >= step).buttonStyle(.bordered)
                        }
                    }
                    ProgressView(value: Double(step + 1), total: 3).tint(ChapterTheme.green)
                    if step == 0 { eventSelection }
                    if step == 1 { arrangements }
                    if step == 2 {
                        PageHeading(title: "Review your outing")
                        OutingSummary(outing: draft)
                        Button("Edit arrangements") { step = 1 }.buttonStyle(ChapterButtonStyle())
                    }
                    if !error.isEmpty { Text(error).foregroundStyle(.red).accessibilityIdentifier("planner-error") }
                    Button(step == 2 ? (editing ? "Save changes" : "Confirm outing") : "Continue") { continuePlanning() }
                        .buttonStyle(ChapterButtonStyle(primary: true)).accessibilityIdentifier("planner-continue")
                    if step > 0 {
                        Button("Change event") { changeEvent = true }.buttonStyle(ChapterButtonStyle())
                    }
                }.onChange(of: step) { _, _ in proxy.scrollTo("top", anchor: .top) }
            }.navigationTitle(editing ? "Edit outing" : "Plan an outing").navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .topBarLeading) {
                        Button("Back", systemImage: "chevron.backward") {
                            if step == 0 { confirmDiscard = true } else { step -= 1; error = "" }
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
                .confirmationDialog("Discard unsaved changes?", isPresented: $confirmDiscard, titleVisibility: .visible) {
                    Button("Discard changes", role: .destructive) { dismiss() }
                    Button("Keep planning", role: .cancel) { }
                }
                .alert("An outing already uses this name", isPresented: $duplicateWarning) {
                    Button("Edit name", role: .cancel) { step = 1 }
                    Button("Save anyway") { save(allowDuplicateName: true) }
                } message: { Text("Use a distinct name to make your plans easier to recognize.") }
        }.tint(ChapterTheme.green).interactiveDismissDisabled()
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
        VStack(alignment: .leading, spacing: 14) {
            PageHeading(title: "Meeting arrangements", subtitle: "Meeting place and time are required. Company, transport and message are optional.")
            InfoCard(title: draft.event.title, detail: "\(draft.event.date) · \(draft.event.time)\n\(draft.event.venue)")
            Text("Meet-up location (required)").font(ChapterTheme.label)
            TextField("Venue entrance or a custom meeting point", text: $draft.meetingPoint, axis: .vertical).textFieldStyle(.roundedBorder)
            DatePicker("Meet-up date and time", selection: meetingDate)
            Text("Times use your device’s time zone (\(TimeZone.current.abbreviation() ?? "local")). Meet before the event ends.").font(ChapterTheme.small)
            Picker("Transport (optional)", selection: $draft.transport) {
                ForEach(["Decide later", "Walk", "Public transit", "Car", "Carpool", "Rideshare", "Other"], id: \.self) { Text($0).tag($0) }
            }.pickerStyle(.menu)
            Text("Choose people to invite (optional)").font(ChapterTheme.heading)
            Text("Sample profiles only. You choose actual recipients in the sharing sheet after saving.").font(ChapterTheme.small)
            ForEach(["Maya R.", "Emre K.", "Priya S."], id: \.self) { name in
                Button {
                    if draft.people.contains(name) { draft.people.remove(name) } else { draft.people.insert(name) }
                } label: { ChoiceCard(title: name, selected: draft.people.contains(name)) }.buttonStyle(.plain)
            }
            Text("\(draft.people.count) selected · Tap again to deselect").font(ChapterTheme.small)
            Text("Message to your group (optional)").font(ChapterTheme.label)
            TextField("Looking forward to meeting everyone!", text: $draft.note, axis: .vertical).textFieldStyle(.roundedBorder)
            Text("Outing name (3–80 characters)").font(ChapterTheme.label)
            TextField("Outing name", text: $draft.name).textFieldStyle(.roundedBorder).accessibilityIdentifier("outing-name")
            Button("Use event title") { draft.name = draft.event.title }
            InfoCard(title: "Sharing and privacy", detail: "Your plan stays on this device until you share it. Only recipients you choose receive the shared message. Event admission must be arranged with the venue.")
            Text("Reminders · Coming soon. No notifications will be sent.").font(ChapterTheme.small)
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
        DetailRow(label: "Outing name", value: outing.name)
        DetailRow(label: "Meeting place", value: outing.meetingPoint)
        DetailRow(label: "Meeting time", value: outing.meetingDate?.formatted(date: .abbreviated, time: .shortened) ?? outing.meetingTime)
        DetailRow(label: "Transport", value: outing.transport.isEmpty ? "Decide later" : outing.transport)
        if !outing.note.isEmpty { DetailRow(label: "Message", value: outing.note) }
        DetailRow(label: "Invitation status", value: store.invitationSummary(for: outing))
        DetailRow(label: "Selected sample invitees", value: outing.people.isEmpty ? "Just you" : outing.people.sorted().joined(separator: ", "))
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
                LocalInvitationControls(outing: outing)
                if let sharedAt = outing.sharedAt { Text("Last shared \(sharedAt.formatted()). Delivery and replies are handled in the app you chose.").font(ChapterTheme.small) }
                Button("Share invitations", systemImage: "square.and.arrow.up") { sharing = true }
                    .buttonStyle(ChapterButtonStyle(primary: true)).disabled(outing.event.isPast)
                Text("Choose actual recipients in Messages, Mail or another app. Sample invitees are not contacted automatically.").font(ChapterTheme.small)
                NavigationLink { CalendarPreview(outing: outing) } label: { Text("Add to calendar") }.buttonStyle(ChapterButtonStyle())
                Button("Edit arrangements") { draft = outing }.buttonStyle(ChapterButtonStyle()).disabled(outing.event.isPast)
                Button("Cancel outing", role: .destructive) { cancel = true }.buttonStyle(ChapterButtonStyle(quiet: true))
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
            Button(added ? "Added to calendar" : "Add to calendar") { editing = true }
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
            InfoCard(title: "Local invitation demo", detail: "Requests and replies are saved on this device. Use sample requests or simulate a reply to test the flow.")
            Picker("Requests", selection: $incoming) {
                Text("Received").tag(true)
                Text("Sent").tag(false)
            }.pickerStyle(.segmented)
            let requests = store.invitations.filter { $0.incoming == incoming }
            if requests.isEmpty {
                Text(incoming ? "No received requests." : "No sent requests. Open a plan to send demo requests to selected sample guests.")
            }
            ForEach(requests) { invitation in
                VStack(alignment: .leading, spacing: 10) {
                    Text((incoming ? "From " : "To ") + invitation.person).font(ChapterTheme.label)
                    Text(invitation.outing.name).font(ChapterTheme.heading)
                    Text(invitation.outing.event.title)
                    Text("\(invitation.outing.event.date) · \(invitation.outing.event.startTime)")
                    Text("Meet \(invitation.outing.meetingTime) · \(invitation.outing.meetingPoint)")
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
                        } else {
                            Menu("Simulate reply") {
                                Button("Accept · demo") { respond(invitation.id, .accepted) }
                                Button("Decline · demo") { respond(invitation.id, .declined) }
                            }
                        }
                    }
                }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
                    .background(ChapterTheme.card, in: RoundedRectangle(cornerRadius: 12))
            }
            if incoming && !store.invitations.contains(where: { $0.incoming }) {
                Button("Load sample requests") { store.loadSampleRequests() }
                    .buttonStyle(ChapterButtonStyle())
                    .disabled(!store.cityEvents.contains { $0.startDate > Date().addingTimeInterval(3600) })
            }
        }.navigationTitle("Notifications").onAppear { store.markInvitationRepliesRead() }
            .alert("Request unavailable", isPresented: $error) { Button("OK", role: .cancel) {} }
                message: { Text("This request has changed or its event has ended.") }
    }
    private func respond(_ id: UUID, _ response: InvitationResponse) {
        error = !store.respondToInvitation(id, response: response)
    }
}

private struct LocalInvitationControls: View {
    @Environment(AppStore.self) private var store
    let outing: Outing

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Local invitation demo").font(ChapterTheme.heading)
            Text("Test requests to selected sample guests here; external sharing below uses your chosen messaging app.")
                .font(ChapterTheme.small)
            let requests = store.invitations.filter { !$0.incoming && $0.outing.id == outing.id }
            ForEach(requests) { invitation in
                HStack {
                    Text(invitation.person)
                    Spacer()
                    Text(invitation.response.rawValue).font(ChapterTheme.label)
                }
            }
            Button(requests.isEmpty ? "Send demo requests" : "Resend demo requests") {
                store.sendDemoInvitations(for: outing)
            }.buttonStyle(ChapterButtonStyle()).disabled(outing.people.isEmpty || outing.event.isPast)
            if outing.people.isEmpty { Text("Select sample guests in Edit arrangements first.").font(ChapterTheme.small) }
            NavigationLink("View received requests and replies") { PlanRequestsView() }
        }
    }
}
