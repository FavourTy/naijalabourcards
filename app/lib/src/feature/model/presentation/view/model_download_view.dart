import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:hakito/src/component/hk_back_button.dart';
import 'package:hakito/src/component/hk_button.dart';
import 'package:hakito/src/component/hk_notice.dart';
import 'package:hakito/src/config/routing/app_routes.dart';
import 'package:hakito/src/feature/model/domain/model_state.dart';
import 'package:hakito/src/feature/model/presentation/controller/model_controller.dart';
import 'package:hakito/src/feature/settings/presentation/controller/settings_controller.dart';
import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/constants/app_strings.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class ModelDownloadView extends ConsumerWidget {
  const ModelDownloadView({super.key});

  (String, String)? _failureText(ModelFailure? f) => switch (f) {
    ModelFailure.offline => (
      ModelStrings.offlineTitle,
      ModelStrings.offlineBody,
    ),
    ModelFailure.stopped => (
      ModelStrings.stoppedTitle,
      ModelStrings.stoppedBody,
    ),
    ModelFailure.noSpace => (
      ModelStrings.noSpaceTitle,
      ModelStrings.noSpaceBody,
    ),
    ModelFailure.waitingForWifi => (
      ModelStrings.wifiTitle,
      ModelStrings.wifiBody,
    ),
    null => null,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hk;
    final m = ref.watch(modelControllerProvider);
    final ctrl = ref.read(modelControllerProvider.notifier);
    final wifiOnly = ref.watch(
      settingsControllerProvider.select((s) => s.wifiOnlyDownloads),
    );

    if (m.phase == ModelPhase.unavailable) {
      return Scaffold(
        appBar: AppBar(
          leadingWidth: 120,
          leading: const HkBackButton(
            label: ModelStrings.back,
            fallback: AppRoutes.settings,
          ),
        ),
        body: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 16.h, 24.w, 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ModelStrings.unavailableTitle,
                style: AppTypography.serif(size: 26, color: c.ink),
              ),
              SizedBox(height: 10.h),
              Text(
                ModelStrings.unavailableBody,
                style: AppTypography.sans(size: 15, color: c.inkMuted),
              ),
              const Spacer(),
              HkButton(
                label: ModelStrings.keepReading,
                onPressed: () => context.go(AppRoutes.library),
              ),
            ],
          ),
        ),
      );
    }

    final status = m.preparing
        ? ModelStrings.statusPreparing
        : switch (m.phase) {
            ModelPhase.downloading => ModelStrings.statusDownloading,
            ModelPhase.paused => ModelStrings.statusPaused,
            ModelPhase.installed => ModelStrings.statusDone,
            ModelPhase.failed => ModelStrings.statusPaused,
            _ => ModelStrings.statusNotStarted,
          };
    final title = m.preparing
        ? ModelStrings.getting
        : switch (m.phase) {
            ModelPhase.installed => ModelStrings.ready,
            ModelPhase.paused => ModelStrings.paused,
            ModelPhase.notInstalled => ModelStrings.notInstalledTitle,
            _ => ModelStrings.getting,
          };
    final failure = _failureText(m.failure);
    final barColor = switch (m.phase) {
      ModelPhase.installed => c.won,
      ModelPhase.paused || ModelPhase.failed => c.inkMuted,
      _ => c.brand,
    };

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 120,
        leading: const HkBackButton(
          label: ModelStrings.back,
          fallback: AppRoutes.settings,
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(24.w, 8.h, 24.w, 16.h),
                children: [
                  if (m.isPreview) ...[
                    const HkNotice(message: ModelStrings.previewNote),
                    SizedBox(height: 16.h),
                  ],
                  Text(
                    status,
                    style: AppTypography.sans(size: 14, color: c.inkMuted),
                  ),
                  Semantics(
                    label: '${m.percent} percent',
                    child: Text.rich(
                      TextSpan(
                        text: '${m.percent}',
                        style: AppTypography.tabular(
                          AppTypography.serif(
                            size: 92,
                            height: 1.1,
                            weight: FontWeight.w400,
                            color: c.brand,
                          ),
                        ),
                        children: [
                          TextSpan(
                            text: '%',
                            style: AppTypography.serif(
                              size: 40,
                              weight: FontWeight.w400,
                              color: c.brand,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 8.h),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: m.preparing
                        ? LinearProgressIndicator(
                            minHeight: 4,
                            color: barColor,
                            backgroundColor: c.line,
                          )
                        : TweenAnimationBuilder<double>(
                            tween: Tween(end: m.progress),
                            duration: const Duration(milliseconds: 250),
                            builder: (context, value, _) =>
                                LinearProgressIndicator(
                                  value: value,
                                  minHeight: 4,
                                  color: barColor,
                                  backgroundColor: c.line,
                                ),
                          ),
                  ),
                  SizedBox(height: 20.h),
                  Text(
                    title,
                    style: AppTypography.serif(
                      size: 24,
                      height: 1.3,
                      color: c.ink,
                    ),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    ModelStrings.onceOnly,
                    style: AppTypography.sans(size: 14, color: c.inkMuted),
                  ),
                  if (failure != null) ...[
                    SizedBox(height: 14.h),
                    HkNotice(
                      kind: HkNoticeKind.warning,
                      title: failure.$1,
                      message: failure.$2,
                    ),
                  ],
                  SizedBox(height: 18.h),
                  _Fact(
                    label: ModelStrings.size,
                    value: ModelStrings.sizeUnknown,
                  ),
                  _Fact(
                    label: ModelStrings.wifiOnly,
                    value: wifiOnly ? ModelStrings.on : ModelStrings.off,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    ModelStrings.leaveNote,
                    style: AppTypography.sans(size: 13, color: c.inkMuted),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(24.w, 4.h, 24.w, 16.h),
              child: _Actions(state: m, controller: ctrl),
            ),
          ],
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return Container(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: c.line),
          bottom: BorderSide(color: c.line),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTypography.sans(size: 14, color: c.inkMuted),
            ),
          ),
          Text(value, style: AppTypography.sans(size: 14, color: c.ink)),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({required this.state, required this.controller});

  final ModelState state;
  final ModelController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    switch (state.phase) {
      case ModelPhase.installed:
        return HkButton(
          label: ModelStrings.explainNow,
          onPressed: () => context.go(AppRoutes.explain),
        );
      case ModelPhase.notInstalled:
        return HkButton(
          label: ModelStrings.start,
          onPressed: state.preparing ? null : controller.start,
        );
      case ModelPhase.failed:
        return Column(
          children: [
            HkButton(label: ModelStrings.tryAgain, onPressed: controller.start),
            HkButton(
              label: ModelStrings.cancel,
              kind: HkButtonKind.text,
              color: c.lost,
              onPressed: controller.cancel,
            ),
          ],
        );
      case ModelPhase.downloading:
      case ModelPhase.paused:
        final paused = state.phase == ModelPhase.paused;
        return Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: HkButton(
                    label: paused ? ModelStrings.resume : ModelStrings.pause,
                    kind: HkButtonKind.outline,
                    onPressed: paused ? controller.start : controller.pause,
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: HkButton(
                    label: ModelStrings.cancel,
                    kind: HkButtonKind.text,
                    color: c.lost,
                    onPressed: controller.cancel,
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            HkButton(
              label: ModelStrings.keepReading,
              onPressed: () => context.go(AppRoutes.library),
            ),
          ],
        );
      case ModelPhase.unavailable:
        return const SizedBox.shrink();
    }
  }
}
