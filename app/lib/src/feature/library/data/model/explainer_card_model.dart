import 'package:hakito/src/feature/library/domain/entity/explainer_card.dart';

abstract class ExplainerCardModel {
  static ExplainerCard fromJson(Map<String, dynamic> json) {
    final outcome = Outcome.parse(json['outcome']);
    final decision = _text(json['decision']);
    final id = _text(json['id']);
    if (id.isEmpty || decision.isEmpty || outcome == null) {
      throw FormatException('Card ${id.isEmpty ? '(no id)' : id} is missing its id, decision or outcome');
    }
    final parties = json['parties'] is Map ? json['parties'] as Map : const {};
    final quotes = json['source_quotes'] is Map ? json['source_quotes'] as Map : const {};
    return ExplainerCard(
      id: id,
      suitNumber: _text(json['suit_number']),
      language: _text(json['language']).isEmpty ? 'en' : _text(json['language']),
      claimant: _text(parties['claimant']),
      defendant: _text(parties['defendant']),
      askedFor: _list(json['what_they_asked_for']),
      outcome: outcome,
      decision: decision,
      amount: _nullable(json['amount_awarded']),
      reasons: _list(json['reasons']),
      whatItMeans: _text(json['what_it_means']),
      quoteDecision: _nullable(quotes['decision']),
      quoteAmount: _nullable(quotes['amount_awarded']),
      sourceUrl: _nullable(json['source_url']),
      workerSide: WorkerSide.parse(json['worker_side']),
      checkedByPerson: json['checked_by_person'] == true,
      judgmentYear: _nullable(json['judgment_year']),
    );
  }

  static String _text(Object? v) => v is String ? v.trim() : '';

  static String? _nullable(Object? v) {
    final t = _text(v);
    return t.isEmpty ? null : t;
  }

  static List<String> _list(Object? v) => v is List
      ? v.whereType<String>().map((s) => s.trim()).where((s) => s.isNotEmpty).toList()
      : const [];
}
