import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hakito/src/feature/explain/domain/card_schema.dart';

void main() {
  test('card schema is accepted by the on-device engine', () {
    expect(() => ResponseFormat.jsonSchema(kCardSchema), returnsNormally);
  });
}
