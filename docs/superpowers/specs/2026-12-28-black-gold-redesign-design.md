# Black and gold: a new look for Rafik

Asked by the owner on 28 December 2026: the colours, design and style should be richer and more
elegant, with better icons, realistic high-resolution prayer backgrounds, and a much better app icon
and home-screen widgets. This records what was built and why. The rules for new work are in
`DESIGN.md`.

## Approaches

Three looks were drawn on the real screens:

1. **Black and gold (chosen by the owner).** The cloth of the Kaaba: a black header closed by one
   gold band, photographs, quiet pages.
2. Green and marble. Close to what the app had.
3. Evening indigo. Handsome, but could belong to any prayer app.

## Decisions

- **Colours are tokens.** The four looks keep their saved ids, so nobody's choice is lost; two of
  them are now black and gold by night and by day. `emerald*` became `primary*`.
- **Gold is decoration, `goldStrong` is text.** The first is too light to read on white.
- **Photographs, not drawings,** for the five prayers: all of the Prophet's Mosque, all under the
  Unsplash licence, shipped inside the app so they work offline. The competitor's pictures were not used.
- **One icon font** built from Hugeicons free (MIT) replaces Material's icons and the hand-drawn tabs.
- **El Messiri for headings** (Open Font License), because one face draws both Latin and Arabic.
  Quran and dua text keep their own faces and were not touched.
- **The app icon** is drawn by a script in every size, for phone, iPhone, web and watch.
- **Widgets:** the two Android widgets were rebuilt and a small next-prayer widget was added. They stand
  on the prayer's photograph. The refresh button on the prayer widget is gone: the widget updates
  itself at each prayer. The iPhone widgets follow the same look.
- **The watch app** takes the same colours on true black.

## Open

- Widgets, their countdown and the launch screen on a real Android phone.
- iPhone and watch on real devices.
- Store screenshots and artwork still show the old look.
