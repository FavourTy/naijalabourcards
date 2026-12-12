import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hakito/src/core/result.dart';
import 'package:hakito/src/feature/library/domain/entity/explainer_card.dart';
import 'package:hakito/src/feature/library/domain/usecase/cards_usecases.dart';
import 'package:hakito/src/feature/settings/presentation/controller/settings_controller.dart';
import 'package:hakito/src/util/constants/enums.dart';

final cardsProvider = FutureProvider<Result<List<ExplainerCard>>>((ref) {
  final language = ref.watch(settingsControllerProvider.select((s) => s.language));
  return ref.read(getCardsUseCaseProvider).call(language.code);
});

final cardByIdProvider = Provider.family<AsyncValue<ExplainerCard?>, String>((ref, id) {
  return ref.watch(cardsProvider).whenData<ExplainerCard?>((result) {
    final cards = result.dataOrNull ?? const <ExplainerCard>[];
    for (final c in cards) {
      if (c.id == id) return c;
    }
    return null;
  });
});

class LibraryFilter {
  const LibraryFilter({this.query = '', this.outcome});

  final String query;
  final DisplayOutcome? outcome;
}

final libraryFilterProvider =
    NotifierProvider<LibraryFilterController, LibraryFilter>(LibraryFilterController.new);

class LibraryFilterController extends Notifier<LibraryFilter> {
  @override
  LibraryFilter build() => const LibraryFilter();

  void setQuery(String query) => state = LibraryFilter(query: query, outcome: state.outcome);
  void setOutcome(DisplayOutcome? outcome) => state = LibraryFilter(query: state.query, outcome: outcome);
  void clear() => state = const LibraryFilter();
}
