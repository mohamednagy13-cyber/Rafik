# iPhone app

Asked by the owner on 27 December 2026: prepare the iPhone build until there is
an Apple developer account. This records what was built and why.

## Intent

The Flutter screens already ran on iOS in principle, but azan, reminders,
widgets, sharing, backup files and links were Android code and did nothing on an
iPhone. Prepare all of it, so that an account is the only thing missing.

## Approaches

1. **Our own Swift code behind the same Dart calls as Android (chosen).** No new
   packages, the Dart code hardly changes, and the widgets can share the code.
2. Packages such as flutter_local_notifications and home_widget. Less Swift for
   the alerts, but the widgets and prayer times still need Swift, and there would
   be two ways to do the same thing.

## What iOS does not allow, and what the app does instead

| Android | iPhone |
|---|---|
| The full azan plays at prayer time | An alert sound can last 30 seconds, so it plays the start of the azan, cut at the end of a phrase. A tap within 10 minutes opens the app and plays all of it |
| Alarms are renewed for ever | At most 64 alerts can wait. Azan is set about 10 days ahead, or 5 with reminders before prayer, and renewed when the app opens or iOS refreshes it. A day before they run out, an alert asks the user to open the app |
| The adhkar widget plays by itself | "Play All" opens the app at that dua and plays there |

## Decisions

- The app needs iOS 15, the widgets iOS 17 (for buttons inside a widget).
- iPhone only for now. An iPad can still run it, and iPad support can be added
  later but never taken away again.
- Widgets: prayer times (small, medium, lock screen) and adhkar (medium, large).
- The text comes from the Android strings through `tool/export_ios_text.py`, so
  there is one place to translate. A test fails when the copy is out of date.
- Prayer times are calculated in Swift as well. 200 days worked out by the app are
  the test for it, to the minute.
- The Qibla uses the iPhone's own compass. The raw sensor used on Android is not
  corrected on iOS for the phone's own magnetism.
- The share text leaves out the Google Play link: Apple rejects apps that point to
  other stores.
- Builds and tests run on GitHub's Macs (`.github/workflows/ios.yml`).
