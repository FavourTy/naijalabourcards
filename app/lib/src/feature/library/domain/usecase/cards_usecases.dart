import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hakito/src/core/result.dart';
import 'package:hakito/src/feature/library/data/repository/cards_repository_impl.dart';
import 'package:hakito/src/feature/library/domain/entity/explainer_card.dart';
import 'package:hakito/src/feature/library/domain/repository/i_cards_repository.dart';
import 'package:hakito/src/util/constants/enums.dart';

final getCardsUseCaseProvider = Provider<GetCardsUseCase>((ref) {
  return GetCardsUseCase(ref.watch(cardsRepositoryProvider));
});

class GetCardsUseCase {
  GetCardsUseCase(this._repo);

  final ICardsRepository _repo;

  Future<Result<List<ExplainerCard>>> call(String languageCode) => _repo.getCards(languageCode);
}

List<ExplainerCard> filterCards(
  List<ExplainerCard> cards, {
  String query = '',
  DisplayOutcome? outcome,
}) {
  final words = query.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  return cards.where((c) {
    if (outcome != null && c.displayOutcome != outcome) return false;
    final text = c.searchText;
    return words.every(text.contains);
  }).toList();
}
