import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:hakito/src/component/hk_disclaimer.dart';
import 'package:hakito/src/component/hk_notice.dart';
import 'package:hakito/src/component/hk_outcome_stamp.dart';
import 'package:hakito/src/feature/library/domain/entity/explainer_card.dart';
import 'package:hakito/src/feature/library/presentation/widget/card_field.dart';
import 'package:hakito/src/feature/settings/presentation/controller/settings_controller.dart';
import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/constants/app_strings.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class CardDetail extends ConsumerStatefulWidget {
  const CardDetail({
    super.key,
    required this.card,
    this.provenance,
    this.top = const [],
    this.bottom = const [],
    this.flagAmount = false,
    this.padding,
  });

  final ExplainerCard card;

  final String? provenance;

  final List<Widget> top;
  final List<Widget> bottom;

  final bool flagAmount;
  final EdgeInsets? padding;

  @override
  ConsumerState<CardDetail> createState() => _CardDetailState();
}

class _CardDetailState extends ConsumerState<CardDetail> {
  bool _showSources = false;

  Future<void> _openJudgment(String url) async {
    final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!ok && mounted) context.showMessage(CardStrings.couldNotOpen);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    final card = widget.card;
    final language = ref.watch(settingsControllerProvider.select((s) => s.language));
    final quotes = [card.quoteDecision, card.quoteAmount].whereType<String>().toList();
    final provenance = widget.provenance ?? (card.checkedByPerson ? CardStrings.checkedByPerson : null);
    final amountStyle = AppTypography.tabular(AppTypography.sans(size: 15, height: 1.5, color: c.ink));

    return ListView(
      padding: widget.padding ?? EdgeInsets.fromLTRB(20.w, 4.h, 20.w, 40.h),
      children: [
        ...widget.top,
        if (card.isLanguageFallback) ...[
          HkNotice(message: CardStrings.shownInEnglish(language.nativeName)),
          SizedBox(height: 14.h),
        ],
        Row(
          children: [
            HkOutcomeStamp(outcome: card.displayOutcome, label: card.outcomeLabel),
            SizedBox(width: 8.w),
            if (provenance != null)
              Expanded(
                child: Text(provenance, textAlign: TextAlign.end, style: AppTypography.sans(size: 12, color: c.inkMuted)),
              ),
          ],
        ),
        SizedBox(height: 14.h),
        Text(card.decision, style: AppTypography.serif(size: 24, height: 1.3, color: c.ink)),
        SizedBox(height: 10.h),
        Text(
          [card.suitNumber, card.division, card.year].where((s) => s.isNotEmpty).join(' · '),
          style: AppTypography.sans(size: 13, color: c.inkMuted),
        ),
        SizedBox(height: 18.h),
        CardField(
          label: CardStrings.whoWentToCourt,
          child: CardText('${card.claimant} ${CardStrings.against} ${card.defendant}.'),
        ),
        if (card.askedFor.isNotEmpty)
          CardField(label: CardStrings.whatTheyAskedFor, child: NumberedList(items: card.askedFor)),
        if (card.amount != null)
          CardField(
            label: CardStrings.amount,
            child: widget.flagAmount
                ? Text(
                    card.amount!,
                    style: amountStyle.copyWith(
                      backgroundColor: c.warningBg,
                      decoration: TextDecoration.underline,
                      decorationStyle: TextDecorationStyle.dashed,
                      decorationColor: c.warningInk,
                      decorationThickness: 2,
                    ),
                  )
                : Text(card.amount!, style: amountStyle),
          ),
        if (card.reasons.isNotEmpty) CardField(label: CardStrings.why, child: NumberedList(items: card.reasons)),
        if (card.whatItMeans.isNotEmpty)
          Container(
            padding: EdgeInsets.only(top: 16.h, bottom: 6.h),
            decoration: BoxDecoration(border: Border(top: BorderSide(color: c.line))),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ExcludeSemantics(
                  child: SizedBox(
                    height: 26,
                    child: Text('“', style: AppTypography.serif(size: 52, height: 1, color: c.accent)),
                  ),
                ),
                Text(card.whatItMeans,
                    style: AppTypography.serif(size: 19, height: 1.42, weight: FontWeight.w400, color: c.ink)),
                SizedBox(height: 6.h),
                Text(CardStrings.whatItMeans, style: AppTypography.sans(size: 12, color: c.inkMuted)),
              ],
            ),
          ),
        if (quotes.isNotEmpty) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 44)),
              onPressed: () => setState(() => _showSources = !_showSources),
              child: Text(_showSources ? CardStrings.hideSources : CardStrings.showSources,
                  style: AppTypography.sans(size: 15, color: c.brand)),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: _showSources
                ? Column(
                    children: [
                      for (final q in quotes)
                        Container(
                          width: double.infinity,
                          margin: EdgeInsets.only(bottom: 10.h),
                          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
                          decoration: BoxDecoration(color: c.surfaceMuted, borderRadius: BorderRadius.circular(10)),
                          child: Text('“$q”',
                              style: AppTypography.serif(
                                  size: 14, height: 1.5, weight: FontWeight.w400, style: FontStyle.italic, color: c.ink)),
                        ),
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),
        ],
        SizedBox(height: 8.h),
        const HkDisclaimer(),
        if (card.sourceUrl != null) ...[
          SizedBox(height: 10.h),
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              InkWell(
                onTap: () => _openJudgment(card.sourceUrl!),
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.h),
                  child: Text(CardStrings.fullJudgment,
                      style: AppTypography.sans(size: 13, weight: FontWeight.w500, color: c.brand)),
                ),
              ),
              Text(CardStrings.fullJudgmentNote, style: AppTypography.sans(size: 13, color: c.inkMuted)),
            ],
          ),
        ],
        ...widget.bottom,
      ],
    );
  }
}
