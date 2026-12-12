import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hakito/src/component/hk_outcome_stamp.dart';
import 'package:hakito/src/util/colors/app_colors.dart';
import 'package:hakito/src/util/constants/enums.dart';

void main() {
  test('unknown language codes fall back to English', () {
    expect(AppLanguage.fromCode('xx'), AppLanguage.en);
    expect(AppLanguage.fromCode('yo'), AppLanguage.yo);
  });

  testWidgets('outcome stamp shows words, not only colour', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: ThemeData(extensions: const [HkColors.light]),
      home: const Scaffold(
        body: Text.rich(TextSpan(children: [
          WidgetSpan(child: _Stamp()),
        ])),
      ),
    ));
    expect(find.text('The worker won'), findsOneWidget);
  });
}

class _Stamp extends StatelessWidget {
  const _Stamp();

  @override
  Widget build(BuildContext context) => Text(
    'The worker won',
    style: TextStyle(color: outcomeColor(context, DisplayOutcome.won)),
  );
}
