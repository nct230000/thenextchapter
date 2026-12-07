import SwiftUI

enum ChapterTheme {
    static let cream = Color("Cream"), ink = Color("Ink"), green = Color("Green")
    static let muted = Color("Muted"), lime = Color("Lime"), soft = Color("Soft")
    static let orange = Color("Orange"), card = Color("Card")
    static let small = Font.custom("Inter-Regular", size: 14, relativeTo: .subheadline)
    static let body = Font.custom("Inter-Regular", size: 16, relativeTo: .body)
    static let label = Font.custom("Inter-SemiBold", size: 14, relativeTo: .subheadline)
    static let heading = Font.custom("Inter-SemiBold", size: 18, relativeTo: .headline)
    static let title = Font.custom("DMSerifDisplay-Regular", size: 30, relativeTo: .largeTitle)
}

extension View {
    func chapterCard(padding: CGFloat = 18, selected: Bool = false) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(selected ? ChapterTheme.soft : ChapterTheme.card, in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16)
                .stroke(ChapterTheme.green.opacity(selected ? 0.7 : 0.12), lineWidth: 1))
    }

    func chapterInput() -> some View {
        self.textFieldStyle(.plain).padding(14)
            .background(ChapterTheme.card, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(ChapterTheme.green.opacity(0.18), lineWidth: 1))
    }

    func chapterForm() -> some View {
        self.scrollContentBackground(.hidden).background(ChapterTheme.cream)
            .foregroundStyle(ChapterTheme.ink).tint(ChapterTheme.green)
            .font(ChapterTheme.body)
    }
}

struct ChapterButtonStyle: ButtonStyle {
    var primary = false
    var quiet = false
    @Environment(\.isEnabled) private var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(ChapterTheme.label)
            .padding(.horizontal, 16).padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 48)
            .foregroundStyle(primary ? ChapterTheme.card : ChapterTheme.ink)
            .background(primary ? ChapterTheme.green : (quiet ? ChapterTheme.cream : ChapterTheme.card), in: RoundedRectangle(cornerRadius: 16))
            .overlay(RoundedRectangle(cornerRadius: 16).stroke(ChapterTheme.green.opacity(primary || quiet ? 0 : 0.12), lineWidth: 1))
            .opacity(enabled ? (configuration.isPressed ? 0.72 : 1) : 0.4)
    }
}

struct ChapterPage<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) { content }
                .frame(maxWidth: 560, alignment: .leading).padding(24).frame(maxWidth: .infinity)
        }
        .background(ChapterTheme.cream)
        .foregroundStyle(ChapterTheme.ink).font(ChapterTheme.body)
    }
}

struct PageHeading: View {
    var eyebrow: String? = nil
    let title: String
    var subtitle: String? = nil
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let eyebrow { Text(eyebrow).font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted) }
            Text(title).font(ChapterTheme.title).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
                .accessibilityAddTraits(.isHeader)
            if let subtitle { Text(subtitle).font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted).fixedSize(horizontal: false, vertical: true) }
        }
    }
}

struct InfoCard: View {
    let title: String
    let detail: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(ChapterTheme.label)
            Text(detail).font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted).lineSpacing(3)
        }.chapterCard()
    }
}

struct FieldCard: View {
    let label: String
    let value: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
            Text(value).font(ChapterTheme.label)
        }.chapterCard()
            .contentShape(Rectangle())
    }
}

struct ChoiceCard: View {
    let title: String
    var detail = ""
    var selected = false
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(title).font(ChapterTheme.label)
                if !detail.isEmpty { Text(detail).font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted) }
            }
            Spacer(minLength: 8)
            if selected { Image(systemName: "checkmark.circle.fill").foregroundStyle(ChapterTheme.green).accessibilityHidden(true) }
        }.frame(minHeight: 36).chapterCard(selected: selected)
            .contentShape(Rectangle()).accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct EventCard: View {
    let event: CommunityEvent
    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top) {
                Text(event.title).font(ChapterTheme.heading).fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                EventStatusBadge(isPast: event.isPast)
            }
            VStack(alignment: .leading, spacing: 7) {
                Label("\(event.date) · \(event.startTime)", systemImage: "calendar")
                Label(event.venue + " · " + event.city, systemImage: "mappin.and.ellipse")
            }.font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
            Divider()
            Text(event.priceLabel).font(ChapterTheme.label)
            PreferenceBadges(values: [event.languages] + event.tags)
            Label(event.isUserCreated ? "Locally created event" : "\(event.newcomers) newcomer attendees", systemImage: "person.2")
                .font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
            HStack {
                Text("View details")
                Spacer()
                Image(systemName: "chevron.right").accessibilityHidden(true)
            }.font(ChapterTheme.label)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(18)
            .contentShape(Rectangle())
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label).font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
            Text(value).font(ChapterTheme.label)
        }.frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct EventListing: View {
    @Environment(AppStore.self) private var store
    let event: CommunityEvent
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            NavigationLink { EventDetailView(event: event) } label: { EventCard(event: event) }
                .buttonStyle(.plain)
            HStack {
                Spacer(minLength: 8)
                Button {
                    store.toggleSaved(event.id)
                } label: {
                    Label(store.state.saved.contains(event.id) ? "Saved" : "Save for later",
                          systemImage: store.state.saved.contains(event.id) ? "heart.fill" : "heart")
                        .frame(minHeight: 44)
                }.accessibilityLabel((store.state.saved.contains(event.id) ? "Remove saved event: " : "Save for later: ") + event.title)
            }.font(ChapterTheme.label).padding(.horizontal, 16).padding(.bottom, 12)
        }.chapterCard(padding: 0)
    }
}

struct PreferenceBadges: View {
    let values: [String]
    var body: some View {
        BadgeLayout {
            ForEach(Array(values.enumerated()), id: \.offset) { _, value in
                Text(value).font(ChapterTheme.small)
                    .foregroundStyle(ChapterTheme.green)
                    .padding(.horizontal, 10).padding(.vertical, 6)
                    .background(ChapterTheme.soft, in: Capsule())
            }
        }
    }
}

private struct BadgeLayout: Layout {
    private let spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrangement(width: proposal.width, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let layout = arrangement(width: bounds.width, subviews: subviews)
        for (index, frame) in layout.frames.enumerated() {
            subviews[index].place(at: CGPoint(x: bounds.minX + frame.minX, y: bounds.minY + frame.minY),
                                  anchor: .topLeading, proposal: ProposedViewSize(frame.size))
        }
    }

    private func arrangement(width: CGFloat?, subviews: Subviews) -> (size: CGSize, frames: [CGRect]) {
        let limit = max(0, width ?? subviews.reduce(0) { $0 + $1.sizeThatFits(.unspecified).width + spacing })
        var frames: [CGRect] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(ProposedViewSize(width: limit, height: nil))
            if x > 0 && x + size.width > limit {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            frames.append(CGRect(origin: CGPoint(x: x, y: y), size: size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return (CGSize(width: limit, height: y + rowHeight), frames)
    }
}

struct EventStatusBadge: View {
    let isPast: Bool
    private var color: Color { isPast ? Color(red: 0.7, green: 0.12, blue: 0.12) : ChapterTheme.green }

    var body: some View {
        Text(isPast ? "Ended" : "Upcoming")
            .font(ChapterTheme.label)
            .foregroundStyle(color)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(color.opacity(0.1), in: Capsule())
            .fixedSize()
    }
}
