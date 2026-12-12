import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_edge_ai_litertlm/flutter_edge_ai_litertlm.dart';

import 'package:hakito/src/config/env/env.dart';
import 'package:hakito/src/config/env/env_provider.dart';
import 'package:hakito/src/config/storage/storage_service.dart';

import 'app.dart';

Future<void> bootstrap({
  required Env env,
  List<Override> overrides = const [],
}) async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    Env.ensureConfigured(env);
  } on StateError catch (error) {
    failStartup(error.message);
  }

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  LicenseRegistry.addLicense(() async* {
    for (final (family, file) in const [
      ('Literata', 'OFL-literata.txt'),
      ('Noto Sans', 'OFL-notosans.txt'),
      ('Noto Serif', 'OFL-notoserif.txt'),
    ]) {
      final text = await rootBundle.loadString('assets/fonts/$file');
      yield LicenseEntryWithLineBreaks([family], text);
    }
  });

  if (env.explainerOnDevice) {
    await FlutterEdgeAi.initialize(inferenceEngines: const [LiteRtLmEngine()]);
  }

  final storageService = await StorageService.init();

  runApp(
    ProviderScope(
      overrides: [
        envProvider.overrideWithValue(env),
        storageServiceProvider.overrideWithValue(storageService),
        ...overrides,
      ],
      child: const HakitoApp(),
    ),
  );
}

Never failStartup(String message) {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(_ConfigErrorApp(message));
  throw StateError(message);
}

class _ConfigErrorApp extends StatelessWidget {
  const _ConfigErrorApp(this.message);

  final String message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Environment not configured',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 12),
                SelectableText(message, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
