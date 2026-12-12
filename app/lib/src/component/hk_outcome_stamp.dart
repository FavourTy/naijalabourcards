import 'package:flutter/material.dart';

import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/constants/enums.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class HkOutcomeStamp extends StatelessWidget {
  const HkOutcomeStamp({super.key, required this.outcome, required this.label, this.compact = false});

  final DisplayOutcome outcome;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final color = outcomeColor(context, outcome);
    final icon = switch (outcome) {
      DisplayOutcome.won => Icons.check_circle_outline_rounded,
      DisplayOutcome.partly => Icons.contrast,
      DisplayOutcome.lost => Icons.cancel_outlined,
      DisplayOutcome.notDecided => Icons.remove_circle_outline_rounded,
    };
    if (compact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 7, height: 7, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 6),
          Text(label, style: AppTypography.sans(size: 12, weight: FontWeight.w500, color: color)),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 7),
        Text(label, style: AppTypography.sans(size: 13, weight: FontWeight.w500, color: color)),
      ],
    );
  }
}

Color outcomeColor(BuildContext context, DisplayOutcome outcome) {
  final c = context.hk;
  return switch (outcome) {
    DisplayOutcome.won => c.won,
    DisplayOutcome.partly => c.partly,
    DisplayOutcome.lost => c.lost,
    DisplayOutcome.notDecided => c.notDecided,
  };
}
