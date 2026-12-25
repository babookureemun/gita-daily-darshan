# Gita Daily Darshan — native iPhone prototype v0.1

Prepared for Baboo Kureemun. This is the first development milestone implementing the V1.1 peer-reviewed specification. No changes to the MacBook, Apple account, paid membership, APIs or hosting are required to receive and review this source.

## What's implemented in source

- SwiftUI iPhone app (Today, Chapters, Wallpaper, Settings), with the 18 chapters and all **701** verse references accessible offline.
- Gregorian civil-day cycle anchored to Jan 1, 1970 in America/Toronto; chapter 13 has 35 verses. The reference never changes for a festival. The actual day rolls over independently of previews.
- A separately reviewed calendar data model with inclusive date windows, a persistent Kartik/Damodar theme and deterministic festival priority. An unapproved or expired calendar does not display invented festivals.
- A **design-only preview** of ordinary days, Kartik and Janmashtami; preview dates are not actual festival dates.
- WidgetKit extension with Home Screen small, medium and large and Lock Screen circular, rectangular and inline families; timeline entries for upcoming local midnights. No refresh button. Native ViewThatFits with overflow paging and per-family/layout state.
- A 1170 × 2532 PNG renderer (iPhone 14) and a Generate Gita Wallpaper App Intent. It returns a PNG to Shortcuts, and refuses to generate when today's text is unavailable or cannot fit legibly. Preview modes cannot be exported as actual wallpaper.
- Portable validation and a native Swift Package XCTest suite.
- An Xcode project included directly; no external project generator dependency, framework, API key or network service. A Python script can regenerate project references if files are added.

## Important status

This is **source code for a prototype**, not a signed or compiled iPhone application. The development environment is Linux with no Xcode or Swift compiler. The Swift syntax and iOS API integration need a real Xcode build, device testing, and any necessary corrections. Do not buy developer membership or upgrade your Mac just to review this ZIP.

Exactly **19 of 701** texts are bundled in v0.1, as **original English explanatory meanings**, explicitly labeled instead of claiming they are Swami Sivananda's or another translator's wording. All 701 references are present; missing texts honestly say pending. No complete translation is included until the edition is verified for rights and numbering. Sanskrit/IAST, French and reviewed devotional text/art are not included in this prototype. No external data snapshot has been imported.

There are **no approved calendar dates yet**. The day-to-day app will not label a real date as Kartik or a festival until authoritative Oakville/Toronto Vaishnava dates have been imported. Preview is isolated and cannot affect widgets or real wallpaper. Theme uses native colors, not a portrait of a deity. No claim of real calendar coverage or clip-free rendering on all phones is made.

The prototype uses a fixed Toronto time zone and local widget state. No App Group entitlement is required for this initial implementation, because the app, wallpaper action and widget each use identical bundled data; paging state is owned by the widget extension. Cross-process shared settings and selectable cities are later work. Widgets of the same family/layout share paging. The prototype includes no precise location permissions.

## Project contents

- `GitaDailyDarshan.xcodeproj`: app and embedded WidgetKit extension, shared scheme.
- `Sources/Core/GitaCore.swift`: portable cycle, data validation and festival engine.
- `Sources/App/GitaApp.swift`: SwiftUI app.
- `Sources/App/Wallpaper.swift`: renderer + App Intent + App Shortcuts provider.
- `Sources/Widget/GitaWidget.swift`: widget families and page interaction.
- `Resources/verses.json`, `Resources/calendar.json`: bundled data.
- `Package.swift`, `Tests/GitaCoreTests`: native core test suite.
- `Tools/validate.py`: portable independent reference and structural checks.
- `Tools/create_project.py`: deterministic Xcode project generator.
- `TEST_RESULTS.txt`: executed portable test results.
- `CONTENT_PLAN.md`: edition, calendar and release gates.

## Safe next steps — no Mac upgrade yet

1. Download and unzip to a normal project folder. Do not run any installer or shell command from an unknown source. All files are local source/resources.
2. When ready, determine which Xcode version can run safely on your existing macOS Sonoma 14.6.1; alternatively use a separate compatible Mac/build environment. A current Xcode build is required for newer-device testing and App Store submission. Do not upgrade the Mac until you are comfortable with the backup and compatibility plan.
3. With compatible Xcode installed, open **GitaDailyDarshan.xcodeproj**, choose the GitaDailyDarshan scheme and an iPhone simulator. Press Run. For simulator tests no Apple signing account should be necessary; on a real device, select your own team in Signing & Capabilities for both app and widget. Bundle identifier is provisional (ca.baboo.GitaDailyDarshan); customize if unavailable.
4. Test the Today screen, chapter browser, missing content behavior, Kartik and Janmashtami design previews. Then add home/lock widgets using the regular iOS widget interface. Check medium and large text overflow and page action. App/extension signing and WidgetKit behavior are not yet validated.
5. On your iPhone 14, after confirming a complete approved edition and content for today's date, test the actual PNG from Wallpaper. Preview positioning for your specific Lock Screen clock, widgets, crop and Home Screen icon layout. In Shortcuts construct a shortcut: Generate Gita Wallpaper → Set Wallpaper Photo (or Set Wallpaper, depending on OS). Select image result as input, choose wallpaper pair/screen, run manually, then create a daily Time of Day automation at 12:05 a.m. local if desired. Enable Run Immediately/locked operation only where the OS offers those options. Test while offline and locked; actual unattended operation is not guaranteed. Do not disable existing wallpaper until manual test succeeds.
6. On a Mac with Swift tools, execute `swift test` from this folder for native core tests. The portable checks can be rerun with `python3 Tools/validate.py`; no install necessary if Python 3.9+ available.

## Engineering gates

- P0: first Xcode simulator build and real-device compatibility.
- P1: rights-cleared 701-verse edition, provenance and validation.
- P2: reviewed local event calendar, all dates and overlap validation.
- P3: accessible native layouts, real iPhone widget/timeline/intent/wallpaper verification, app/icon/signing/privacy preparation.
- P4: optional TestFlight or App Store release only after explicit user decision.

No App Store publication or charge has occurred.
