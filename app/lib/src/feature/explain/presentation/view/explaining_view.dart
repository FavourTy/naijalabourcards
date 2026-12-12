import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:hakito/src/component/hk_button.dart';
import 'package:hakito/src/component/hk_empty_state.dart';
import 'package:hakito/src/component/hk_seal.dart';
import 'package:hakito/src/config/routing/app_routes.dart';
import 'package:hakito/src/feature/explain/presentation/controller/explain_run_controller.dart';
import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/constants/app_strings.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class ExplainingView extends ConsumerStatefulWidget {
  const ExplainingView({super.key});

  @override
  ConsumerState<ExplainingView> createState() => _ExplainingViewState();
}

class _ExplainingViewState extends ConsumerState<ExplainingView> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _cancel() {
    ref.read(explainRunControllerProvider.notifier).cancel();
    context.canPop() ? context.pop() : context.go(AppRoutes.explain);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    final run = ref.watch(explainRunControllerProvider);

    ref.listen(explainRunControllerProvider, (prev, next) {
      if (prev?.phase != RunPhase.done && next.phase == RunPhase.done) {
        context.pushReplacement(AppRoutes.explainResult);
      }
    });

    if (run.phase == RunPhase.failed) {
      return Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: HkEmptyState(
              icon: Icons.chat_bubble_outline_rounded,
              title: RunStrings.failedTitle,
              body: RunStrings.failedBody,
              actionLabel: CommonStrings.tryAgain,
              onAction: () => ref.read(explainRunControllerProvider.notifier).start(run.source),
            ),
          ),
        ),
      );
    }

    final done = run.phase == RunPhase.done;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancel();
      },
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(24.w, 48.h, 24.w, 24.h),
            child: Column(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween(end: run.progress),
                  duration: Duration(milliseconds: context.reduceMotion ? 0 : 900),
                  curve: Curves.easeOut,
                  builder: (context, progress, _) => AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, _) => Semantics(
                      label: '${(progress * 100).round()} percent',
                      child: SizedBox.square(
                        dimension: 156.w,
                        child: CustomPaint(
                          painter: ProgressSealPainter(
                            progress: progress,
                            ring: c.sealRing,
                            dotOn: c.sealDots,
                            dotOff: Color.lerp(c.sealRing, c.sealDots, 0.25)!,
                            core: c.sealCore,
                            pulse: 1 + 0.15 * Curves.easeInOut.transform(_pulse.value),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 18.h),
                Text(done ? RunStrings.done : RunStrings.working,
                    style: AppTypography.serif(size: 24, color: c.ink), textAlign: TextAlign.center),
                SizedBox(height: 8.h),
                Text(RunStrings.note,
                    textAlign: TextAlign.center, style: AppTypography.sans(size: 14, color: c.inkMuted)),
                SizedBox(height: 26.h),
                Container(
                  padding: EdgeInsets.only(top: 16.h),
                  decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
                  child: Column(
                    children: [
                      for (var i = 0; i < RunStrings.steps.length; i++)
                        _Step(
                          label: RunStrings.steps[i],
                          status: done || i < run.stage ? _StepStatus.done : (i == run.stage ? _StepStatus.now : _StepStatus.todo),
                        ),
                    ],
                  ),
                ),
                const Spacer(),
                if (done)
                  HkButton(label: RunStrings.seeCard, onPressed: () => context.pushReplacement(AppRoutes.explainResult))
                else
                  HkButton(label: RunStrings.cancel, kind: HkButtonKind.text, color: c.lost, onPressed: _cancel),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum _StepStatus { done, now, todo }

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.status});

  final String label;
  final _StepStatus status;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    final mark = switch (status) {
      _StepStatus.done => Container(
        width: 24, height: 24,
        decoration: BoxDecoration(color: c.brand, shape: BoxShape.circle),
        child: Icon(Icons.check_rounded, size: 15, color: c.onBrand),
      ),
      _StepStatus.now => Container(
        width: 24, height: 24,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.accent, width: 2)),
        child: Center(child: Container(width: 8, height: 8, decoration: BoxDecoration(color: c.accent, shape: BoxShape.circle))),
      ),
      _StepStatus.todo => Container(
        width: 24, height: 24,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.line, width: 1.5)),
      ),
    };
    return Padding(
      padding: EdgeInsets.only(bottom: 14.h),
      child: Row(
        children: [
          AnimatedSwitcher(duration: const Duration(milliseconds: 250), child: KeyedSubtree(key: ValueKey(status), child: mark)),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              label,
              style: AppTypography.sans(
                size: 15,
                weight: status == _StepStatus.now ? FontWeight.w500 : FontWeight.w400,
                color: status == _StepStatus.todo ? c.inkMuted : c.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
