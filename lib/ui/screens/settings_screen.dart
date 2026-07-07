import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/distance_format.dart';
import '../../state/settings_controller.dart';

/// Appearance, default search radius and units — no account required.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
          children: [
            Text('Settings', style: context.serif(34)),
            const SizedBox(height: 20),
            _SettingsCard(
              title: 'Appearance',
              child: _SegmentedRow(
                options: const [
                  (label: 'Light', value: ThemeMode.light),
                  (label: 'Dark', value: ThemeMode.dark),
                  (label: 'System', value: ThemeMode.system),
                ],
                selected: settings.themeMode,
                onSelect: controller.setThemeMode,
              ),
            ),
            const SizedBox(height: 14),
            _SettingsCard(
              title: 'Default search radius',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final option in Settings.radiusOptionsKm)
                    _RadiusChip(
                      label: formatRadiusKm(option, settings.unit),
                      selected: settings.radiusKm == option,
                      onTap: () => controller.setRadiusKm(option),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _SettingsCard(
              title: 'Distance units',
              child: _SegmentedRow(
                options: [
                  for (final unit in DistanceUnit.values)
                    (label: unit.label, value: unit),
                ],
                selected: settings.unit,
                onSelect: controller.setUnit,
              ),
            ),
            const SizedBox(height: 14),
            _SettingsCard(
              title: 'About ${AppConfig.appName}',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nearby travel discovery — tours, restaurants, pubs, '
                    'resorts and guesthouses, surfaced by what\'s actually '
                    'near you. Place data by Google Maps Platform.',
                    style: TextStyle(
                      color: palette.muted,
                      fontSize: 13,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Version ${AppConfig.appVersion}',
                    style: TextStyle(
                      color: palette.faint,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: palette.ink,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

/// Equal-width segmented control, e.g. Light · Dark · System.
class _SegmentedRow<T> extends StatelessWidget {
  const _SegmentedRow({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final List<({String label, T value})> options;
  final T selected;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: palette.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.border),
      ),
      child: Row(
        children: [
          for (final option in options)
            Expanded(
              child: Material(
                color: option.value == selected
                    ? AppColors.forest
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(9),
                child: InkWell(
                  borderRadius: BorderRadius.circular(9),
                  onTap: () => onSelect(option.value),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 9),
                    child: Text(
                      option.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: option.value == selected
                            ? Colors.white
                            : palette.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RadiusChip extends StatelessWidget {
  const _RadiusChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: selected ? AppColors.forest : palette.background,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? AppColors.forest : palette.border,
          width: 1.5,
        ),
      ),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : palette.ink,
            ),
          ),
        ),
      ),
    );
  }
}
