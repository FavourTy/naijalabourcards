import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class ICardsLocalDataSource {
  Future<List<Map<String, dynamic>>> loadCards(String languageCode);
}

final cardsLocalDataSourceProvider = Provider<ICardsLocalDataSource>(
  (ref) => CardsLocalDataSourceImpl(rootBundle),
);

class CardsLocalDataSourceImpl implements ICardsLocalDataSource {
  CardsLocalDataSourceImpl(this._bundle);

  final AssetBundle _bundle;

  @override
  Future<List<Map<String, dynamic>>> loadCards(String languageCode) async {
    final raw = await _bundle.loadString('assets/cards/$languageCode.json');
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Card file must be a JSON list');
    }
    return decoded.whereType<Map<String, dynamic>>().toList();
  }
}
