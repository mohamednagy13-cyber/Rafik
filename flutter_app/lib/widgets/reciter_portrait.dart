import 'package:flutter/material.dart';

import '../models/reciter.dart';
import '../theme/app_themes.dart';

/// A reciter's photo in a gold ring, or the first letter of the name where
/// there is no photo with a licence (assets/licenses/reciters.txt).
class ReciterPortrait extends StatelessWidget {
  final Reciter reciter;
  final double size;

  const ReciterPortrait(this.reciter, {super.key, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final photo = reciter.photo;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.045),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: Gilt.gradient,
        ),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: Gilt.cloth,
            image: photo == null
                ? null
                : DecorationImage(
                    image: AssetImage('assets/images/reciters/$photo'),
                    fit: BoxFit.cover,
                  ),
          ),
          child: photo != null
              ? null
              : Text(
                  reciter.initial,
                  textScaler: TextScaler.noScaling,
                  textDirection: TextDirection.rtl,
                  style: AppThemes.heading(
                    Gilt.onClothGold,
                    size * 0.44,
                  ).copyWith(height: 1.1),
                ),
        ),
      ),
    );
  }
}
