import 'package:flutter/material.dart';
import 'package:hakito/src/feature/explain/data/on_device_explainer.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:hakito/src/component/hk_back_button.dart';
import 'package:hakito/src/component/hk_button.dart';
import 'package:hakito/src/component/hk_notice.dart';
import 'package:hakito/src/config/routing/app_routes.dart';
import 'package:hakito/src/feature/explain/domain/card_verification.dart';
import 'package:hakito/src/feature/explain/presentation/controller/explain_run_controller.dart';
import 'package:hakito/src/feature/library/presentation/widget/card_detail.dart';
import 'package:hakito/src/util/constants/app_strings.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class ExplainResultView extends ConsumerWidget {
  const ExplainResultView({super.key});

  String _message(CheckFlag f) => switch (f.issue) {
    CheckIssue.amountNotFound => ResultStrings.amountNotFound(f.detail),
    CheckIssue.figureNotFound => ResultStrings.figureNotFound(f.detail),
    CheckIssue.quoteNotFound => ResultStrings.quoteNotFound,
    CheckIssue.missingReasons => ResultStrings.missingReasons,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hk;
    final run = ref.watch(explainRunControllerProvider);
    final card = run.card;

    if (card == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.explain);
      });
      return const Scaffold();
    }

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 120,
        leading: const HkBackButton(label: ResultStrings.back, fallback: AppRoutes.explain),
      ),
      body: CardDetail(
        card: card,
        provenance: ResultStrings.madeOnPhone,
        flagAmount: run.flags.any((f) => f.issue == CheckIssue.amountNotFound),
        top: [
          if (run.isPreview) ...[
            const HkNotice(message: ResultStrings.previewNote),
            SizedBox(height: 12.h),
          ],
          if (!run.isPreview && OnDeviceExplainerService.lastSeconds > 0) ...[
            HkNotice(message: ResultStrings.timing(OnDeviceExplainerService.lastSeconds)),
            SizedBox(height: 12.h),
          ],
          if (run.flags.isNotEmpty)
            HkNotice(
              kind: HkNoticeKind.warning,
              title: ResultStrings.checkTitle,
              message: run.flags.map(_message).join('\n'),
            )
          else
            const HkNotice(message: ResultStrings.allChecked),
          SizedBox(height: 16.h),
        ],
        bottom: [
          SizedBox(height: 18.h),
          HkButton(
            label: ResultStrings.explainAgain,
            onPressed: () {
              ref.read(explainRunControllerProvider.notifier).start(run.source);
              context.pushReplacement(AppRoutes.explaining);
            },
          ),
          HkButton(
            label: ResultStrings.report,
            kind: HkButtonKind.text,
            color: c.brand,
            onPressed: () => context.showMessage(ResultStrings.reportSoon),
          ),
        ],
      ),
    );
  }
}
