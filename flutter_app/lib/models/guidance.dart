import '../l10n/app_lang.dart';
import 'hajj_step.dart';
import 'holy_places.dart' show LocalText;

/// Whether the Hajj and Umrah guidance and the 99 Names show while they wait
/// for review, under a "Draft" notice. On in every build, by the owner's choice
/// (30 Dec 2026); `--dart-define=SHOW_UNDER_REVIEW=false` hides them again.
const kShowUnderReview =
    bool.fromEnvironment('SHOW_UNDER_REVIEW', defaultValue: true);

enum GuidanceKind { doIt, avoid, note, mistake, differ }

GuidanceKind _kind(String key) => switch (key) {
      'do' => GuidanceKind.doIt,
      'avoid' => GuidanceKind.avoid,
      'note' => GuidanceKind.note,
      'mistake' => GuidanceKind.mistake,
      'differ' => GuidanceKind.differ,
      _ => throw FormatException('Unknown guidance kind: $key'),
    };

LocalText _local(dynamic json) => LocalText(
      ar: json['ar'] as String,
      en: json['en'] as String,
      ur: json['ur'] as String,
      id: json['id'] as String,
    );

/// One piece of guidance: a sentence or two, with where it comes from.
class GuidanceItem {
  final String id;
  final GuidanceKind kind;
  final LocalText text;

  /// For a mistake: what to do instead.
  final LocalText? fix;
  final List<String> sources;

  /// The wording each language's reviewer approved, by language code.
  final Map<String, String> approved;

  const GuidanceItem({
    required this.id,
    required this.kind,
    required this.text,
    required this.sources,
    this.fix,
    this.approved = const {},
  });

  factory GuidanceItem.fromJson(Map<String, dynamic> json) => GuidanceItem(
        id: json['id'] as String,
        kind: _kind(json['kind'] as String),
        text: _local(json['text']),
        fix: json['fix'] == null ? null : _local(json['fix']),
        sources: (json['sources'] as List).cast<String>(),
        approved: {
          for (final MapEntry(:key, :value)
              in (json['review'] as Map<String, dynamic>).entries)
            key: (value as Map<String, dynamic>)['text'] as String,
        },
      );

  /// What a reviewer reads and approves in one language.
  String wording(AppLang lang) =>
      fix == null ? text.of(lang) : '${text.of(lang)}\n${fix!.of(lang)}';

  /// Approved by a scholar in Arabic and, for another language, by a reader of
  /// that language too. Changing the text afterwards cancels the approval.
  bool approvedIn(AppLang lang) =>
      approved['ar'] == wording(AppLang.ar) &&
      approved[lang.code] == wording(lang);
}

class GuidanceSection {
  final String id;
  final LocalText title;

  /// The drawing shown above the items: 'miqats', 'tawaf' or 'sai'.
  final String? drawing;

  /// What the drawing says in words, reviewed together with it.
  final GuidanceItem? caption;
  final List<GuidanceItem> items;

  const GuidanceSection({
    required this.id,
    required this.title,
    required this.items,
    this.drawing,
    this.caption,
  });

  factory GuidanceSection.fromJson(Map<String, dynamic> json) =>
      GuidanceSection(
        id: json['id'] as String,
        title: _local(json['title']),
        drawing: json['drawing'] as String?,
        caption: json['caption'] == null
            ? null
            : GuidanceItem.fromJson(json['caption'] as Map<String, dynamic>),
        items: _items(json['items']),
      );
}

List<GuidanceItem> _items(dynamic json) => [
      for (final item in json as List)
        GuidanceItem.fromJson(item as Map<String, dynamic>),
    ];

/// The three ways to perform Hajj.
enum HajjType {
  tamattu,
  qiran,
  ifrad;

  static HajjType? fromKey(String? key) =>
      values.where((t) => t.name == key).firstOrNull;
}

class _PathStep {
  final String id;

  /// 'first', or 'replace:' and the id of the shared step it stands in for.
  final String at;
  final LocalText day, title, location;
  final String? counter;
  final List<GuidanceItem> items;

  _PathStep.fromJson(Map<String, dynamic> json)
      : id = json['id'] as String,
        at = json['at'] as String,
        day = _local(json['day']),
        title = _local(json['title']),
        location = _local(json['location']),
        counter = json['counter'] as String?,
        items = _items(json['items']);

  HajjGuideStep build(int number, HajjGuideStep? replaced) => HajjGuideStep(
        id: id,
        stepNumber: number,
        dayGroup: replaced?.dayGroup ?? 'before',
        dayBadgeAr: day.ar,
        dayBadgeEn: day.en,
        dayBadgeUr: day.ur,
        dayBadgeId: day.id,
        titleAr: title.ar,
        titleEn: title.en,
        titleUr: title.ur,
        titleId: title.id,
        locationAr: location.ar,
        locationEn: location.en,
        locationUr: location.ur,
        locationId: location.id,
        rulingsAr: _lines(AppLang.ar),
        rulingsEn: _lines(AppLang.en),
        rulingsUr: _lines(AppLang.ur),
        rulingsId: _lines(AppLang.id),
        counterModeLink: counter,
        sources: {for (final item in items) ...item.sources}.toList(),
      );

  /// In the timeline an item has no mark beside it, so "avoid" and "scholars
  /// differ" are said in words.
  List<String> _lines(AppLang lang) => [
        for (final item in items)
          switch (item.kind) {
            GuidanceKind.avoid =>
              '${lang.l10n.guidanceAvoid}: ${item.text.of(lang)}',
            GuidanceKind.differ =>
              '${lang.l10n.guidanceDiffer}. ${item.text.of(lang)}',
            _ => item.text.of(lang),
          },
      ];
}

