import 'package:flutter/material.dart';

import '../theme.dart';

/// The app mark: the friendly green bird mascot.
class SanketLogo extends StatelessWidget {
  const SanketLogo({super.key, this.size = 64, this.showWordmark = false});

  final double size;
  final bool showWordmark;

  @override
  Widget build(BuildContext context) {
    final mark = Semantics(
      label: 'Shebar janala',
      image: true,
      child: Image.asset(
        'assets/sanket_companion.png',
        width: size,
        height: size,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
      ),
    );
    if (!showWordmark) return mark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(height: size * .12),
        Text(
          'Shebar janala',
          style: TextStyle(
            color: SanketColors.primaryDeep,
            fontSize: size * .6,
            fontWeight: FontWeight.w900,
            height: 1,
          ),
        ),
      ],
    );
  }
}
