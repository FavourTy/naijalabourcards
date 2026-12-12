import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hakito/src/feature/library/data/model/explainer_card_model.dart';
import 'package:hakito/src/feature/library/domain/entity/explainer_card.dart';
import 'package:hakito/src/feature/library/domain/usecase/cards_usecases.dart';
import 'package:hakito/src/util/constants/app_strings.dart';
import 'package:hakito/src/util/constants/enums.dart';

Map<String, dynamic> _card({
  String outcome = 'claimant_won',
  String? workerSide,
  Object? reasons = const ['a', null, 'b'],
}) => {
  'id': 'nicn_1',
  'suit_number': 'NICN/LA/91/2019',
  'parties': {'claimant': 'Mr A (a driver)', 'defendant': 'B Ltd, a company'},
  'what_they_asked_for': ['Pay him'],
  'outcome': outcome,
  'decision': 'The court agreed. It ordered payment.',
  'amount_awarded': null,
  'reasons': reasons,
  'what_it_means': 'Means something.',
  'source_quotes': {'decision': 'quote', 'amount_awarded': null},
  if (workerSide != null) 'worker_side': workerSide,
};

void main() {
  test('parses a card and drops missing reasons', () {
    final card = ExplainerCardModel.fromJson(_card());
    expect(card.reasons, ['a', 'b']);
    expect(card.amount, isNull);
    expect(card.filedYear, '2019');
    expect(card.division, 'Lagos');
    expect(card.partiesLine, 'Mr A v. B Ltd');
    expect(card.headline, 'The court agreed.');
  });

  test('rejects a card with no decision or an unknown outcome', () {
    expect(() => ExplainerCardModel.fromJson({..._card(), 'decision': ''}), throwsFormatException);
    expect(() => ExplainerCardModel.fromJson(_card(outcome: 'maybe')), throwsFormatException);
  });

  test('the worker label follows the worker, not the claimant', () {
    final employerSued = ExplainerCardModel.fromJson(_card(outcome: 'claimant_lost', workerSide: 'defendant'));
    expect(employerSued.displayOutcome, DisplayOutcome.won);
    expect(employerSued.outcomeLabel, OutcomeStrings.workerWon);

    final noWorker = ExplainerCardModel.fromJson(_card(outcome: 'claimant_partly_won', workerSide: 'none'));
    expect(noWorker.outcomeLabel, OutcomeStrings.claimantPartlyWon);

    final struckOut = ExplainerCardModel.fromJson(_card(outcome: 'case_struck_out'));
    expect(struckOut.displayOutcome, DisplayOutcome.notDecided);
  });

  test('search needs every word, filter matches the shown outcome', () {
    final cards = [ExplainerCardModel.fromJson(_card())];
    expect(filterCards(cards, query: 'driver payment'), isEmpty);
    expect(filterCards(cards, query: 'driver pay'), hasLength(1));
    expect(filterCards(cards, outcome: DisplayOutcome.lost), isEmpty);
  });

  test('every bundled card parses', () {
    final raw = jsonDecode(File('assets/cards/en.json').readAsStringSync()) as List;
    final cards = raw.cast<Map<String, dynamic>>().map(ExplainerCardModel.fromJson).toList();
    expect(cards, hasLength(raw.length));
    expect(cards.map((c) => c.id).toSet(), hasLength(cards.length), reason: 'duplicate ids');
    for (final c in cards) {
      expect(c.outcome, isA<Outcome>());
    }
  });
}
