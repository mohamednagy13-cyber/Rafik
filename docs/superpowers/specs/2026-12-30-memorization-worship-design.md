# Memorization planner, worship days and the palm

Asked for by Mohamed on 30 December 2026, after comparing Rafik with another app: a planner for memorizing the Quran, streaks for daily worship, and a tree that grows with it.

## What changes in our own rules

PRODUCT.md said "never gamified" and DESIGN.md "no streaks". Mohamed has now asked for streaks and a tree, so both files change. What stays of the old rule: nothing is ever lost, nothing scolds, nobody is compared with anybody, and the app never says what a deed is worth. The prayer tracker keeps its own rule: no streaks there. The Today card can be switched off.

## Memorization

- **Goal:** the whole Quran, one juz or one surah; from the beginning, or from the short surahs back, as most beginners do.
- **New each day:** a quarter, half, one or two mushaf pages, measured by the length of the text. A portion stays inside one surah, always holds at least one ayah, and takes a short remainder with it.
- **No debt.** The next portion is simply the first one not yet known. A missed day moves the estimated end, never piles up.
- **Review:** each portion comes back after 1, 3, 7, 14, 30 and then every 60 days. "I knew it well" moves it on, "I need it again soon" brings it back tomorrow. One day's review is limited to four times the new portion, at least three pages, and at least a thirtieth of what is known, so all of it comes round in about a month; the longest waiting come first and the rest wait.
- **Already known:** juz or surahs can be ticked. They join the review, spread over the coming days, and are never given as new. Unticking takes them out. Completing a surah or juz known in part asks first, and a portion marked as learned or reviewed can be undone from the message that follows.
- **Practice:** read, only the first words of each ayah, or all hidden; touching an ayah shows it. Hidden words are the same text in the same place, made transparent, so no letter is changed. The chosen reciter repeats the portion 1, 3, 5 times or until stopped.
- The app can't hear mistakes and says so: recite to a teacher.
- Kept on the phone (`rafik_hifz_v1`) and in the backup.

## Worship days

- **Five deeds a day:** the five prayers, Quran, adhkar, tasbih, a good deed. The day is the prayer day, Fajr to Fajr.
- Prayers come from the prayer tracker alone: done when all five are marked prayed. The app ticks Quran when a place is marked as read or a portion is learned or reviewed, adhkar when a set is finished, tasbih when 33 are counted between one Fajr and the next. All but the prayers can be ticked or unticked by hand, for worship away from the phone.
- **Days in a row:** days with at least one deed. Today counts once something is done and does not break the row before that. Days marked "prayer not required" never break it.
- A month of days, the longest row, and all days so far. No message when a row ends.
- Kept on the phone (`rafik_worship_v1`, `rafik_worship_card_v1`) and in the backup.

## The palm

- A date palm sewn in gold on the black cloth: a seed, a sprout, fronds, a trunk, then dates. The five stars over it are today's deeds, gold when done.
- It grows with every deed ever done and never shrinks or withers. At 300 deeds it is full grown and stays in the garden; the next deed plants another.
- Under it stands Ibrahim 14:24 from the app's own Quran text with the meaning in the reader's language, and the line that this is only a picture and the reward is with Allah alone.
- Still with reduced motion.

## Where it is

- Quran tab: one row under the khatma. Today: the memorization card while a plan runs or anything known by heart is under review, and the palm card under the prayers.

## Left out

- A daily reminder for memorization: needs native Android and iPhone work.
- Checking recitation by voice, sharing, comparing with others.

## Designed without Superdesign

Superdesign needs its owner to sign in, which had not happened when this was built, so the screens were designed straight in Flutter with DESIGN.md and checked as screenshots.
