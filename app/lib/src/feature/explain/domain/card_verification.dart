import 'package:hakito/src/feature/library/domain/entity/explainer_card.dart';

enum CheckIssue { amountNotFound, figureNotFound, quoteNotFound, missingReasons }

class CheckFlag {
  const CheckFlag(this.issue, [this.detail = '']);

  final CheckIssue issue;
  final String detail;
}

List<CheckFlag> verifyCard(ExplainerCard card, String source) {
  final flags = <CheckFlag>[];
  final sourceNumbers = _moneyNumbers(source);

  final amount = card.amount;
  if (amount != null && _moneyNumbers(amount).difference(sourceNumbers).isNotEmpty) {
    flags.add(CheckFlag(CheckIssue.amountNotFound, amount));
  }

  final seen = <String>{};
  for (final text in [...card.askedFor, card.decision, ...card.reasons, card.whatItMeans]) {
    for (final m in _moneyPattern.allMatches(_joinSplitNumbers(text))) {
      final key = _key(m.group(0)!);
      if (key == null || sourceNumbers.contains(key) || !seen.add(key)) continue;
      flags.add(CheckFlag(CheckIssue.figureNotFound, m.group(0)!.trim()));
    }
  }

  final normSource = _norm(source);
  for (final quote in [card.quoteDecision, card.quoteAmount].whereType<String>()) {
    final head = _norm(quote);
    final probe = head.length > 80 ? head.substring(0, 80) : head;
    if (probe.isNotEmpty && !normSource.contains(probe)) {
      flags.add(const CheckFlag(CheckIssue.quoteNotFound));
      break;
    }
  }
  if (card.reasons.length < 3) flags.add(const CheckFlag(CheckIssue.missingReasons));
  return flags;
}

String _norm(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[‘’]'), "'")
    .replaceAll(RegExp('[“”]'), '"')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();

final _moneyPattern = RegExp(r'\d[\d,]*(?:\.\d+)?');

String _joinSplitNumbers(String s) =>
    s.replaceAllMapped(RegExp(r'(?<=\d)\s*([,.])\s+(?=\d)'), (m) => m.group(1)!);

String? _key(String raw) {
  final n = raw.replaceAll(',', '').replaceFirst(RegExp(r'[.,]+$'), '');
  if ((double.tryParse(n) ?? 0) < 1000) return null;
  return n.contains('.') ? n.replaceFirst(RegExp(r'\.?0+$'), '') : n;
}

Set<String> _moneyNumbers(String s) =>
    _moneyPattern.allMatches(_joinSplitNumbers(s)).map((m) => _key(m.group(0)!)).whereType<String>().toSet();
