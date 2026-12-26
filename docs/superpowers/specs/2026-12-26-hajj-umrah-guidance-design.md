# Hajj and Umrah guidance

Asked by the owner on 26 December 2026 ("yes keep building"), as items 7-9, 19
and 21 of the improvement plan. This records what was built and why.

## Intent

A pilgrim, often on a first journey, wants to know where to enter ihram, what
ihram forbids, which mistakes to avoid, what a woman does if her period starts,
and how their own kind of Hajj runs. Offline, in four languages. This is
religious guidance, so every line names its source and nothing reaches a store
release until a qualified reviewer has approved it.

## Approaches

1. **One content file, shown by topic pages, with the review state in the file
   (chosen).** The reviewer's sheet, the app and the release check read the same
   text, as `duas.json` already does.
2. Dart constants, like the existing Hajj steps. Fits the code, but a review
   sheet has to parse source code, and approval has nowhere to live.
3. Link to the Ministry's guides. Needs a connection and lacks Indonesian.

## Decisions

- Content is in `flutter_app/assets/data/guidance.json`. Each item has a kind
  (do, avoid, note, mistake, differ), four languages and one or more sources.
- **Release gate.** A topic shows in a release build only when every item in it
  is approved in Arabic by a scholar and, for another language, in that language
  too. An approval holds the wording that was approved: changing the text cancels
  it. Drawings are approved through their caption. Debug builds, and release
  builds made with `--dart-define=GUIDANCE_DRAFTS=true`, show drafts under a
  "Draft" notice. The unapproved text is still inside the app's files, unseen.
- Where the schools differ in a way that changes what a pilgrim does, the item
  says so and names who holds what. The app does not choose.
- Tamattu, Qiran and Ifrad each get their own Hajj timeline. The ten shared
  steps keep their ids, so progress already ticked is kept. Until a kind is
  chosen, or while that topic is unapproved, the timeline is the one before.
- The drawings are painted in code, as seen from above, never mirrored in
  right-to-left languages. The walk plays once, then on tap; with reduced
  motion it stands still.
- The Ministry's distances are used for the miqats. Saudipedia gives others.

## Open

- A qualified reviewer for the content, and native readers for Urdu and
  Indonesian.
- Rawdah permit rules change; check them before each season.
