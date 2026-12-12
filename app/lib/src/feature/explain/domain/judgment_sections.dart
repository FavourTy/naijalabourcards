abstract class JudgmentSections {
  static const maxWords = 1500;
  static const startWords = 300;
  static const reliefWords = 300;
  static const decisionWords = 350;
  static const endingWords = 550;

  static final _relief = RegExp(
    r"(reliefs?\s+(sought|claimed)|claims?\s+(the\s+following|as\s+follows)|"
    r"claimant\s+(seeks|claims|prays)|seeking\s+the\s+following)",
    caseSensitive: false,
  );
  static final _decision = RegExp(
    r"^\s*(court'?s\s+decision|decision\s+of\s+(the\s+)?court|decision|"
    r"resolution\s+of\s+(the\s+)?issues?|determination|court'?s\s+findings|"
    r"issues?\s+for\s+determination|conclusion)\b.*$",
    caseSensitive: false,
    multiLine: true,
  );

  static List<String> _words(String s) => s.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();

  static String _wordsFrom(String text, int startChar, int n) => _words(text.substring(startChar)).take(n).join(' ');

  static String _lastWords(String text, int n) {
    final w = _words(text);
    return w.sublist(w.length > n ? w.length - n : 0).join(' ');
  }

  static String of(String text) {
    final total = _words(text).length;
    if (total <= maxWords) return '[FULL JUDGMENT]\n$text';

    final start = _wordsFrom(text, 0, startWords);
    final rm = _relief.firstMatch(text);
    final reliefs = rm == null ? '' : _wordsFrom(text, rm.start, reliefWords);

    final limit = (text.length * 0.9).floor();
    final lower = text.length * 0.2;
    final heads = _decision.allMatches(text).where((h) => h.start < limit && h.start > lower).toList();
    final decision = heads.isNotEmpty
        ? _wordsFrom(text, heads.first.start, decisionWords)
        : _wordsFrom(text, (text.length * 0.6).floor(), decisionWords);

    final ending = _lastWords(text, endingWords);
    return '[START]\n$start\n\n[RELIEFS]\n${reliefs.isEmpty ? '(not found)' : reliefs}\n\n'
        '[DECISION]\n$decision\n\n[ENDING]\n$ending';
  }

  static String prompt(String judgmentText, {String lang = 'en'}) =>
      'Language: $lang\nWrite the explainer card for this judgment as JSON.\n\n${of(judgmentText).trim()}';
}
