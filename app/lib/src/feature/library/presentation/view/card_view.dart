import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:hakito/src/component/hk_back_button.dart';
import 'package:hakito/src/component/hk_empty_state.dart';
import 'package:hakito/src/config/routing/app_routes.dart';
import 'package:hakito/src/feature/library/presentation/controller/library_controller.dart';
import 'package:hakito/src/feature/library/presentation/widget/card_detail.dart';
import 'package:hakito/src/util/constants/app_strings.dart';

class CardView extends ConsumerWidget {
  const CardView({super.key, required this.cardId});

  final String cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cardAsync = ref.watch(cardByIdProvider(cardId));

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 120,
        leading: const HkBackButton(label: CardStrings.back, fallback: AppRoutes.library),
      ),
      body: cardAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => _notFound(context),
        data: (card) => card == null ? _notFound(context) : CardDetail(card: card),
      ),
    );
  }

  Widget _notFound(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: 20.w),
    child: HkEmptyState(
      icon: Icons.find_in_page_outlined,
      title: CardStrings.notFound,
      body: CardStrings.notFoundBody,
      actionLabel: CardStrings.back,
      onAction: () => context.go(AppRoutes.library),
    ),
  );
}
