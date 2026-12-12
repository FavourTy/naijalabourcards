import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hakito/src/config/env/env_provider.dart';
import 'package:hakito/src/feature/explain/domain/judgment_check.dart';

class ExplainState {
  const ExplainState({this.text = '', this.check, this.showErrors = false});

  final String text;
  final JudgmentCheck? check;

  final bool showErrors;

  JudgmentCheck get current => check ?? JudgmentCheck.of(text);
}

final explainerAvailableProvider = Provider<bool>((ref) => ref.watch(envProvider).explainerAvailable);

final explainControllerProvider =
    NotifierProvider<ExplainController, ExplainState>(ExplainController.new);

class ExplainController extends Notifier<ExplainState> {
  @override
  ExplainState build() => const ExplainState();

  void setText(String text) => state = ExplainState(text: text, check: JudgmentCheck.of(text));

  void clear() => state = const ExplainState();

  bool submit() {
    final check = JudgmentCheck.of(state.text);
    state = ExplainState(text: state.text, check: check, showErrors: true);
    return check.ok;
  }
}
