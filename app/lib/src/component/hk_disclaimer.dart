import 'package:flutter/material.dart';

import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/constants/app_strings.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class HkDisclaimer extends StatelessWidget {
  const HkDisclaimer({super.key, this.text = CommonStrings.notLegalAdvice});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: AppTypography.sans(size: 13, color: c.accent))),
      ],
    );
  }
}
