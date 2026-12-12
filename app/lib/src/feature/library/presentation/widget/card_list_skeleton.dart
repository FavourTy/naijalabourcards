import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:hakito/src/util/extensions/context_extensions.dart';

class CardListSkeleton extends StatefulWidget {
  const CardListSkeleton({super.key, this.rows = 4});

  final int rows;

  @override
  State<CardListSkeleton> createState() => _CardListSkeletonState();
}

class _CardListSkeletonState extends State<CardListSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _shine =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);

  @override
  void dispose() {
    _shine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    Widget bar(double w, double h) => Container(
      width: w,
      height: h,
      decoration: BoxDecoration(color: c.line, borderRadius: BorderRadius.circular(h / 2)),
    );
    return Semantics(
      label: 'Loading',
      child: FadeTransition(
        opacity: Tween(begin: 0.45, end: 1.0).animate(_shine),
        child: Column(
          children: [
            for (var i = 0; i < widget.rows; i++)
              Container(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.line))),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 58.w, child: Align(alignment: Alignment.topLeft, child: bar(40.w, 16))),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          bar(80.w, 10),
                          SizedBox(height: 10.h),
                          bar(double.infinity, 14),
                          SizedBox(height: 6.h),
                          bar(200.w, 14),
                          SizedBox(height: 10.h),
                          bar(140.w, 10),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
