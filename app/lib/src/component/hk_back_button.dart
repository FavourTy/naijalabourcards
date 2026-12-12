import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class HkBackButton extends StatelessWidget {
  const HkBackButton({super.key, required this.label, required this.fallback});

  final String label;
  final String fallback;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return TextButton.icon(
      onPressed: () => context.canPop() ? context.pop() : context.go(fallback),
      icon: Icon(Icons.chevron_left_rounded, color: c.brand),
      label: Text(label, style: AppTypography.sans(size: 16, color: c.brand)),
    );
  }
}
