# Madinah mushaf pages, and more reciters

Asked by the owner on 27 December 2026 ("proceed with both Duas and Later
section"). This records what was built and why.

## Intent

People who memorise or read daily know the Quran by its page: where the ayah sits
matters. The app should show the page they know, offline. And they should be able
to hear a reciter they like, and keep the recitation on the phone.

## Pages: approaches

1. **Text set line by line in one open font (chosen).** DigitalKhatt New Madina,
   923 KB, SIL Open Font License. Sharp at any size, follows the themes, and each
   ayah can be touched and read by a screen reader.
2. King Fahd Complex's page fonts, one per page. The exact print, but no clear
   permission to redistribute them, and tens of megabytes.
3. Page images. Large, one colour, and the same permission question.

## Pages: decisions

- **Print:** the current one, 1441H. The app used the page starts of the older
  1405H print; 25 pages start elsewhere now (121-123, 145, 532-534, 565, 568,
  570, 576, 584, 586, 588-590, 592-600), in the khatma and page numbers too.
- **Line breaks:** three sources were compared: DigitalKhatt (MIT), quran-qcf4
  (MIT) and @quran.ws/text (CC BY 4.0). They agree on all but 4 of 8,820 text
  lines (in 4:91, 13:37, 23:50, 74:53), where two of the three were followed.
- **Text:** every ayah was compared with the Tanzil text already in the app.
- **Filling a line:** the font's own wider and narrower letters, then space
  between words, and only then drawing the line up to 3% wider or as much
  narrower as it needs.
- Arabic opens in this view unless the reader chose another. The other languages
  stay ayah by ayah, as the page has no room for a meaning; touching an ayah
  shows it.
- On its side a phone shows the page at a readable size and scrolls.

## Reciters: approaches

1. **Only reciters whose recordings were offered for use in apps.** King
   Fahd Complex's site offered its recordings for free general use, apps
   included: Al-Hudhaify, Muhammad Ayyub, Abdullah Basfar, Ibrahim Al-Akhdar.
2. **The best known ones too (chosen by the owner, 27 December 2026):** Al-Husary,
   Al-Minshawi, Abdul Basit, As-Sudais and Maher Al-Muaiqly. People look for these
   voices, but no written permission was found, so a rights holder may complain.
   Each is one line in `lib/models/reciter.dart` and can be taken out.

Not settled: the files come from everyayah.com, which states no licence and does
not say that these are King Fahd's recordings. No written permission was found
for Mishary Alafasy either, who was in the app before.

## Reciters: decisions

- One reciter for the whole app, chosen behind the headphones button.
- A surah, or the whole Quran after its size is shown, can be saved and deleted.
  The buttons sit under the chosen reciter, as the list is long.
  What was saved for Alafasy before stays.
- A file counts as saved only once it is complete.
- With no internet and nothing saved, the reader is told so.

## Checks still open

A phone: playing, saving and deleting recitations. A person who knows the mushaf:
a look over the pages.
