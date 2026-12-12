import 'package:flutter_test/flutter_test.dart';
import 'package:hakito/src/feature/explain/domain/card_verification.dart';
import 'package:hakito/src/feature/library/data/model/explainer_card_model.dart';

void main() {
  final card = ExplainerCardModel.fromJson({
    'id': 'nicn_1',
    'suit_number': 'NICN/LA/1/2020',
    'parties': {'claimant': 'A', 'defendant': 'B'},
    'outcome': 'claimant_won',
    'decision': 'The worker won.',
    'amount_awarded': 'N2,000,000 damages',
    'reasons': ['one', 'two', 'three'],
    'source_quotes': {'decision': 'The claim succeeds.'},
  });

  test('an amount and quote found in the text raise no flags', () {
    const text = 'The claim succeeds. The defendant shall pay N2,000,000.00 as damages within 30 days.';
    expect(verifyCard(card, text), isEmpty);
  });

  test('an amount not in the text is flagged', () {
    const text = 'The claim succeeds. The defendant shall pay N500,000 as damages.';
    final flags = verifyCard(card, text);
    expect(flags.map((f) => f.issue), contains(CheckIssue.amountNotFound));
  });

  test('a quote that is not word for word is flagged', () {
    const text = 'The claim partly succeeds. N2,000,000 is awarded.';
    expect(verifyCard(card, text).map((f) => f.issue), contains(CheckIssue.quoteNotFound));
  });

  test('a figure in another field that is not in the text is flagged', () {
    final shrunk = ExplainerCardModel.fromJson({
      'id': 'nicn_2',
      'suit_number': 'NICN/PHC/62/2023',
      'parties': {'claimant': 'A', 'defendant': 'B'},
      'outcome': 'claimant_partly_won',
      'decision': 'The worker partly won.',
      'what_they_asked_for': ['Pay N500,000 for the loss of his fingers'],
      'reasons': ['one', 'two', 'three'],
    });
    const text = 'The sum N500, 000,000.00 (Five Hundred Million Naira) only representing compensation.';
    final flags = verifyCard(shrunk, text);
    expect(flags.map((f) => f.issue), contains(CheckIssue.figureNotFound));
    expect(flags.first.detail, '500,000');
  });

  test('numbers split by stray spaces in the judgment still match', () {
    final ok = ExplainerCardModel.fromJson({
      'id': 'nicn_3',
      'suit_number': 'NICN/PHC/62/2023',
      'parties': {'claimant': 'A', 'defendant': 'B'},
      'outcome': 'claimant_partly_won',
      'decision': 'He was awarded N11,010,000.00.',
      'amount_awarded': 'N11,010,000.00',
      'what_they_asked_for': ['N500,000,000 compensation', 'N30,000 a month'],
      'reasons': ['one', 'two', 'three'],
    });
    const text = 'The sum N500, 000,000.00 and N30, 000.00 a month. Total compensation of N11,010,000.00.';
    expect(verifyCard(ok, text), isEmpty);
  });
}
