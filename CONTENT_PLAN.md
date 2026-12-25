# Content and sources

The prototype content is original explanatory English meanings, not an imported translation. They are for review and replacement with an approved full edition; no bulk source fetch was performed. The count of 701 and 35 in chapter 13 follows Vedic Scriptures documentation: https://vedicscriptures.github.io/docs/bhagavad-gita/

## Approved edition import

Use an edition that includes the opening Arjuna question in chapter 13. The app's stable ID is chapter/verse in the 701-source scheme. If the opening question is unnumbered and the next verse is labelled 13.1, map opening to app 13.1, edition 13.1 to app 13.2, through edition 13.34 to app 13.35. Confirm actual text alignment; never presume numbering alone. Use verified historical fallback editions: Besant and Bhagavan Das (1905 or verified 1922 edition) and K. T. Telang (1882). Sivananda requires clearance before redistribution.

The future final source manifest must record author, edition, publisher, rights review and territory, source URL/actual API route or source scan, retrieval timestamp, commit/version if available, raw SHA-256, normalized SHA-256, retained source verse ID/edition label and mapping version. If using a permitted public API, confirm actual route, schema, rate limits and inclusion of the Sivananda field at that time. No key is built into the app. Keep raw data out of the shipping target unless licensed.

The normalized file `Resources/verses.json` contains a version, status ("prototype" or "approved"), and records (id.chapter, id.verse, text, attribution, kind). To approve a release, use "approved" and all 701 unique references with "translation" kind and rights-reviewed attribution. The Swift and portable validators fail closed on invalid IDs, duplicate records or an incomplete approved catalog. Preserve the source manifest separately; manual editorial sign-off is mandatory and is not performed by a flag.

## Local calendar import

Confirm ISKCON / Gaudiya Vaishnava tradition and local authority. Use a versioned reviewed Oakville/Toronto list in America/Toronto covering current and following year and compare with the chosen temple. Dates may differ from general Hindu calendars and depend on tithi and sunrise rules; do not invent or extrapolate them.

`Resources/calendar.json` fields: version, authority, city, zone, approved, validFrom, validThrough, events. Dates are inclusive YYYY-MM-DD. Observances: id, title, theme, priority, start, end, feature (null or {chapter,verse}). For Kartik use theme "kartik", feature null, a window and a low priority. Festival and Ekadashi use distinct themes and a reviewed verse reference. Major festival priority 100, Ekadashi 50, stable ID ties. Approved calendars must include coverage boundaries; no occurrence outside valid window. If missing, expired or unapproved, show the daily verse only. For real dates, never reuse synthetic test events. 
A source example to evaluate (not used in prototype): https://www.drikpanchang.com/iskcon/iskcon-day-panchang.html?geoname-id=6167865

## Documentation consulted

- Apple WidgetKit TimelineProviderContext: https://developer.apple.com/documentation/widgetkit/timelineprovidercontext
- Apple App Intents IntentFile: https://developer.apple.com/documentation/appintents/intentfile
- Apple SwiftUI ViewThatFits: https://developer.apple.com/documentation/swiftui/viewthatfits
- Apple Shortcuts automation: https://support.apple.com/guide/shortcuts/add-automations-apdfbdbd7123/ios
- Apple Xcode compatibility: https://developer.apple.com/xcode/system-requirements/

## Release data gate

Require approved translations and calendar separately; data status and actual legal/editorial clearance must agree. Verify each verse reference against its source including 13.1 / 13.35, 14.1, 18.78, and day 701 rollover. No sample English meanings are to be falsely attributed to a translator.
