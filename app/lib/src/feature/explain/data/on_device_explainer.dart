import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';

import 'package:hakito/src/feature/explain/data/explainer_service.dart';
import 'package:hakito/src/feature/explain/domain/card_schema.dart';
import 'package:hakito/src/feature/explain/domain/judgment_sections.dart';
import 'package:hakito/src/feature/library/data/model/explainer_card_model.dart';
import 'package:hakito/src/feature/library/domain/entity/explainer_card.dart';
import 'package:hakito/src/util/constants/enums.dart';

class OnDeviceExplainerService implements IExplainerService {
  OnDeviceExplainerService();

  static const _maxContext = 4096;
  static const _maxOutput = 1600;

  InferenceModel? _model;

  static double lastSeconds = 0;

  Future<InferenceModel> _load() async {
    final existing = _model;
    if (existing != null) return existing;
    if (!FlutterEdgeAi.hasActiveModel()) throw const ExplainerNotReady();
    final model = await FlutterEdgeAi.getActiveModel(
      maxTokens: _maxContext,
      preferredBackend: PreferredBackend.cpu,
    );
    _model = model;
    return model;
  }

  @override
  Future<ExplainerCard> explain(
    String judgmentText,
    AppLanguage language, {
    required void Function(int stage) onStage,
  }) async {
    final watch = Stopwatch()..start();
    onStage(0);
    final prompt = JudgmentSections.prompt(
      judgmentText,
    );
    final model = await _load();

    final format = ResponseFormat.jsonSchema(kCardSchema);
    final refusal = model.refusalFor(format);
    if (refusal != null) throw refusal;

    onStage(1);
    final session = await model.openSession(
      responseFormat: format,
      maxOutputTokens: _maxOutput,
      topK: 1,
    );
    String raw;
    try {
      await session.addQueryChunk(Message(text: prompt, isUser: true));
      onStage(2);
      raw = await session.getResponse();
    } finally {
      await session.close();
    }

    onStage(3);
    final card = _toCard(raw, judgmentText);
    watch.stop();
    lastSeconds = watch.elapsedMilliseconds / 1000;
    debugPrint(
      'Hakito explainer: ${lastSeconds.toStringAsFixed(1)} s, ${raw.length} chars',
    );
    return card;
  }

  static final _suit = RegExp(
    r'\bNICN?\s*[/.|\-]\s*[A-Z](?:\s?[A-Z]){1,4}\s*[/.|\-]\s*\d+[A-Z]?\s*[/.|\-]\s*\d{2,4}\b',
    caseSensitive: false,
  );

  static String suitNumberOf(String text) {
    final m = _suit.firstMatch(
      text.length > 6000 ? text.substring(0, 6000) : text,
    );
    if (m == null) return '';
    return m
        .group(0)!
        .replaceAll(RegExp(r'\s+'), '')
        .toUpperCase()
        .replaceAll(RegExp(r'[./|\-]+'), '/');
  }

  static final _dated = RegExp(
    r'\b(?:dated|delivered|date)\b[\s\S]{0,80}?\b((?:19|20)\d{2})\b',
    caseSensitive: false,
  );

  static String? judgmentYearOf(String text) => _dated
      .firstMatch(text.length > 3000 ? text.substring(0, 3000) : text)
      ?.group(1);

  ExplainerCard _toCard(String raw, String judgmentText) {
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    if (start < 0 || end <= start)
      throw const FormatException('No card in the model output');
    final map =
        jsonDecode(raw.substring(start, end + 1)) as Map<String, dynamic>;

    map['id'] = 'phone_${DateTime.now().millisecondsSinceEpoch}';
    map['suit_number'] = suitNumberOf(judgmentText);
    map['judgment_year'] = judgmentYearOf(judgmentText);
    map['language'] = 'en';
    map['checked_by_person'] = false;
    map.remove('source_url');
    return ExplainerCardModel.fromJson(map);
  }
}
