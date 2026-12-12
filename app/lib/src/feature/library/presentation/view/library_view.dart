import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';

import 'package:hakito/src/component/hk_empty_state.dart';
import 'package:hakito/src/component/hk_fade_in.dart';
import 'package:hakito/src/component/hk_seal.dart';
import 'package:hakito/src/config/routing/app_routes.dart';
import 'package:hakito/src/feature/library/domain/usecase/cards_usecases.dart';
import 'package:hakito/src/feature/library/presentation/controller/library_controller.dart';
import 'package:hakito/src/feature/library/presentation/widget/card_list_skeleton.dart';
import 'package:hakito/src/feature/library/presentation/widget/card_list_tile.dart';
import 'package:hakito/src/feature/library/presentation/widget/outcome_tabs.dart';
import 'package:hakito/src/feature/settings/presentation/controller/settings_controller.dart';
import 'package:hakito/src/util/colors/app_typography.dart';
import 'package:hakito/src/util/constants/app_dimensions.dart';
import 'package:hakito/src/util/constants/app_strings.dart';
import 'package:hakito/src/util/extensions/context_extensions.dart';

class LibraryView extends ConsumerStatefulWidget {
  const LibraryView({super.key});

  @override
  ConsumerState<LibraryView> createState() => _LibraryViewState();
}

class _LibraryViewState extends ConsumerState<LibraryView> {
  final _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clear() {
    _search.clear();
    ref.read(libraryFilterProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    final filter = ref.watch(libraryFilterProvider);
    final cardsAsync = ref.watch(cardsProvider);
    final language = ref.watch(settingsControllerProvider.select((s) => s.language));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: EdgeInsets.fromLTRB(20.w, 10.h, 20.w, 0),
              sliver: SliverList.list(
                children: [
                  Row(
                    children: [
                      const HkSeal(size: 26),
                      SizedBox(width: 8.w),
                      Text(CommonStrings.appName, style: AppTypography.serif(size: 19, color: c.brand)),
                      const Spacer(),
                      TextButton(
                        onPressed: () => context.push(AppRoutes.settingsLanguage),
                        child: Text('${language.nativeName} ▾',
                            style: AppTypography.sans(size: 14, color: c.brand)),
                      ),
                    ],
                  ),
                  SizedBox(height: 14.h),
                  Text(LibraryStrings.title, style: AppTypography.serif(size: 31, height: 1.2, color: c.ink)),
                  SizedBox(height: 6.h),
                  Text(LibraryStrings.subtitle, style: AppTypography.sans(size: 14, color: c.inkMuted)),
                  SizedBox(height: 16.h),
                  _SearchField(
                    controller: _search,
                    onChanged: ref.read(libraryFilterProvider.notifier).setQuery,
                  ),
                  SizedBox(height: 10.h),
                  OutcomeTabs(
                    selected: filter.outcome,
                    onChanged: ref.read(libraryFilterProvider.notifier).setOutcome,
                  ),
                ],
              ),
            ),
            ...cardsAsync.when<List<Widget>>(
              loading: () => [
                SliverPadding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  sliver: const SliverToBoxAdapter(child: CardListSkeleton()),
                ),
              ],
              error: (_, _) => [_errorSliver()],
              data: (result) => result.when<List<Widget>>(
                failure: (_, _) => [_errorSliver()],
                success: (cards) {
                  final shown = filterCards(cards, query: filter.query, outcome: filter.outcome);
                  if (shown.isEmpty) {
                    return [
                      SliverPadding(
                        padding: EdgeInsets.symmetric(horizontal: 20.w),
                        sliver: SliverToBoxAdapter(
                          child: HkEmptyState(
                            icon: Icons.search_off_rounded,
                            title: filter.query.trim().isEmpty
                                ? LibraryStrings.emptyFilter
                                : LibraryStrings.noResults(filter.query.trim()),
                            body: LibraryStrings.noResultsBody,
                            actionLabel: LibraryStrings.clearSearch,
                            onAction: _clear,
                          ),
                        ),
                      ),
                    ];
                  }
                  return [
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(20.w, 0, 20.w, AppDimensions.tabBarClearance),
                      sliver: SliverList.builder(
                        itemCount: shown.length,
                        itemBuilder: (context, i) => HkFadeIn(
                          key: ValueKey(shown[i].id),
                          delay: Duration(milliseconds: 40 * (i < 8 ? i : 8)),
                          child: CardListTile(
                            card: shown[i],
                            onTap: () => context.push('${AppRoutes.card}?id=${shown[i].id}'),
                          ),
                        ),
                      ),
                    ),
                  ];
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorSliver() => SliverPadding(
    padding: EdgeInsets.symmetric(horizontal: 20.w),
    sliver: const SliverToBoxAdapter(
      child: HkEmptyState(
        icon: Icons.menu_book_outlined,
        title: LibraryStrings.loadError,
        body: LibraryStrings.loadErrorBody,
      ),
    ),
  );
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.hk;
    return TextField(
      controller: controller,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: AppTypography.sans(size: 15, color: c.ink),
      decoration: InputDecoration(
        isDense: true,
        filled: true,
        fillColor: c.surfaceMuted,
        hintText: LibraryStrings.searchHint,
        hintStyle: AppTypography.sans(size: 15, color: c.inkMuted),
        prefixIcon: Icon(Icons.search_rounded, color: c.inkMuted, size: 20),
        contentPadding: EdgeInsets.symmetric(vertical: 10.h),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(11), borderSide: BorderSide.none),
      ),
    );
  }
}
