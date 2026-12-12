import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:hakito/src/component/hk_button.dart';
import 'package:hakito/src/component/hk_notice.dart';
import 'package:hakito/src/feature/explain/domain/judgment_check.dart';
import 'package:hakito/src/config/routing/app_routes.dart';
import 'package:hakito/src/feature/explain/presentation/controller/explain_controller.dart';
import 'package:hakito/src/feature/explain/presentation/controller/explain_run_controller.dart';
import 'package:hakito/src/feature/model/model.dart';
import 'package:hakito/src/feature/settings/presentation/controller/settings_controller.dart';
import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/constants/app_dimensions.dart';
import 'package:hakito/src/util/constants/app_strings.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class ExplainView extends ConsumerStatefulWidget {
  const ExplainView({super.key});

  @override
  ConsumerState<ExplainView> createState() => _ExplainViewState();
}

class _ExplainViewState extends ConsumerState<ExplainView> {
  late final TextEditingController _text =
      TextEditingController(text: ref.read(explainControllerProvider).text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final pasted = data?.text ?? '';
    if (pasted.isEmpty) return;
    _text.text = pasted;
    ref.read(explainControllerProvider.notifier).setText(pasted);
  }

  void _clear() {
    _text.clear();
    ref.read(explainControllerProvider.notifier).clear();
  }

  void _explain() {
    final ok = ref.read(explainControllerProvider.notifier).submit();
    if (!ok) return;
    if (!ref.read(explainerAvailableProvider)) {
      context.showMessage(ExplainStrings.comingSoonTitle);
      return;
    }
    if (!ref.read(modelControllerProvider).isInstalled) {
      context.push(AppRoutes.model);
      return;
    }
    FocusScope.of(context).unfocus();
    ref.read(explainRunControllerProvider.notifier).start(_text.text);
    context.push(AppRoutes.explaining);
  }

  String? _errorText(JudgmentCheck check) => switch (check.problem) {
    JudgmentProblem.empty => ExplainStrings.errorEmpty,
    JudgmentProblem.tooShort => ExplainStrings.errorTooShort(check.words),
    JudgmentProblem.notNicn => ExplainStrings.errorNotJudgment,
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    final state = ref.watch(explainControllerProvider);
    final check = state.current;
    final available = ref.watch(explainerAvailableProvider);
    final installed = ref.watch(modelControllerProvider.select((m) => m.isInstalled));
    final language = ref.watch(settingsControllerProvider.select((s) => s.language));
    final error = state.showErrors ? _errorText(check) : null;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, AppDimensions.tabBarClearance),
          children: [
            Text(ExplainStrings.title, style: AppTypography.serif(size: 31, height: 1.2, color: c.ink)),
            SizedBox(height: 8.h),
            Text(ExplainStrings.subtitle, style: AppTypography.sans(size: 14, color: c.inkMuted)),
            if (!available) ...[
              SizedBox(height: 16.h),
              const HkNotice(title: ExplainStrings.comingSoonTitle, message: ExplainStrings.comingSoonBody),
            ],
            if (available && !installed) ...[
              SizedBox(height: 16.h),
              const HkNotice(title: ExplainStrings.needModelTitle, message: ExplainStrings.needModelBody),
            ],
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(child: Text(ExplainStrings.fieldLabel, style: AppTypography.sans(size: 12, color: c.inkMuted))),
                if (installed) ...[
                  Container(width: 6, height: 6, decoration: BoxDecoration(color: c.won, shape: BoxShape.circle)),
                  const SizedBox(width: 6),
                  Text(ExplainStrings.readyOffline, style: AppTypography.sans(size: 12, color: c.won)),
                ],
              ],
            ),
            SizedBox(height: 6.h),
            TextField(
              controller: _text,
              onChanged: ref.read(explainControllerProvider.notifier).setText,
              minLines: 9,
              maxLines: 9,
              style: AppTypography.serif(size: 13, height: 1.5, weight: FontWeight.w400, color: c.ink),
              decoration: InputDecoration(
                hintText: ExplainStrings.hint,
                hintStyle: AppTypography.sans(size: 13, color: c.inkMuted),
                filled: true,
                fillColor: c.surface,
                contentPadding: const EdgeInsets.all(14),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: error != null ? c.lost : c.line, width: error != null ? 2 : 1),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: error != null ? c.lost : c.brand, width: 2),
                ),
              ),
            ),
            SizedBox(height: 4.h),
            Row(
              children: [
                Expanded(
                  child: Text(
                    ExplainStrings.words(check.words) + (check.ok ? ExplainStrings.looksLikeJudgment : ''),
                    style: AppTypography.sans(size: 13, color: check.ok ? c.won : c.inkMuted),
                  ),
                ),
                TextButton(onPressed: _clear, child: Text(ExplainStrings.clear, style: AppTypography.sans(size: 14, color: c.brand))),
                TextButton(onPressed: _paste, child: Text(ExplainStrings.paste, style: AppTypography.sans(size: 14, color: c.brand))),
              ],
            ),
            if (error != null) ...[
              SizedBox(height: 4.h),
              HkNotice(kind: HkNoticeKind.error, message: error),
            ],
            if (check.ok && check.looksLikeRuling) ...[
              SizedBox(height: 8.h),
              const HkNotice(kind: HkNoticeKind.warning, message: ExplainStrings.warnRuling),
            ],
            SizedBox(height: 18.h),
            Text.rich(
              TextSpan(
                text: ExplainStrings.explainInPrefix,
                style: AppTypography.sans(size: 15, color: c.ink),
                children: [
                  TextSpan(
                    text: language.nativeName,
                    style: AppTypography.sans(size: 15, weight: FontWeight.w500, color: c.brand),
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            HkButton(label: ExplainStrings.explainButton, onPressed: _explain),
          ],
        ),
      ),
    );
  }
}
