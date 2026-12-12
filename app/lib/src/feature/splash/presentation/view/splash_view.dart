import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:hakito/src/component/hk_button.dart';
import 'package:hakito/src/component/hk_seal.dart';
import 'package:hakito/src/config/routing/app_routes.dart';
import 'package:hakito/src/feature/settings/presentation/controller/settings_controller.dart';
import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/constants/app_strings.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class SplashView extends ConsumerStatefulWidget {
  const SplashView({super.key});

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView> with TickerProviderStateMixin {
  late final AnimationController _intro =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  late final AnimationController _idle =
      AnimationController(vsync: this, duration: const Duration(seconds: 60));
  late final AnimationController _pulse =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1300));

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final returning = ref.read(settingsControllerProvider).onboarded;
    if (context.reduceMotion) {
      _intro.value = 1;
      if (returning) WidgetsBinding.instance.addPostFrameCallback((_) => _goToLibrary());
      return;
    }
    _intro.forward().whenComplete(() {
      if (!mounted) return;
      if (returning) {
        _goToLibrary();
        return;
      }
      _idle.repeat();
      _pulse.repeat(reverse: true);
    });
  }

  void _goToLibrary() {
    if (mounted) context.go(AppRoutes.library);
  }

  @override
  void dispose() {
    _intro.dispose();
    _idle.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Animation<double> _rise(double start, double end) => CurvedAnimation(
    parent: _intro,
    curve: Interval(start, end, curve: Curves.easeOut),
  );

  Widget _fadeUp(double start, Widget child) {
    final a = _rise(start, math.min(start + 0.23, 1.0));
    return AnimatedBuilder(
      animation: a,
      builder: (context, _) => Opacity(
        opacity: a.value,
        child: Transform.translate(offset: Offset(0, 14 * (1 - a.value)), child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(24.w, 40.h, 24.w, 24.h),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Semantics(
                      label: CommonStrings.appName,
                      image: true,
                      child: AnimatedBuilder(
                        animation: Listenable.merge([_intro, _idle, _pulse]),
                        builder: (context, _) => SizedBox.square(
                          dimension: 168.w,
                          child: CustomPaint(
                            painter: SealPainter(
                              ring: c.sealRing,
                              dots: c.sealDots,
                              core: c.sealCore,
                              progress: _intro.value,
                              rotation: _idle.value * 2 * math.pi,
                              pulse: 1 + 0.2 * Curves.easeInOut.transform(_pulse.value),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 28.h),
                    _fadeUp(0.73, Text(CommonStrings.appName,
                        style: AppTypography.serif(size: 44, height: 1.1, color: c.brand))),
                    SizedBox(height: 10.h),
                    _fadeUp(0.79, Text(CommonStrings.tagline,
                        style: AppTypography.sans(size: 15, weight: FontWeight.w500, color: c.accent))),
                    SizedBox(height: 14.h),
                    _fadeUp(0.85, Text(SplashStrings.headline, textAlign: TextAlign.center,
                        style: AppTypography.serif(size: 22, height: 1.36, color: c.ink))),
                    SizedBox(height: 12.h),
                    _fadeUp(0.9, Text(SplashStrings.body, textAlign: TextAlign.center,
                        style: AppTypography.sans(size: 15, color: c.inkMuted))),
                  ],
                ),
              ),
              _fadeUp(
                0.77,
                Column(
                  children: [
                    HkButton(
                      label: SplashStrings.getStarted,
                      onPressed: () => context.go(AppRoutes.language),
                    ),
                    SizedBox(height: 14.h),
                    Text(SplashStrings.footer.join('  ·  '),
                        style: AppTypography.sans(size: 13, color: c.inkMuted)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
