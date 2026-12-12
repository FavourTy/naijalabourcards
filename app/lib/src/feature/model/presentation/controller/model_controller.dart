import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_edge_ai/flutter_edge_ai.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:hakito/src/config/env/env_provider.dart';
import 'package:hakito/src/config/storage/storage_service.dart';
import 'package:hakito/src/feature/model/domain/model_state.dart';

final modelControllerProvider = NotifierProvider<ModelController, ModelState>(
  ModelController.new,
);

class ModelController extends Notifier<ModelState> {
  Timer? _timer;
  bool _picking = false;

  @override
  ModelState build() {
    ref.onDispose(() => _timer?.cancel());
    final env = ref.watch(envProvider);
    if (!env.explainerAvailable)
      return const ModelState(phase: ModelPhase.unavailable);
    final installed = ref.read(storageServiceProvider).isExplainerInstalled();
    return ModelState(
      phase: installed ? ModelPhase.installed : ModelPhase.notInstalled,
      progress: installed ? 1 : 0,
      isPreview: env.explainerPreview,
    );
  }

  void start() {
    if (state.phase == ModelPhase.unavailable ||
        state.isInstalled ||
        state.isBusy)
      return;
    final env = ref.read(envProvider);
    if (env.modelUrl.isNotEmpty) {
      _installFromNetwork(env.modelUrl);
      return;
    }
    if (env.explainerOnDevice) {
      _installFromPhone();
      return;
    }
    state = state.copyWith(phase: ModelPhase.downloading, clearFailure: true);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 120), (_) => _tick());
  }

  Future<void> _installFromNetwork(String url) async {
    state = state.copyWith(
      phase: ModelPhase.downloading,
      progress: 0,
      clearFailure: true,
    );
    try {
      await FlutterEdgeAi.installModel(
            modelType: ModelType.gemmaIt,
            fileType: ModelFileType.litertlm,
          )
          .fromNetwork(url)
          .withProgress(
            (p) => state = state.copyWith(
              progress: (p / 100).clamp(0, 1).toDouble(),
            ),
          )
          .install();
      await ref.read(storageServiceProvider).setExplainerInstalled(true);
      state = state.copyWith(phase: ModelPhase.installed, progress: 1);
    } catch (e) {
      debugPrint('Model download failed: $e');
      fail(ModelFailure.offline);
    }
  }

  Future<void> _installFromPhone() async {
    if (_picking) return;
    _picking = true;
    state = state.copyWith(
      preparing: true,
    );
    String? path;
    try {
      path = (await FilePicker.pickFile())?.path;
    } catch (e) {
      debugPrint('File picker failed: $e');
      state = state.copyWith();
      return;
    } finally {
      _picking = false;
    }
    if (path == null) {
      state = state.copyWith();
      return;
    }
    if (!path.toLowerCase().endsWith('.litertlm')) {
      fail(ModelFailure.stopped);
      return;
    }
    state = state.copyWith(
      phase: ModelPhase.downloading,
      progress: 0,
      clearFailure: true,
    );
    try {
      await FlutterEdgeAi.installModel(
            modelType: ModelType.gemmaIt,
            fileType: ModelFileType.litertlm,
          )
          .fromFile(path)
          .withProgress(
            (p) => state = state.copyWith(
              progress: (p / 100).clamp(0, 1).toDouble(),
            ),
          )
          .install();
      await ref.read(storageServiceProvider).setExplainerInstalled(true);
      state = state.copyWith(phase: ModelPhase.installed, progress: 1);
    } catch (e) {
      debugPrint('Model install failed: $e');
      fail(ModelFailure.stopped);
    }
  }

  void _tick() {
    final next = state.progress + 0.01;
    if (next >= 1) {
      _timer?.cancel();
      state = state.copyWith(phase: ModelPhase.installed, progress: 1);
      ref.read(storageServiceProvider).setExplainerInstalled(true);
      return;
    }
    state = state.copyWith(progress: next);
  }

  void pause() {
    if (!state.isBusy) return;
    _timer?.cancel();
    state = state.copyWith(phase: ModelPhase.paused);
  }

  void cancel() {
    _timer?.cancel();
    if (state.phase == ModelPhase.unavailable) return;
    state = state.copyWith(
      phase: ModelPhase.notInstalled,
      progress: 0,
      clearFailure: true,
    );
  }

  void fail(ModelFailure failure) {
    _timer?.cancel();
    state = state.copyWith(phase: ModelPhase.failed, failure: failure);
  }

  Future<void> remove() async {
    _timer?.cancel();
    await ref.read(storageServiceProvider).setExplainerInstalled(false);
    if (state.phase == ModelPhase.unavailable) return;
    state = state.copyWith(
      phase: ModelPhase.notInstalled,
      progress: 0,
      clearFailure: true,
    );
  }
}