class HajjPath {
  final HajjType type;
  final LocalText name, summary;
  final List<_PathStep> _steps;

  HajjPath.fromJson(Map<String, dynamic> json)
      : type = HajjType.values.byName(json['id'] as String),
        name = _local(json['name']),
        summary = _local(json['summary']),
        _steps = [
          for (final step in json['steps'] as List)
            _PathStep.fromJson(step as Map<String, dynamic>),
        ];

  Iterable<GuidanceItem> get items => _steps.expand((s) => s.items);

  /// This path's own steps, with the shared ones it does not replace.
  late final List<HajjGuideStep> steps = () {
    final all = <HajjGuideStep>[];
    for (final step in _steps.where((s) => s.at == 'first')) {
      all.add(step.build(all.length + 1, null));
    }
    for (final shared in kHajjGuideSteps) {
      final own =
          _steps.where((s) => s.at == 'replace:${shared.id}').firstOrNull;
      all.add(own?.build(all.length + 1, shared) ?? shared);
    }
    return List<HajjGuideStep>.unmodifiable(all);
  }();
}

class GuidanceTopic {
  final String id;
  final LocalText title, intro;
  final List<GuidanceSection> sections;
  final List<HajjPath> paths;

  GuidanceTopic.fromJson(Map<String, dynamic> json)
      : id = json['id'] as String,
        title = _local(json['title']),
        intro = _local(json['intro']),
        sections = [
          for (final section in json['sections'] as List)
            GuidanceSection.fromJson(section as Map<String, dynamic>),
        ],
        paths = [
          for (final path in json['paths'] as List? ?? const [])
            HajjPath.fromJson(path as Map<String, dynamic>),
        ];

  Iterable<GuidanceItem> get items => [
        ...sections.expand((s) => [?s.caption, ...s.items]),
        ...paths.expand((p) => p.items),
      ];

  /// Only a fully reviewed topic counts: half a set of rulings can mislead.
  bool reviewedIn(AppLang lang) => items.every((i) => i.approvedIn(lang));
}

/// Hajj, Umrah and Madinah guidance from assets/data/guidance.json.
class Guidance {
  final List<GuidanceTopic> topics;
  final Map<String, ({LocalText title, String url})> _named;

  /// Whether topics still waiting for review are shown.
  final bool drafts;

  const Guidance.empty()
      : topics = const [],
        _named = const {},
        drafts = false;

  Guidance.fromJson(
    Map<String, dynamic> json, {
    this.drafts = kShowUnderReview,
  })  : topics = [
          for (final topic in json['topics'] as List)
            GuidanceTopic.fromJson(topic as Map<String, dynamic>),
        ],
        _named = {
          for (final MapEntry(:key, :value)
              in (json['sources'] as Map<String, dynamic>).entries)
            key: (
              title: _local((value as Map<String, dynamic>)['title']),
              url: value['url'] as String,
            ),
        };

  /// The topics a pilgrim may see in this language.
  List<GuidanceTopic> visible(AppLang lang) =>
      [for (final t in topics) if (drafts || t.reviewedIn(lang)) t];

  GuidanceTopic? topic(String id, AppLang lang) =>
      visible(lang).where((t) => t.id == id).firstOrNull;

  List<HajjPath> hajjPaths(AppLang lang) =>
      topic('hajj_types', lang)?.paths ?? const [];

  /// The name and link of a source: one listed in the file, or a reference such
  /// as `quran:2:196`, `bukhari:1524` or `iqa:33738`.
  ({String title, Uri url}) source(String key, AppLang lang) {
    final named = _named[key];
    if (named != null) {
      return (title: named.title.of(lang), url: Uri.parse(named.url));
    }
    final parts = key.split(':');
    if (parts case ['quran', final sura, final ayah]) {
      final name = lang.pick(ar: 'القرآن', en: 'Quran', ur: 'قرآن', id: 'Al-Quran');
      return (
        title: '$name $sura:$ayah',
        url: Uri.parse('https://quran.com/$sura/$ayah'),
      );
    }
    final [collection, number] = parts;
    if (collection == 'iqa') {
      final name = lang.pick(
        ar: 'الإسلام سؤال وجواب',
        en: 'IslamQA',
        ur: 'اسلام سوال و جواب',
        id: 'IslamQA',
      );
      return (
        title: '$name $number',
        url: Uri.parse('https://islamqa.info/${lang == AppLang.ar ? 'ar' : 'en'}/answers/$number'),
      );
    }
    final name = switch (collection) {
      'bukhari' => lang.pick(
          ar: 'صحيح البخاري',
          en: 'Sahih al-Bukhari',
          ur: 'صحیح بخاری',
          id: 'Sahih al-Bukhari',
        ),
      'muslim' => lang.pick(
          ar: 'صحيح مسلم',
          en: 'Sahih Muslim',
          ur: 'صحیح مسلم',
          id: 'Sahih Muslim',
        ),
      'abudawud' => lang.pick(
          ar: 'سنن أبي داود',
          en: 'Sunan Abi Dawud',
          ur: 'سنن ابی داؤد',
          id: 'Sunan Abi Dawud',
        ),
      'ibnmajah' => lang.pick(
          ar: 'سنن ابن ماجه',
          en: 'Sunan Ibn Majah',
          ur: 'سنن ابن ماجہ',
          id: 'Sunan Ibnu Majah',
        ),
      _ => throw FormatException('Unknown source: $key'),
    };
    return (
      title: '$name $number',
      url: Uri.parse('https://sunnah.com/$key'),
    );
  }
}
