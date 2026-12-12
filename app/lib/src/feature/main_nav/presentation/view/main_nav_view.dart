import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:hakito/src/component/hk_tab_bar.dart';
import 'package:hakito/src/util/constants/app_strings.dart';

class MainNavView extends StatelessWidget {
  const MainNavView({super.key, required this.shell});

  final StatefulNavigationShell shell;

  static const _items = [
    HkTabItem(label: NavStrings.library, icon: Icons.menu_book_outlined, selectedIcon: Icons.menu_book_rounded),
    HkTabItem(label: NavStrings.explain, icon: Icons.chat_bubble_outline_rounded, selectedIcon: Icons.chat_bubble_rounded),
    HkTabItem(label: NavStrings.settings, icon: Icons.tune_outlined, selectedIcon: Icons.tune_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          Positioned.fill(child: shell),
          Positioned(
            left: 0,
            right: 0,
            bottom: 24 + MediaQuery.of(context).padding.bottom * 0.5,
            child: Center(
              child: HkTabBar(
                items: _items,
                currentIndex: shell.currentIndex,

                onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
