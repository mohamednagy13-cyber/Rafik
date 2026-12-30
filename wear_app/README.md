# Rafiqy on the watch (Wear OS 3 and later)

Prayer times and a Tawaf and Sa'i lap counter. Works without the phone and without a network.

- It is the same application as the phone app (`com.umrahduas.umrah_duas`), in a Gradle
  build of its own, so that a phone release never waits for it.
- `PrayerTimeEngine.kt`, `AppLanguage.kt`, the launcher icon and the phone app's native
  strings are copied from `flutter_app/android` during the build. Change them there.
- The version comes from `flutter_app/pubspec.yaml`; the version code is 100000 more.
- It must be signed with the phone app's key: `flutter_app/android/key.properties`.
  With another key the phone cannot send its city and language.

## Build

Needs JDK 17 or later and the Android SDK (`ANDROID_HOME`, or `sdk.dir` in `local.properties`).

    ./gradlew :app:testDebugUnitTest     # lap and prayer logic
    ./gradlew :app:installDebug          # to a watch or a Wear OS emulator
    ./gradlew :app:bundleRelease         # app/build/outputs/bundle/release/app-release.aab

In Play Console the bundle goes to the Wear OS track of the same app, once Wear OS has been
added under Advanced settings, Form factors.

## Try on a real watch

1. Before the phone app is opened: Makkah, the watch's language, the hint at the bottom.
2. Open the phone app, change city and language: the watch follows, open or closed.
3. Count a Tawaf: each tap buzzes, a double tap counts once, Undo works, the seventh lap
   buzzes long. Lower the wrist between laps: the count stays in view, and the touch that
   wakes the screen does not count.
4. Press the crown in the middle of a count: the icon on the watch face leads back to it.
5. Turn the crown on the first page, swipe right to leave, largest text size, TalkBack.
