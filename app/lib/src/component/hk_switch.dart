import 'package:flutter/cupertino.dart';

import 'package:hakito/src/util/extensions/context_extensions.dart';

class HkSwitch extends StatelessWidget {
  const HkSwitch({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) =>
      CupertinoSwitch(value: value, onChanged: onChanged, activeTrackColor: context.hk.won);
}
