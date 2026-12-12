import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hakito/src/config/env/env_provider.dart';
import 'package:hakito/src/feature/explain/data/explainer_service.dart';
import 'package:hakito/src/feature/explain/domain/card_verification.dart';
import 'package:hakito/src/feature/library/domain/entity/explainer_card.dart';
import 'package:hakito/src/feature/settings/presentation/controller/settings_controller.dart';

enum RunPhase { idle, running, done, failed, cancelled }

class ExplainRunState {
  const ExplainRunState({
    this.phase = RunPhase.idle,
    this.stage = 0,
    this.card,
    this.flags = const [],
    this.source = '',
    this.isPreview = false,
  });

  final RunPhase phase;

  final int stage;
  final ExplainerCard? card;
  final List<CheckFlag> flags;
  final String source;
  final bool isPreview;

  double get progress => switch (phase) {
    RunPhase.done => 1.0,
    _ => (stage + 0.5) / 4,
  };
}

final explainRunControllerProvider =
    NotifierProvider<ExplainRunController, ExplainRunState>(
      ExplainRunController.new,
    );

class ExplainRunController extends Notifier<ExplainRunState> {
  int _runId = 0;

  @override
  ExplainRunState build() => const ExplainRunState();

  Future<void> start(String judgmentText) async {
    final id = ++_runId;
    final preview = ref.read(envProvider).explainerPreview;
    state = ExplainRunState(
      phase: RunPhase.running,
      source: judgmentText,
      isPreview: preview,
    );
    try {
      final card = await ref
          .read(explainerServiceProvider)
          .explain(
            judgmentText,
            ref.read(settingsControllerProvider).language,
            onStage: (stage) {
              if (id == _runId && state.phase == RunPhase.running) {
                state = ExplainRunState(
                  phase: RunPhase.running,
                  stage: stage,
                  source: judgmentText,
                  isPreview: preview,
                );
              }
            },
          );
      if (id != _runId) return;
      state = ExplainRunState(
        phase: RunPhase.done,
        stage: 3,
        card: card,
        flags: verifyCard(card, judgmentText),
        source: judgmentText,
        isPreview: preview,
      );
    } catch (error, stack) {
      debugPrint(
        'Explain failed (judgment ${judgmentText.length} chars): $error\n$stack',
      );
      if (id != _runId) return;
      state = ExplainRunState(
        phase: RunPhase.failed,
        source: judgmentText,
        isPreview: preview,
      );
    }
  }

  void cancel() {
    _runId++;
    state = const ExplainRunState(phase: RunPhase.cancelled);
  }
}
