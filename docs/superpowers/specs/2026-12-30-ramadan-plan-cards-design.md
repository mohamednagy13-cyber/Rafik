# Ramadan plan, ayah images, lock screen and greeting cards

## Why

Mohamed compared Rafik with "Sukun" and asked for its missing features (30 December 2026). This part:
a plan to prepare for Ramadan and to follow each day of it, pictures of an ayah on a photograph, the
same as a lock screen, and greeting cards. Ramadan is expected on 8 February 2027.

The look is black and gold (`DESIGN.md`). Superdesign needs a sign-in that was not available when this
was written, so the screens were designed from the guide.

## Ramadan plan

- `RamadanScreen` gets two views behind a switch: **Plan** and **Timetable**. Today's card opens the
  plan; the Prayer tab opens the timetable, as before.
- The card on Today appears from 60 days before (was 30), so there is time to make up fasts.
- **Before the month:** *a little each day* (prayers, Quran, adhkar, a voluntary fast on recommended
  days) starts empty every day; *before the month* (make up fasts, plan the reading, check the times,
  ask the doctor, write down duas, set aside for charity) is ticked once a year.
- **In the month:** fast, prayers, Quran (the day's juz, or the khatma's target), adhkar, dua at iftar,
  night prayer, charity.
  - Nights come before their days: the evening of day N begins night N+1. Night prayer is listed from
    the evening before day 1 to day 29, and Laylat al-Qadr on days 20 to 29.
  - Zakat al-Fitr is listed on days 27 to 30 and ticked once.
  - No voluntary fast is suggested on the last two days before Ramadan (Bukhari 1914).
- **The month as 30 moons:** one per day, in its own phase. Touching a past day opens it, so a tick can
  be added late. Days to come can't be opened.
- The user can add their own lines, which stand on every day, and remove them.
- No streaks, scores or red marks: "3 of 7 done", and a blank is not called missed.
- Each statement about the religion carries its hadith or ayah. References were read on sunnah.com on
  30 December 2026; the wording needs the religious reviewer.
- Kept in `rafik_ramadan_plan_v1`, on the phone and in the backup file.

## Card studio

One page for ayah images and greeting cards: the picture on black at the top, the controls under it.

- **Shapes:** square, story (9:16) and lock screen (this phone's own proportions).
- **Backgrounds:** black cloth, white marble, the Kaaba, the five mosque photographs, and five new ones
  (night sky, dunes, misty hills, sea, lanterns). All ship in the app under the Unsplash licence.
- **Text size** by a slider. Text is made smaller until it fits. If the smallest does not fit, square
  and story grow taller; the text is never cut.
- **Ayah:** exact text in the reader's own script, the place, and the meaning with its publisher when
  switched on.
- **Lock screen:** the top third stays clear for the clock and the bottom for the phone's buttons, with no app name on
  it. A meaning that does not fit is left out and the page says so; an ayah too long even alone can't be chosen for the
  lock screen. Android sets it after a question, because it replaces the picture there now. iPhone does
  not let apps do that, so the picture is saved and a line says where to choose it.
- **Greeting cards:** Ramadan, the two Eids, Hajj, Umrah, Friday and thanks. An Arabic headline, two
  ready messages in the app's language that can be rewritten, and an optional name. It opens on the
  occasion of the day. Friday has a reminder to send blessings on the Prophet ﷺ, not a
  "Jumu'ah Mubarak", because scholars differ on that greeting.
- Reached from Today, from the Ramadan plan, and for an ayah from its sheet.

## Not in this part

The dua share card, a prayer streak, reminders for the plan, video, stickers, setting a wallpaper on
iPhone.
