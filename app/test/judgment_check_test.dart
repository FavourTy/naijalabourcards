import 'package:flutter_test/flutter_test.dart';
import 'package:hakito/src/feature/explain/domain/judgment_check.dart';

String _words(int n) => List.filled(n, 'word').join(' ');

void main() {
  test('empty and short text are blocked', () {
    expect(JudgmentCheck.of('   ').problem, JudgmentProblem.empty);
    expect(JudgmentCheck.of(_words(50)).problem, JudgmentProblem.tooShort);
  });

  test('text from another court is blocked', () {
    final text = 'IN THE COURT OF APPEAL\n${_words(400)}';
    expect(JudgmentCheck.of(text).problem, JudgmentProblem.notNicn);
  });

  test('an NICN judgment passes, a ruling only warns', () {
    final judgment = 'IN THE NATIONAL INDUSTRIAL COURT OF NIGERIA\nJUDGMENT\n${_words(400)}';
    expect(JudgmentCheck.of(judgment).ok, isTrue);
    expect(JudgmentCheck.of(judgment).looksLikeRuling, isFalse);

    final ruling = 'IN THE NATIONAL INDUSTRIAL COURT OF NIGERIA\nRULING\n${_words(400)}';
    expect(JudgmentCheck.of(ruling).ok, isTrue);
    expect(JudgmentCheck.of(ruling).looksLikeRuling, isTrue);
  });

  test('suit numbers written with bars still count', () {
    final text = 'SUIT NO: NICN|CA|12|2024\nJUDGMENT\n${_words(400)}';
    expect(JudgmentCheck.of(text).ok, isTrue);
  });
}
