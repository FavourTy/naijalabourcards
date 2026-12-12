import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class CardField extends StatelessWidget {
  const CardField({super.key, required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84.w,
            child: Text(label, style: AppTypography.sans(size: 12, color: c.inkMuted, height: 1.5)),
          ),
          SizedBox(width: 12.w),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class CardText extends StatelessWidget {
  const CardText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: AppTypography.sans(size: 15, height: 1.5, color: context.hk.ink));
}

class NumberedList extends StatelessWidget {
  const NumberedList({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < items.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: 8.h),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 18.w,
                  child: Text('${i + 1}', style: AppTypography.serif(size: 15, color: c.accent, weight: FontWeight.w400)),
                ),
                Expanded(child: CardText(items[i])),
              ],
            ),
          ),
      ],
    );
  }
}
