import 'package:hakito/src/util/constants/app_strings.dart';
import 'package:hakito/src/util/constants/enums.dart';

enum Outcome {
  claimantWon('claimant_won'),
  claimantPartlyWon('claimant_partly_won'),
  claimantLost('claimant_lost'),
  caseStruckOut('case_struck_out'),
  objectionUpheld('objection_upheld'),
  other('other');

  const Outcome(this.code);
  final String code;

  static Outcome? parse(Object? code) {
    for (final o in Outcome.values) {
      if (o.code == code) return o;
    }
    return null;
  }
}

enum WorkerSide {
  claimant,
  defendant,
  none;

  static WorkerSide parse(Object? value) => switch (value) {
    'defendant' => WorkerSide.defendant,
    'none' => WorkerSide.none,
    _ => WorkerSide.claimant,
  };
}

class ExplainerCard {
  const ExplainerCard({
    required this.id,
    required this.suitNumber,
    required this.language,
    required this.claimant,
    required this.defendant,
    required this.askedFor,
    required this.outcome,
    required this.decision,
    required this.amount,
    required this.reasons,
    required this.whatItMeans,
    required this.quoteDecision,
    required this.quoteAmount,
    required this.sourceUrl,
    required this.workerSide,
    required this.checkedByPerson,
    this.judgmentYear,
    this.isLanguageFallback = false,
  });

  final String id;
  final String suitNumber;
  final String language;
  final String claimant;
  final String defendant;
  final List<String> askedFor;
  final Outcome outcome;
  final String decision;
  final String? amount;
  final List<String> reasons;
  final String whatItMeans;
  final String? quoteDecision;
  final String? quoteAmount;
  final String? sourceUrl;
  final WorkerSide workerSide;
  final bool checkedByPerson;

  final String? judgmentYear;

  final bool isLanguageFallback;

  ExplainerCard asFallback() => ExplainerCard(
    id: id,
    suitNumber: suitNumber,
    language: language,
    claimant: claimant,
    defendant: defendant,
    askedFor: askedFor,
    outcome: outcome,
    decision: decision,
    amount: amount,
    reasons: reasons,
    whatItMeans: whatItMeans,
    quoteDecision: quoteDecision,
    quoteAmount: quoteAmount,
    sourceUrl: sourceUrl,
    workerSide: workerSide,
    checkedByPerson: checkedByPerson,
    judgmentYear: judgmentYear,
    isLanguageFallback: true,
  );

  List<String> get _suitParts =>
      suitNumber.split(RegExp(r'[/|]')).map((s) => s.trim()).toList();

  String get filedYear {
    final last = _suitParts.isEmpty ? '' : _suitParts.last;
    return RegExp(r'^\d{4}$').hasMatch(last) ? last : '';
  }

  String get year => judgmentYear ?? filedYear;

  String get division {
    if (_suitParts.length < 2) return '';
    final code = _suitParts[1].toUpperCase();
    return _divisions[code] ?? code;
  }

  static const _divisions = {
    'LA': 'Lagos', 'ABJ': 'Abuja', 'KN': 'Kano', 'IB': 'Ibadan', 'AK': 'Akure',
    'CA': 'Calabar', 'JOS': 'Jos', 'IL': 'Ilorin', 'UY': 'Uyo', 'OS': 'Osogbo',
    'MAID': 'Maiduguri', 'GMB': 'Gombe', 'EN': 'Enugu', 'PHC': 'Port Harcourt',
  };

  String get partiesLine => '${_short(claimant)} v. ${_short(defendant)}';

  static String _short(String party) {
    final cut = party.split('(').first.split(',').first.trim();
    return cut.length > 40 ? '${cut.substring(0, 38)}…' : cut;
  }

  String get headline {
    final m = RegExp(r'^(.+?[.!?])(\s|$)').firstMatch(decision);
    return (m?.group(1) ?? decision).trim();
  }

  DisplayOutcome get displayOutcome {
    final notDecided =
        outcome == Outcome.caseStruckOut || outcome == Outcome.objectionUpheld || outcome == Outcome.other;
    if (notDecided) return DisplayOutcome.notDecided;
    final flip = workerSide == WorkerSide.defendant;
    return switch (outcome) {
      Outcome.claimantWon => flip ? DisplayOutcome.lost : DisplayOutcome.won,
      Outcome.claimantLost => flip ? DisplayOutcome.won : DisplayOutcome.lost,
      _ => DisplayOutcome.partly,
    };
  }

  String get outcomeLabel {
    final d = displayOutcome;
    if (d == DisplayOutcome.notDecided) return OutcomeStrings.notDecided;
    if (workerSide == WorkerSide.none) {
      return switch (d) {
        DisplayOutcome.won => OutcomeStrings.claimantWon,
        DisplayOutcome.lost => OutcomeStrings.claimantLost,
        _ => OutcomeStrings.claimantPartlyWon,
      };
    }
    return switch (d) {
      DisplayOutcome.won => OutcomeStrings.workerWon,
      DisplayOutcome.lost => OutcomeStrings.workerLost,
      _ => OutcomeStrings.workerPartlyWon,
    };
  }

  String get searchText => [
    suitNumber, claimant, defendant, decision, whatItMeans, division, filedYear, judgmentYear ?? '',
    ...askedFor, ...reasons,
  ].join(' ').toLowerCase();
}
