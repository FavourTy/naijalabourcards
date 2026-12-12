abstract class Env {
  const Env();

  String get name;

  static const String definedFlavor = String.fromEnvironment('FLAVOR');

  static const requiredKeys = ['FLAVOR', 'ENABLE_LOGGING'];

  static void ensureConfigured(Env env) {
    if (definedFlavor.isEmpty) {
      throw StateError(
        'No environment config was passed. Run with '
        '--dart-define-from-file=config/${env.name}.json',
      );
    }
    if (definedFlavor != env.name) {
      throw StateError(
        'Config FLAVOR "$definedFlavor" does not match the "${env.name}" '
        'entry point. Pass config/${env.name}.json.',
      );
    }
    final missing = [
      for (final key in requiredKeys)
        if (_Defines.raw(key).isEmpty) key,
    ];
    if (missing.isNotEmpty) {
      throw StateError(
        'config/${env.name}.json is missing: ${missing.join(', ')}',
      );
    }
  }

  bool get enableLogging => _Defines.raw('ENABLE_LOGGING') == 'true';

  String get modelUrl => _Defines.raw('MODEL_URL');

  bool get explainerPreview => isDev && _Defines.raw('EXPLAINER_PREVIEW') == 'true';

  bool get explainerOnDevice => _Defines.raw('EXPLAINER_ON_DEVICE') == 'true' || modelUrl.isNotEmpty;

  bool get explainerAvailable => explainerOnDevice || modelUrl.isNotEmpty || explainerPreview;

  bool get isDev => name == 'dev';
  bool get isProd => name == 'prod';
}

class _Defines {
  static String raw(String key) => switch (key) {
    'FLAVOR' => const String.fromEnvironment('FLAVOR'),
    'ENABLE_LOGGING' => const String.fromEnvironment('ENABLE_LOGGING'),
    'MODEL_URL' => const String.fromEnvironment('MODEL_URL'),
    'EXPLAINER_PREVIEW' => const String.fromEnvironment('EXPLAINER_PREVIEW'),
    'EXPLAINER_ON_DEVICE' => const String.fromEnvironment('EXPLAINER_ON_DEVICE'),
    _ => '',
  };
}
