import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

extension HkSpacing on num {
  SizedBox get gapH => SizedBox(height: toDouble().h);

  SizedBox get gapW => SizedBox(width: toDouble().w);

  EdgeInsets get padAll => EdgeInsets.all(toDouble().w);
}

class Pad {
  Pad._();

  static EdgeInsets symmetric({double h = 0, double v = 0}) =>
      EdgeInsets.symmetric(horizontal: h.w, vertical: v.h);

  static EdgeInsets only({
    double top = 0,
    double bottom = 0,
    double left = 0,
    double right = 0,
  }) => EdgeInsets.only(top: top.h, bottom: bottom.h, left: left.w, right: right.w);
}
