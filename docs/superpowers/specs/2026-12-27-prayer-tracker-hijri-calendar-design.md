# Prayer tracker and Hijri calendar

## Why

Mohamed asked on 27 December 2026 for the rest of the product plan, including a prayer tracker with missed prayers, and a Hijri calendar with occasions and fasting reminders. Both serve daily use, outside Umrah and Hajj.

## Goals

- Mark the five prayers in one touch, from the first screen.
- Keep an honest count of prayers to make up (qada), and bring it down one by one.
- See the Hijri month, what each day is, and which days are recommended for fasting, with the source.
- Be reminded the evening before a fast, without opening the app or using the internet.

Never: points, streaks, percentages, trophies, levels, sharing, or a message that scolds. An unmarked prayer is never called missed.

## Prayer tracker

- **Marks**: none, prayed, missed, not required. Only the person sets them. "Not required" covers, for example, menstruation: it fills the prayers left on that day and adds nothing to make up.
- **The day** runs from Fajr to Fajr, so Isha can still be marked at 1 am. A prayer can be marked from its time; Asr from Dhuhr and Isha from Maghrib, because pilgrims and travellers combine them.
- **To make up**: one count for each prayer. Marking a prayer missed adds one, changing that mark takes it off again. "Made up one" takes one off. A period of days can be added at once, and any count typed in. The app says scholars differ on long periods and does not rule.
- **Kept** on the phone only (`rafik_prayer_log_v1`), and in the backup file.

## Hijri calendar

- Month grid with Hijri days first and Gregorian below; the moon at the top shows the chosen day's phase. Same calculated calendar and the same user correction as the rest of the app.
- **Occasions**: new year, Tasu'a, Ashura, Ramadan, its last ten nights, Eid al-Fitr, six of Shawwal, the first ten days of Dhu al-Hijjah, Tarwiyah, Arafah, Eid al-Adha, Tashriq.
- **Fasts**: Mondays and Thursdays, the 13th to 15th, Tasu'a, Ashura, Arafah. Never shown on the two Eids or Tashriq, nor in Ramadan.
- **Left out**: the Mawlid, 27 Rajab and 15 Sha'ban. Scholars differ on marking them, and the app does not pick. For the religious reviewer to decide.

## Fasting reminders

Three switches, all off at first: Mondays and Thursdays, white days, special days (Tasu'a, Ashura, Arafah, the start of the six of Shawwal). One time for all, 8 pm on the evening before.

## Approaches for the reminders

1. Repeat the calendar rules in Kotlin. Always current, but two copies of religious rules can drift apart.
2. **Chosen:** the app works out the next 400 days of fasts and gives Android the list. One copy of the rules. The list is renewed each time the app opens, or when the Hijri date is corrected. If the app is not opened for 400 days the reminders stop.
