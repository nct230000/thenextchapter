# The Next Chapter

The Next Chapter is an iPhone prototype that helps people settle into new cities and meet others through local events. It helps newcomers attend events by curating a list of events based on their preferences. Once they find an event they like, they can put together an outing with a meeting spot and travel plans.

## Examples

| Discover | Saved | Plans | Profile |
| --- | --- | --- | --- |
| <img src="examples/Discover.png" alt="Discover tab with search, quick filters, and event cards" width="190"> | <img src="examples/Saved.png" alt="Saved tab with attending events, compact favorites, and a past-items filter" width="190"> | <img src="examples/Plans.png" alt="Plans tab with Upcoming and Past tabs, meeting details, and a Plan an outing button" width="190"> | <img src="examples/Profile.png" alt="Profile tab with optional personal details and automatically saved event preferences" width="190"> |

## Requirements

- **Simulator:** A Mac with full Xcode and an installed iOS Simulator runtime.
- **Physical device:** An iPhone running **iOS 17 or later** and an Apple development signing team configured in Xcode.
- **Credentials and settings:** No test username or password, browser, location permission, or special device settings are required. The repository includes the sample data, fonts, artwork, and app icon. There are no third-party packages or backend services to install. 

## Run the app

1. Download the repository as a ZIP from GitHub and extract it, or clone the repository if you already use Git.
2. Open `NextChapter.xcodeproj` in Xcode.
3. Select the **NextChapter** scheme and an iPhone simulator in the Xcode toolbar. Use **iPhone 17** if it is available. Press **⌘R** to build and launch the app.

## Use the app

| Screen | Operating instructions |
| --- | --- |
| **Discover** | Choose one of 10 Dallas-area cities using the centered location menu in the top bar. Dallas and Richardson have sample listings. Other cities show events created locally. Search events, use quick filters, or open **Filters & sort**. Each quick-filter button displays its current selection with a checkmark and outline. Interests supports multiple selections and matches events with any selected interest. Active filter chips can be removed individually. Upcoming events appear by default. Enable **Include past events** to browse the archive. |
| **Event details** | Open an event card for its date, venue, price, arrival details and sample travel estimate. Use the heart to save it. **Mark as attending** records your intent locally. **Leave event** requires confirmation. Contact the venue for admission or reservations. |
| **Saved** | Upcoming attending events appear first, followed by compact favorite cards showing the title, date/time and venue. Tap a favorite for full details, or use **Show past items** to include ended events in both sections. Tap the heart to remove a favorite. |
| **Profile** | Preferences and optional display name/bio save automatically. Tap an editable row and choose **Done** to return. Interests support multiple selections. **See events for you** applies the selected preferences and explains why each result matches. |
| **Plans** | Switch between Upcoming and Past plans, with counts on each tab. Cards show the event, date, meeting time, meeting place and selected guest count. Open a card to edit, cancel, share invitations or add the event to your calendar. |
| **Create an event** | From Discover, enter a title, venue, city, future date/time, description, language and price. Arrival details are optional. The listing is stored on this device. |
| **Notifications** | Saving an outing adds a local **Sent** request for each selected guest, initially **Awaiting reply**. A red badge on the bell counts new requests and replies; red badges on Received and Sent identify which tab has unread items. Viewing a tab clears only that tab’s badge. Tap **Sent** to view outgoing requests. Saving again avoids duplicates; removing a guest cancels their request, and changing meeting details resets replies. Share an outing using **Share invitations** for external delivery through your messaging app. |
| **Help & settings** | Open from Profile for in-app instructions and a confirmed **Clear local app data** action. |

### Plan an outing

1. Choose an upcoming event. Starting from an event detail page preselects it and opens arrangements directly.
2. Check the prefilled outing name, meeting place and date/time in **The essentials**. The default is the venue entrance, 15 minutes before the event. Names must be 3–80 characters. Expand **A few extras** to add optional sample companions, transport or a message.
3. Tap **Review outing**, check the summary, then tap **Create outing** (or **Save changes** when editing). Duplicate names produce a warning with an explicit option to keep the name.

The progress bar shows the current step and its title. Back preserves your answers. The next action stays at the bottom of the screen, with **Change event** beneath it after event selection. Changing to another event asks for confirmation before resetting the meeting time and retains other answers. Cancel asks before discarding unsaved changes.

Open a confirmed plan and tap **Share invitations** to choose actual recipients in the system sharing sheet. The app records a successful share, while delivery and replies happen in the chosen messaging app. Sample profiles are examples and are not contacted automatically.

For calendar saving, open a plan → **Add to calendar** → **Add to calendar**, then tap **Add** in Apple's editor. Cancel exits without saving. A successful save displays confirmation in the app. A configured writable calendar may be required on the device or simulator.

## Implementation limits

- The original October–November 2026 listings are archived. Additional December 5–11, 2026 sample listings demonstrate upcoming discovery. Listings become past automatically when their end time passes.
- Sample listings, attendees, prices, distances and driving estimates are fixed examples for Dallas and Richardson. The city menu is centered in the top bar with a pin and chevron. Choose Dallas, Richardson, Plano, Garland, Irving, Frisco, Allen, McKinney, Carrollton or Addison to filter the local catalog. There is no live location lookup, route calculation or external event feed. Locally created events have no travel estimate and are excluded by a distance filter.
- Custom events are local listings with a 90-minute duration. Public publishing, online sign-up, live attendance and automatic invitations to other app users require a backend and are unavailable in this prototype.
- Attendance records your intent locally and does not reserve admission or process payment. Shared invitations use the device's sharing apps. External message delivery and replies remain outside the app. The notification inbox retains locally stored requests; it does not receive requests from other devices.
- Calendar saving uses Apple's event editor. App notification reminders are labelled coming soon and send no notifications. Existing stored reminder preferences do not schedule alerts.
- Profile details, preferences, saved events, attendance, local events and confirmed outings persist on the current device. There is no online account, password, logout or cross-device sync. Use **Profile → Help & settings → Clear local app data** to remove local data. Unsaved planner drafts last until you confirm or discard them.
- Event and meeting times use the device's current time zone. Set your device to the event's local time zone when testing the sample listings.

[Figma design](https://www.figma.com/design/xV7mUK7j6mZ8BOcHfFqvgR/Untitled?node-id=1-285)

[Video Walkthrough](https://youtube.com/shorts/Xk4lbFmzKUQ?is=V6mkmFmUjmCZD_yk)
