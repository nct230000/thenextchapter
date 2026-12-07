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

struct ChapterButtonStyle: ButtonStyle {
    var primary = false
    var quiet = false
    @Environment(\.isEnabled) private var enabled
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.font(ChapterTheme.label)
            .frame(maxWidth: .infinity, minHeight: 48)
            .foregroundStyle(primary ? ChapterTheme.card : ChapterTheme.ink)
            .background(primary ? ChapterTheme.green : (quiet ? ChapterTheme.cream : ChapterTheme.card), in: RoundedRectangle(cornerRadius: 12))
            .opacity(enabled ? (configuration.isPressed ? 0.72 : 1) : 0.4)
    }
}

struct ChapterPage<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) { content }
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
        if let eyebrow { Text(eyebrow).font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted) }
        Text(title).font(ChapterTheme.title).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
        if let subtitle { Text(subtitle).foregroundStyle(ChapterTheme.muted).fixedSize(horizontal: false, vertical: true) }
    }
}

struct InfoCard: View {
    let title: String
    let detail: String
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(ChapterTheme.label)
            Text(detail).font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted).lineSpacing(3)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(16)
            .background(ChapterTheme.soft, in: RoundedRectangle(cornerRadius: 12))
    }
}

struct FieldCard: View {
    let label: String
    let value: String
    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label).font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
            Text(value).font(ChapterTheme.label)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(14)
            .background(ChapterTheme.card, in: RoundedRectangle(cornerRadius: 12))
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
            if selected { Text("✓").accessibilityHidden(true) }
        }.padding(14).frame(maxWidth: .infinity, minHeight: 64, alignment: .leading)
            .background(selected ? ChapterTheme.soft : ChapterTheme.card, in: RoundedRectangle(cornerRadius: 12))
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(selected ? ChapterTheme.green : .clear))
            .contentShape(Rectangle()).accessibilityAddTraits(selected ? .isSelected : [])
    }
}

struct EventCard: View {
    let event: CommunityEvent
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .top) {
                Text("\(event.date) · \(event.startTime)")
                    .font(ChapterTheme.small).foregroundStyle(ChapterTheme.ink)
                Spacer(minLength: 8)
                EventStatusBadge(isPast: event.isPast)
            }
            Text(event.title).font(ChapterTheme.heading).fixedSize(horizontal: false, vertical: true)
            Text(event.venue + " · " + event.city).font(ChapterTheme.body)
            Text(event.priceLabel).font(ChapterTheme.label)
            PreferenceBadges(values: [event.languages] + event.tags)
            Text(event.isUserCreated ? "Locally created event" : "\(event.newcomers) sample newcomer attendees")
                .font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
            Label("View details", systemImage: "chevron.right").font(ChapterTheme.small)
        }.frame(maxWidth: .infinity, alignment: .leading).padding(16)
            .background(ChapterTheme.card, in: RoundedRectangle(cornerRadius: 12))
            .contentShape(Rectangle())
    }
}

struct DetailRow: View {
    let label: String
    let value: String
    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label).font(ChapterTheme.small).foregroundStyle(ChapterTheme.muted)
            Text(value).font(ChapterTheme.label)
        }
    }
}

struct EventListing: View {
    @Environment(AppStore.self) private var store
    let event: CommunityEvent
    @State private var removed = false
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            NavigationLink { EventDetailView(event: event) } label: { EventCard(event: event) }
                .buttonStyle(.plain)
            HStack {
                if removed {
                    Button("Undo removal") { store.toggleSaved(event.id); removed = false }
                        .frame(minHeight: 44)
                }
                Spacer(minLength: 8)
                Button {
                    removed = store.state.saved.contains(event.id)
                    store.toggleSaved(event.id)
                } label: {
                    Label(store.state.saved.contains(event.id) ? "Saved" : "Save for later",
                          systemImage: store.state.saved.contains(event.id) ? "heart.fill" : "heart")
                        .frame(minHeight: 44)
                }.accessibilityLabel((store.state.saved.contains(event.id) ? "Remove saved event: " : "Save for later: ") + event.title)
            }.font(ChapterTheme.label).padding(.horizontal, 16).padding(.bottom, 12)
        }.background(ChapterTheme.card, in: RoundedRectangle(cornerRadius: 12))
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
