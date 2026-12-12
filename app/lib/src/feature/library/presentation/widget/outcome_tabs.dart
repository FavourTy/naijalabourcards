import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/constants/app_strings.dart';
import 'package:hakito/src/util/constants/enums.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class OutcomeTabs extends StatelessWidget {
  const OutcomeTabs({super.key, required this.selected, required this.onChanged});

  final DisplayOutcome? selected;
  final ValueChanged<DisplayOutcome?> onChanged;

  static const _tabs = <(DisplayOutcome?, String)>[
    (null, LibraryStrings.filterAll),
    (DisplayOutcome.won, LibraryStrings.filterWon),
    (DisplayOutcome.partly, LibraryStrings.filterPartly),
    (DisplayOutcome.lost, LibraryStrings.filterLost),
    (DisplayOutcome.notDecided, LibraryStrings.filterNotDecided),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final (value, label) in _tabs)
              Semantics(
                selected: value == selected,
                button: true,
                child: InkWell(
                  onTap: () => onChanged(value),
                  child: Container(
                    margin: EdgeInsets.only(right: 18.w),
                    padding: EdgeInsets.only(top: 8.h, bottom: 10.h),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: value == selected ? c.accent : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Text(
                      label,
                      style: AppTypography.sans(
                        size: 14,
                        weight: value == selected ? FontWeight.w500 : FontWeight.w400,
                        color: value == selected ? c.ink : c.inkMuted,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
