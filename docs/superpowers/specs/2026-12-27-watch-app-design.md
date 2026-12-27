# Rafik on the watch

Asked by the owner on 27 December 2026 ("please proceed with both Duas and Later section");
the plan describes the item as prayer times and lap counting on the watch. This records what
was built and why.

## Intent

In Tawaf and Sa'i the phone is in a bag and the hands are busy. The count, and the next
prayer, should be one glance or one tap away on the wrist.

## Approaches

1. **A native Wear OS app in a build of its own (chosen).** Small, starts fast, can stay in
   view with the wrist down, and cannot break a phone release.
2. Flutter on the watch. Shares the Dart code, but is large and slow to start on a watch,
   and always-on display and the crown need native code anyway.
3. A module inside `flutter_app/android`. `flutter build appbundle` would build it each time.

Apple Watch waits for the iPhone app and an Apple developer account.

The screens are plain Android views and two drawn rings rather than Compose: the design is
mostly drawing, and it could be compiled and looked at where Google's Maven repository
cannot be reached.

## Decisions

- **One prayer engine.** The phone's `PrayerTimeEngine.kt` is compiled into the watch app,
  so the two agree to the minute.
- **The phone is the only place for settings.** City, method, madhab, corrections, Hijri
  correction and language go over with the Wearable Data Layer each time the phone app
  updates its own widgets. Without a phone: Makkah, Umm al-Qura and the watch's language,
  with the city always named above the time.
- **The ring is the day:** noon at the top, midnight at the bottom, a sandstone point at each
  prayer, a teal arc from now to the next one.
- **The counter fills anticlockwise,** as the Kaaba is walked round. Sa'i also names the leg.
- The whole screen counts. A second tap within 1.5 seconds is the same lap; the touch that
  wakes the screen is none.
- A count is forgotten 12 hours after its last lap, so that yesterday's 3 is not taken for
  today's.
- Watch and phone keep separate counts. Merging two counts of one Tawaf has no safe answer.

## Not in this version

- Azan or alerts from the watch app. Whether the phone's own alerts reach the watch is on
  the list to try on a real watch.
- A tile or a watch face complication for the next prayer: the natural next step.
- Jamarat pebbles, tasbih, duas.

## Open

- A build with the real Android tools, and a real watch (list in `wear_app/README.md`).
- Play's Data safety form: the prayer city now goes to the user's own watch through Google
  Play services. Check the form's wording before release.
- A native Urdu and Indonesian reader for the new texts.
