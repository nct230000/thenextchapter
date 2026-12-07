# The Next Chapter

The Next Chapter is an iPhone prototype that helps people settle into new cities and meet others through local events. It helps newcomers decide whether an event feels right for them by showing which languages people speak, who else is new, and what to expect when they arrive. Once they find an event they like, they can put together an outing with a meeting spot, travel plans, and a welcome note.

## Examples

These screenshots show the earlier prototype. The current controls and planner follow the operating instructions below.

| Discover | Saved | Plans | Profile |
| --- | --- | --- | --- |
| <img src="examples/Discover.png" alt="Discover tab showing event search, filters, and event listings" width="190"> | <img src="examples/Saved.png" alt="Saved tab showing bookmarked events and reminders" width="190"> | <img src="examples/Plans.png" alt="Plans tab showing confirmed outings and the option to plan a new outing" width="190"> | <img src="examples/Profile.png" alt="Profile tab showing event preferences and the Save Profile button" width="190"> |

## Requirements

- **Simulator:** A Mac with full Xcode and an installed iOS Simulator runtime. The latest verified setup was **Xcode 27.2** with an **iPhone 17 simulator running iOS 27.2**.
- **Physical device:** An iPhone running **iOS 17 or later** and an Apple development signing team configured in Xcode. The simulator is the quickest setup and requires no signing account.
- **Credentials and settings:** No test username or password, browser, location permission, or special device settings are required. The repository includes the sample data, fonts, artwork, and app icon. There are no third-party packages or backend services to install. Once Xcode and the simulator runtime are installed, the demo runs offline.

## Run the app

1. Download the repository as a ZIP from GitHub and extract it, or clone the repository if you already use Git.
2. Open `NextChapter.xcodeproj` in Xcode. If this is your first time opening Xcode, complete its setup prompts. If no iPhone simulator is available, install an iOS runtime in **Xcode → Settings → Components**.
3. Select the **NextChapter** scheme and an iPhone simulator in the Xcode toolbar. Use **iPhone 17** if it is available. Press **⌘R** to build and launch the app.

## Use the app

| Screen | Operating instructions |
| --- | --- |
| **Discover** | Choose one of 10 Dallas-area cities using the centered location menu in the top bar. Richardson has sample listings. Other cities show events created locally. Search events, use quick filters, or open **Filters & sort**. Each quick-filter button displays its current selection with a checkmark and outline. Interests supports multiple selections and matches events with any selected interest. Active filter chips can be removed individually. Upcoming events appear by default. Enable **Include past events** to browse the archive. |
| **Event details** | Open an event card for its date, venue, price, arrival details and sample travel estimate. Use the heart to save it. **Mark as attending** records your intent locally. **Leave event** requires confirmation. Contact the venue for admission or reservations. |
| **Saved** | Find separate sections for attending and saved events, including older listings. Removing a saved event offers Undo. Reminder controls are labelled **Coming soon** and send no notifications. |
| **Profile** | Preferences and optional display name/bio save automatically. Tap an editable row and choose **Done** to return. Interests support multiple selections. **See events for you** applies the selected preferences and explains why each result matches. |
| **Plans** | Review outings sorted by event date, with meeting details and accurate sharing status. Open a card to edit, cancel, share invitations or add the event to your calendar. |
| **Create an event** | From Discover, enter a title, venue, city, future date/time, description, language and price. Arrival details are optional. The listing is stored on this device. |
| **Notifications** | Tap the bell in the top-right corner for **Received** and **Sent** plan requests. **Load sample requests** creates local demo invitations. Accept adds the outing to Plans, and Decline records the response. Open an outing to send or resend demo requests to selected sample guests, then use **Simulate reply** under Sent to test acceptance and decline. Replies persist locally. |
| **Help & settings** | Open from Profile for in-app instructions and a confirmed **Clear local app data** action. |

### Plan an outing

1. Choose an upcoming event. Starting from an event detail page preselects it and opens arrangements directly.
2. Enter a meeting place and date/time. The default is the venue entrance, 15 minutes before the event. Transport, sample companions and your message are optional. Choose a name of 3–80 characters, or use the event title.
3. Continue to review, edit any details as needed, and tap **Confirm outing**. Duplicate names produce a warning with an explicit option to keep the name.

Back and the earlier-step buttons preserve your answers. **Change event** appears below Continue. Changing to another event asks for confirmation before resetting the meeting time and retains other answers. Cancel asks before discarding unsaved changes.

Open a confirmed plan and tap **Share invitations** to choose actual recipients in the system sharing sheet. The app records a successful share, while delivery and replies happen in the chosen messaging app. Sample profiles are examples and are not contacted automatically.

For calendar saving, open a plan → **Add to calendar** → **Add to calendar**, then tap **Add** in Apple's editor. Cancel exits without saving. A successful save displays confirmation in the app. A configured writable calendar may be required on the device or simulator.

## Implementation limits

- The original October–November 2026 listings are archived. Additional December 5–11, 2026 sample listings demonstrate upcoming discovery. Listings become past automatically when their end time passes.
- Sample listings, attendees, prices, distances and driving estimates are fixed examples for Richardson. The city menu is centered in the top bar with a pin and chevron. Choose Dallas, Richardson, Plano, Garland, Irving, Frisco, Allen, McKinney, Carrollton or Addison to filter the local catalog. There is no live location lookup, route calculation or external event feed. Locally created events have no travel estimate and are excluded by a distance filter.
- Custom events are local listings with a 90-minute duration. Public publishing, online sign-up, live attendance and automatic invitations to other app users require a backend and are unavailable in this prototype.
- Attendance records your intent locally and does not reserve admission or process payment. Shared invitations use the device's sharing apps. External message delivery and replies remain outside the app. The separate notification inbox demonstrates local requests and responses using sample profiles and simulated replies.
- Calendar saving uses Apple's event editor. App notification reminders are labelled coming soon and send no notifications. Existing stored reminder preferences do not schedule alerts.
- Profile details, preferences, saved events, attendance, local events and confirmed outings persist on the current device. There is no online account, password, logout or cross-device sync. Use **Profile → Help & settings → Clear local app data** to remove local data. Unsaved planner drafts last until you confirm or discard them.
- Event and meeting times use the device's current time zone. Set your device to the event's local time zone when testing the sample listings.

[Figma design](https://www.figma.com/design/xV7mUK7j6mZ8BOcHfFqvgR/Untitled?node-id=1-285)

[Video Walkthrough](https://youtube.com/shorts/Xk4lbFmzKUQ?is=V6mkmFmUjmCZD_yk)
