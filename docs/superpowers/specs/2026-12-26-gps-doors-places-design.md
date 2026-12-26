# GPS: nearest door, way to Al-Rawdah, places to visit

Asked by the owner on 26 December 2026. This records what was built and why.

## Intent

A pilgrim at either mosque wants the closest numbered door and, in Madinah, the
direction to Al-Rawdah. Away from the mosques they want to know what to visit
and how far it is. All of it offline, with the location staying on the phone.

## Approaches

1. **Door and place positions shipped in the app, arrow from GPS and compass
   (chosen).** Offline, private, reuses the "Way back" behaviour.
2. Hand off to a maps app. Little work, but needs a connection and maps apps do
   not know the door numbers.
3. Indoor map of each mosque. Best answer indoors, but needs floor plans we do
   not have the right to ship.

## Decisions

- A door with several openings is listed once, at its nearest opening. This is
  how "the Umrah door is one door" is read.
- More than 2 km from the mosque no door is named; the arrow points to the mosque.
- Above 30 m of GPS uncertainty the screen says to check the number on the door.
- Door positions are from OpenStreetMap (`flutter_app/tool/import_doors.py`),
  place positions from OpenStreetMap through Overture Maps (2026-12-16.0). No
  coordinate is guessed.
- The map still tags Al-Fath, Umrah and Al-Quds with their old numbers. The app
  shows 45, 62 (both per SPA, 28 April 2025) and 55 (the map's earlier name).
- Place notes are historical and short, with no rulings or promised rewards.

## Open

- Whether the door numbers match the signs on site. Secondary sources say new
  signs went up in part of Masjid al-Haram in February 2026.
- A religious reviewer for the place notes.
- A field test at both mosques: GPS indoors and under the courtyard umbrellas.
