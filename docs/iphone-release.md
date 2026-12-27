# Putting the iPhone app in the App Store

The project is prepared. These steps need an Apple developer account. Apple's
rules below were read on 27 December 2026.

## 1. Open the account

[Enroll here](https://developer.apple.com/programs/enroll/). It costs 99 USD a
year and needs an Apple Account with two-factor authentication.

- **As an individual:** quickest, but your legal name is shown as the seller.
- **As an organization:** the organization's name is shown. It must be a legal
  entity with a D-U-N-S number and its own website.

## 2. Decide the name and the app ID

The app ID can never change after the first upload. The project uses
`com.umrahduas.umrahDuas`. To change it, replace it everywhere under
`flutter_app/ios`, including the widget ID, the group ID and the refresh ID.

## 3. Register with Apple

With the team set in Xcode, or in the
[developer site](https://developer.apple.com/account/resources/identifiers/list):

- App ID `com.umrahduas.umrahDuas`, with App Groups and Time Sensitive Notifications
- App ID `com.umrahduas.umrahDuas.RafikWidgets`, with App Groups
- App group `group.com.umrahduas.umrahDuas`

## 4. Sign and upload

This can be done without owning a Mac: create an App Store Connect API key, save
it in the repository's GitHub secrets, and extend `.github/workflows/ios.yml` to
sign and upload. Never commit the key. Apple requires Xcode 26 or later.

## 5. Try it on a real iPhone with TestFlight

A simulator cannot show these:

- Azan alert with the phone locked, on silent, and in a Focus
- The full azan after tapping the alert
- Alerts continuing after several days without opening the app
- Qibla against a known direction
- Widgets on the home and lock screens, and their buttons
- Recitation continuing with the screen locked
- Saving and opening a backup, and sharing an image

## 6. The store page

- Screenshots from a 6.9-inch iPhone, description, keywords, support address
- Privacy policy: `flutter_app/web/privacy.html`, checked for iPhone wording
- Privacy answers: check them against what the app does at that time
- Age rating questions, and trader status for the European Union
- Permission for the five azan recordings and the recitations, if Apple asks

Then add the App Store link to `_shareMessage` in
`flutter_app/lib/widgets/settings_sheet.dart`.
