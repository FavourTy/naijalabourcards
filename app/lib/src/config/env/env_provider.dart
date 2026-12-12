import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'env.dart';

final envProvider = Provider<Env>((ref) {
  throw UnimplementedError('envProvider must be overridden at app startup');
});
