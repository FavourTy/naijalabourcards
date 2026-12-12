enum ModelPhase {
  unavailable,
  notInstalled,
  downloading,
  paused,
  failed,
  installed,
}

enum ModelFailure { offline, stopped, noSpace, waitingForWifi }

class ModelState {
  const ModelState({
    required this.phase,
    this.progress = 0,
    this.failure,
    this.isPreview = false,
    this.preparing = false,
  });

  final ModelPhase phase;

  final double progress;
  final ModelFailure? failure;

  final bool isPreview;

  final bool preparing;

  int get percent => (progress * 100).clamp(0, 100).round();
  bool get isInstalled => phase == ModelPhase.installed;
  bool get isBusy => phase == ModelPhase.downloading;

  ModelState copyWith({
    ModelPhase? phase,
    double? progress,
    ModelFailure? failure,
    bool clearFailure = false,
    bool preparing = false,
  }) => ModelState(
    phase: phase ?? this.phase,
    progress: progress ?? this.progress,
    failure: clearFailure ? null : failure ?? this.failure,
    isPreview: isPreview,
    preparing: preparing,
  );
}
