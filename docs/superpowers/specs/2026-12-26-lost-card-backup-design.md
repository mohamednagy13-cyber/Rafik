# "I'm lost" card, and backup to a file

Asked by the owner on 26 December 2026 ("proceed with next actions", on the
feature list that recommended these two first). This records what was built and why.

## Intent

A pilgrim who is lost often cannot speak to the people around them. One tap
should show a card, in Arabic, that a stranger or guard can read and act on.
And a new phone should not cost the pilgrim their contacts, khatma or saved duas.

## Lost card: approaches

1. **A full-screen Arabic card inside the app (chosen).** Large text, buttons
   that call the hotel and the contacts. Works offline.
2. An image to save to the gallery. No calling, and it goes out of date.
3. A lock screen notification. Quick to reach, but shows the hotel and family
   numbers to anyone who picks up the phone.

## Lost card: decisions

- Always Arabic, right to left and dark on white, whatever the app's language and
  theme: the reader is someone else, probably in the sun. One line under the
  headline tells the pilgrim, in their language, what it says.
- The headline is worded without grammatical gender.
- No room number: the card is handed to strangers. The editor says so.
- Contacts are the ones already kept under Emergency, not a second list.
- The map button appears when the hotel has been saved in Way back.
- 911 and 1966 are always on the card, so it is useful before it is filled in.
- What the pilgrim types is shown as typed. Nothing is translated, as a wrong
  hotel name is worse than a Latin one; the editor asks for the name in Arabic
  as on the hotel's own card.

## Backup: approaches

1. **One file through the phone's own file picker (chosen).** The user decides
   where it goes (Downloads, Drive, a memory card). No account or server.
2. Cloud sync. Automatic, but needs accounts and a server holding locations and
   family numbers.
3. A code to copy or scan. Too much data for it.

## Backup: decisions

- Restoring replaces, after asking. Merging two khatmas or prayer cities has no
  right answer.
- The file is JSON with a format number. Only known settings of the right type
  are read; a damaged file changes nothing, and a failed restore is undone.
- `AppBackup.keys` lists every setting. A test reads the source and fails when a
  new one is neither listed nor left out on purpose.
- Left out: downloaded audio (it can be fetched again) and the last dua shown.
- The file is not encrypted; the app says to keep it private.
- Android and web. Hidden on iOS, where the app has no file bridge yet.

## Open

- Test on a real phone: calling, the file picker, Drive as the destination.
- A native Urdu and Indonesian reader for the new texts.
