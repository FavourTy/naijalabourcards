import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hakito/src/config/env/env_provider.dart';
import 'package:hakito/src/feature/explain/data/on_device_explainer.dart';
import 'package:hakito/src/feature/library/domain/entity/explainer_card.dart';
import 'package:hakito/src/feature/library/presentation/controller/library_controller.dart';
import 'package:hakito/src/util/constants/enums.dart';

abstract class IExplainerService {
  Future<ExplainerCard> explain(
    String judgmentText,
    AppLanguage language, {
    required void Function(int stage) onStage,
  });
}

class ExplainerNotReady implements Exception {
  const ExplainerNotReady();
}

final explainerServiceProvider = Provider<IExplainerService>((ref) {
  final env = ref.watch(envProvider);
  if (env.explainerOnDevice) return OnDeviceExplainerService();
  if (env.explainerPreview) return PreviewExplainerService(ref);
  return const NotReadyExplainerService();
});

class NotReadyExplainerService implements IExplainerService {
  const NotReadyExplainerService();

  @override
  Future<ExplainerCard> explain(String t, AppLanguage l, {required void Function(int) onStage}) =>
      Future.error(const ExplainerNotReady());
}

class PreviewExplainerService implements IExplainerService {
  PreviewExplainerService(this._ref);

  final Ref _ref;

  @override
  Future<ExplainerCard> explain(
    String judgmentText,
    AppLanguage language, {
    required void Function(int stage) onStage,
  }) async {
    for (var stage = 0; stage < 4; stage++) {
      onStage(stage);
      await Future<void>.delayed(const Duration(milliseconds: 1400));
    }
    final result = await _ref.read(cardsProvider.future);
    final cards = result.dataOrNull ?? const <ExplainerCard>[];
    if (cards.isEmpty) throw StateError('No cards to preview');
    final text = judgmentText.toUpperCase().replaceAll(' ', '');
    return cards.firstWhere(
      (c) => c.suitNumber.isNotEmpty && text.contains(c.suitNumber.toUpperCase().replaceAll(' ', '')),
      orElse: () => cards.first,
    );
  }
}
