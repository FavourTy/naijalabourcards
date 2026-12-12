import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hakito/src/core/result.dart';
import 'package:hakito/src/feature/library/data/datasource/cards_local_datasource.dart';
import 'package:hakito/src/feature/library/data/model/explainer_card_model.dart';
import 'package:hakito/src/feature/library/domain/entity/explainer_card.dart';
import 'package:hakito/src/feature/library/domain/repository/i_cards_repository.dart';
import 'package:hakito/src/util/constants/app_strings.dart';

final cardsRepositoryProvider = Provider<ICardsRepository>((ref) {
  return CardsRepositoryImpl(ref.watch(cardsLocalDataSourceProvider));
});

class CardsRepositoryImpl implements ICardsRepository {
  CardsRepositoryImpl(this._local);

  final ICardsLocalDataSource _local;

  @override
  Future<Result<List<ExplainerCard>>> getCards(String languageCode) async {
    late final List<ExplainerCard> english;
    try {
      english = _parse(await _local.loadCards('en'));
    } catch (error, stack) {
      return Failure(LibraryStrings.loadError, error, stack);
    }
    if (languageCode == 'en') return Success(english);

    List<ExplainerCard> translated = const [];
    try {
      translated = _parse(await _local.loadCards(languageCode));
    } catch (_) {}
    final byId = {for (final c in translated) c.id: c};
    return Success([
      for (final c in english) byId[c.id] ?? c.asFallback(),
    ]);
  }

  List<ExplainerCard> _parse(List<Map<String, dynamic>> raw) {
    final cards = <ExplainerCard>[];
    for (final map in raw) {
      try {
        cards.add(ExplainerCardModel.fromJson(map));
      } on FormatException catch (e) {
        debugPrint('Skipped card: ${e.message}');
      }
    }
    return cards;
  }
}
