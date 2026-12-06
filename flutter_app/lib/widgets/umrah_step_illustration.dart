import 'package:flutter/material.dart';

/// Real, offline-bundled high-resolution photographs of the Umrah holy sites
/// in Makkah (Wikimedia Commons open-license photography, 960x440 JPEGs).
class UmrahStepIllustration extends StatelessWidget {
  final String stepId;
  final double height;

  const UmrahStepIllustration({
    super.key,
    required this.stepId,
    this.height = 136,
  });

  String get _assetPath {
    const validIds = {
      'miqat',
      'talbiyah',
      'enter_haram',
      'tawaf',
      'maqam',
      'zamzam',
      'sai_start',
      'sai_laps',
      'halq',
    };
    final id = validIds.contains(stepId) ? stepId : 'tawaf';
    return 'assets/images/umrah/$id.jpg';
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Image.asset(
        _assetPath,
        fit: BoxFit.cover,
        alignment: Alignment.center,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [Color(0xFF124637), Color(0xFF071D17)],
            ),
          ),
        ),
      ),
    );
  }
}
