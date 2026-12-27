# GPS lap counting for Tawaf and Sa'i (optional)

Asked by the owner on 27 December 2026, from the plan's "Later" list. This
records what was built and why.

## Intent

A pilgrim whose hands are full, or who loses count, wants the phone to count.
A wrong count harms the rite, so the count must stay in the pilgrim's hands.
Tapping remains the default.

## Approaches

1. **Follow the walk with GPS and count, leaving doubtful laps to a tap
   (chosen).** Hands-free when the signal is good, honest when it is not.
2. Only suggest a lap and wait for a yes each time. Safest, but no less work
   than tapping.
3. Count steps or compass turns. Works indoors, but a phone in a hand or a
   swinging bag turns for many reasons, so it would invent laps.

## Decisions

- Tawaf: the angle walked anticlockwise around the Kaaba, from the Black Stone
  line. A lap is called 15 degrees past the line, late rather than early.
- Sa'i: arrival within 35 m of the far end. Odd laps end at Marwah, even ones at
  Safa, so the count says which end is next.
- It prefers missing a lap to adding one. A long silence, a jump across the
  Kaaba, or an impossibly quick lap leaves that lap to a tap; the tap also sets
  GPS going again.
- The seventh lap is never counted by GPS.
- A tap within 45 seconds of a GPS count asks before adding another.
- Undoing a GPS lap leaves the current lap to a tap.
- The switch is not remembered. Location is read only while it is on, and is
  neither stored nor sent.
- It works with the app open and the screen on. Counting with the screen off
  needs a background location service, a further Android permission and a Play
  declaration, so it waits until the field test shows it is worth it.
- Positions are OpenStreetMap's: the Kaaba (way 103914569), the Black Stone
  (node 1199442721) and the Sa'i walkway (way 584203412).

## Simulated walks

300 walks for each row, 5.35 laps of Tawaf or 5.5 of Sa'i at 0.9 m/s, with an
error that wanders slowly. "Asks" means it lost the lap and asked for a tap.

| Walk | Error (each axis) | Right | Asks or one short | Too many |
| --- | --- | --- | --- | --- |
| Tawaf, 15 m from the centre of the Kaaba | 3 m | 99% | 1% | 0 |
| | 6 m | 71% | 29% | 0 |
| | 10 m | 6% | 94% | 0 |
| Tawaf, 25 m | 6 m | 100% | 0 | 0 |
| | 10 m | 87% | 13% | 0 |
| | 15 m | 20% | 80% | 0 |
| Tawaf, 40 m | 10 m | 100% | 0 | 0 |
| | 15 m | 91% | 9% | 0 |
| | 19 m | 62% | 38% | 0 |
| Tawaf, 80 m | 19 m | 100% | 0 | 0 |
| Sa'i | 20 m | 99% | 1% | 0 |

With a ten-minute standstill in the middle, a lap too many appeared in up to 1%
of walks, only where the error was large for the distance (10 m at 15 m, 15 m at
25 m, 19 m at 40 m).

## Open

- A field test. Simulated drift is not the Haram: roofs, the upper Mataf floors
  and the enclosed Sa'i walkway may be worse.
- The Arabic, Urdu and Indonesian wording needs a native reader.
