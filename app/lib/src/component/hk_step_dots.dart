import 'package:flutter/material.dart';

import 'package:hakito/src/util/extensions/context_extensions.dart';

class HkStepDots extends StatelessWidget {
  const HkStepDots({super.key, required this.step, this.count = 3});

  final int step;
  final int count;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return Semantics(
      label: 'Step ${step + 1} of $count',
      child: Row(
        children: [
          for (var i = 0; i < count; i++) ...[
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: i == step ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: i == step ? c.brand : c.line,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            if (i < count - 1) const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }
}
