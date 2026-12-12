import 'package:flutter/material.dart';

import 'package:hakito/src/util/colors/app_colors.dart';

extension HkContext on BuildContext {
  HkColors get hk => Theme.of(this).extension<HkColors>() ?? HkColors.light;

  bool get reduceMotion => MediaQuery.of(this).disableAnimations;

  void showMessage(String message) {
    ScaffoldMessenger.of(this)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
