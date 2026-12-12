import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:hakito/src/component/hk_outcome_stamp.dart';
import 'package:hakito/src/feature/library/domain/entity/explainer_card.dart';
import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class CardListTile extends StatelessWidget {
  const CardListTile({super.key, required this.card, required this.onTap});

  final ExplainerCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 58.w,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(card.year, style: AppTypography.serif(size: 19, weight: FontWeight.w400, color: c.ink)),
                  SizedBox(height: 2.h),
                  Text(card.division, style: AppTypography.sans(size: 11, color: c.inkMuted)),
                ],
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HkOutcomeStamp(outcome: card.displayOutcome, label: card.outcomeLabel, compact: true),
                  SizedBox(height: 5.h),
                  Text(card.headline, style: AppTypography.serif(size: 17, height: 1.35, color: c.ink)),
                  SizedBox(height: 5.h),
                  Text(card.partiesLine, style: AppTypography.sans(size: 13, color: c.inkMuted)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
