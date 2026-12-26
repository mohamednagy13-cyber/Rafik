import 'package:flutter/widgets.dart';

import '../models/quran_edition.dart';

/// Loads [edition] and rebuilds with its text: null while loading, when it
/// could not be opened ([failed]), or when no edition is chosen.
class EditionBuilder extends StatefulWidget {
  final QuranEdition? edition;
  final Widget Function(
    BuildContext context,
    QuranEditionText? text,
    bool failed,
  ) builder;

  const EditionBuilder({
    super.key,
    required this.edition,
    required this.builder,
  });

  @override
  State<EditionBuilder> createState() => _EditionBuilderState();
}

class _EditionBuilderState extends State<EditionBuilder> {
  QuranEditionText? _text;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(EditionBuilder old) {
    super.didUpdateWidget(old);
    if (old.edition != widget.edition) _load();
  }

  Future<void> _load() async {
    final edition = widget.edition;
    _failed = false;
    _text = edition == null ? null : QuranEditionText.ready(edition);
    if (edition == null || _text != null) return;
    QuranEditionText? loaded;
    try {
      loaded = await QuranEditionText.load(edition);
    } catch (_) {
      // The Arabic text must stay readable without it.
    }
    if (!mounted || edition != widget.edition) return;
    setState(() {
      _text = loaded;
      _failed = loaded == null;
    });
  }

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _text, _failed);
}
