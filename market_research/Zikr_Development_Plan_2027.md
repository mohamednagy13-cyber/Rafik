# Zikr: development plan, December 2026 to late 2027

Based on the [market survey](Sakina_Market_Survey_2026-12.md) of 5 December 2026.

## Goal

A calm, private Umrah and Hajj companion that is ready for Ramadan (around early February 2027) and Hajj (around mid-May 2027). Free, no ads, no account, works offline. Dates in the Islamic calendar depend on moon sighting.

## Already done

| Survey priority | State |
|---|---|
| One app name | Renamed to Zikr; store graphic still shows the old name |
| Source on every dua | App and review sheet ready; **no dua reviewed yet** |
| Urdu and Indonesian | Menus, dua titles, Hajj steps, widgets and notifications; **no native speaker check yet**; dua notes still Arabic |
| Also fixed | Favorites saving several duas at once |

## Release 1: launch (public by mid-January)

**Status, 5 December 2026:** a release is in Google Play testing and is waiting for 12 testers.

| Task | Owner | By |
|---|---|---|
| Confirm the name | You | 12 Dec |
| Upload a new build with the languages, widget and Favorites changes (version code above the one now in testing) | Developer, you | 12 Dec |
| Test on real phones; set up git; back up the signing key | You, developer | 12 Dec |
| Send both review sheets to reviewers | You | 12 Dec |
| New store graphic and screenshots; redeploy privacy page | You, developer | 18 Dec |
| 12 or more testers opted in (aim for 18 to 20) | You | 20 Dec |
| Fix what testers and reviewers find | Developer | 3 Jan |
| Apply for public release, 14 days after the 12th tester joins | You | 4 Jan |
| Public on Google Play | Google review, usually 7 days or less | mid-January |

The [12-tester, 14-day rule](https://support.google.com/googleplay/android-developer/answer/14151465) counts from the day 12 testers are opted in, and they must stay opted in. If the 12th joins later than 20 December, every later date moves with it. After about 10 January, public release before Ramadan is doubtful.

**Choose testers who double as reviewers:** people who have performed Umrah, older users, and Urdu and Indonesian speakers. Ask them which missing features they would want most. The survey included no pilgrim interviews.

**Must be true before public release:** dua sources, text and audio reviewed; Urdu and Indonesian checked. If a language is not checked in time, hold it back.

## Release 1.1: before Ramadan (end of January)

**Built on 5 December 2026, not yet tried on a phone:** preparation and packing checklist (with a Nusuk link for the Rawdah), emergency numbers, saved hotel and tent locations with an arrow back, and the small-widget fix. The way-back feature was planned for Release 2 and is done early. See also the [visual enhancements](Zikr_Visual_Enhancements.md).

| Feature | Size | Needs content review |
|---|---|---|
| Preparation and packing checklist | Small | Light |
| Emergency numbers, offline | Small | Verify each number |
| Fix cut-off text on small Adhkar widget | Small | No |
| Miqat guide, Ihram prohibitions, notes for women, common mistakes | Medium | **Yes** |

If the reviewer cannot approve the last item by mid-January, it moves to Release 2.

## Release 2: before Hajj (early April)

| Feature | Size | Needs content review |
|---|---|---|
| Madinah and Ziyarah guide | Medium | Yes |
| Separate paths for Tamattu, Qiran and Ifrad | Medium | Yes |
| Save hotel or tent location and point back to it | Medium | No |
| Reminder and link to book the Rawdah in Nusuk | Small | No |
| Dua notes in English, Urdu and Indonesian | Medium | Yes, after the Arabic is approved |

Freeze features by late April. Only fix faults during Hajj.

## Release 3: after Hajj (June onwards)

Order to be decided from ratings, reviews and tester feedback.

| Feature | Size |
|---|---|
| Adhan notifications | Medium |
| Turkish, French, Bangla, Hindi, Malay | Large |
| Indo-Pak Quran script | Medium |
| Tasbih counter, own duas in routines, streaks | Medium |
| Optional automatic Tawaf counting (GPS is unreliable in the Haram) | Large |
| iPhone release (Android widgets and reminders would need rebuilding) | Large |

Sizes are rough estimates.

## Not planned

- Permits and bookings: Nusuk is the official channel.
- Live group tracking: needs servers and accounts, against the privacy promise.
- AI answers to religious questions: a wrong ruling would damage trust.
- Full Quran reader or social feed: large apps already do these well.

## How to judge progress

The app has no analytics, to keep the privacy promise. Use what Google Play Console provides (installs, ratings, reviews, crashes) and direct tester feedback. Set targets after the first month of real figures.

## Main risks

| Risk | Response |
|---|---|
| Reviewer is slow | Line them up now; release only approved content |
| Fewer than 12 testers stay for 14 days | Recruit 18 to 20 |
| "Zikr" is crowded or contested | Check trademarks; decide before the closed test |
| Signing key lost | Keep a copy outside this computer |
