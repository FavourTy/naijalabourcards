import 'package:hakito/src/core/result.dart';
import 'package:hakito/src/feature/library/domain/entity/explainer_card.dart';

abstract class ICardsRepository {
  Future<Result<List<ExplainerCard>>> getCards(String languageCode);
}
