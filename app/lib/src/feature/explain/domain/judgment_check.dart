enum JudgmentProblem { empty, tooShort, notNicn }

class JudgmentCheck {
  const JudgmentCheck({required this.words, this.problem, this.looksLikeRuling = false});

  final int words;

  final JudgmentProblem? problem;

  final bool looksLikeRuling;

  bool get ok => problem == null;

  static const minWords = 300;

  static final _court = RegExp(r'NATIONAL\s+INDUSTRIAL\s+COURT', caseSensitive: false);
  static final _suit = RegExp(r'\bNICN?\s*[/.|\-]\s*[A-Z]{2,5}\s*[/.|\-]', caseSensitive: false);
  static final _ruling = RegExp(r'\bRULING\b');
  static final _judgment = RegExp(r'\bJUDG(E)?MENT\b', caseSensitive: false);

  static JudgmentCheck of(String text) {
    final trimmed = text.trim();
    final words = trimmed.isEmpty ? 0 : trimmed.split(RegExp(r'\s+')).length;
    if (words == 0) return const JudgmentCheck(words: 0, problem: JudgmentProblem.empty);
    if (words < minWords) return JudgmentCheck(words: words, problem: JudgmentProblem.tooShort);
    final head = trimmed.length > 4000 ? trimmed.substring(0, 4000) : trimmed;
    if (!_court.hasMatch(head) && !_suit.hasMatch(head)) {
      return JudgmentCheck(words: words, problem: JudgmentProblem.notNicn);
    }
    final ruling = _ruling.hasMatch(head) && !_judgment.hasMatch(head);
    return JudgmentCheck(words: words, looksLikeRuling: ruling);
  }
}
