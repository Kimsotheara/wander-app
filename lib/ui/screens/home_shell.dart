import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'explore_screen.dart';
import 'saved_screen.dart';
import 'settings_screen.dart';

/// Bottom-tab shell: Explore · Saved · Settings.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _tabs = [
    (
      icon: Icons.explore_outlined,
      active: Icons.explore_rounded,
      label: 'Explore'
    ),
    (
      icon: Icons.favorite_border_rounded,
      active: Icons.favorite_rounded,
      label: 'Saved'
    ),
    (
      icon: Icons.settings_outlined,
      active: Icons.settings_rounded,
      label: 'Settings'
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [ExploreScreen(), SavedScreen(), SettingsScreen()],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: palette.card,
          border: Border(top: BorderSide(color: palette.border)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: [
                for (final (i, tab) in _tabs.indexed)
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _index = i),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _index == i ? tab.active : tab.icon,
                            size: 24,
                            color:
                                _index == i ? AppColors.ember : palette.faint,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            tab.label,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: _index == i
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color:
                                  _index == i ? AppColors.ember : palette.faint,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
