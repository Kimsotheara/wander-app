import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../state/providers.dart';
import '../../state/startup_controller.dart';
import '../widgets/primary_button.dart';
import 'home_shell.dart';

/// A friendly location ask, with a clear reason and an easy way out.
///
/// Adapts its copy and action to the blocking phase: permission not yet
/// granted, permanently denied, or location services switched off.
class PermissionScreen extends ConsumerStatefulWidget {
  const PermissionScreen({super.key});

  @override
  ConsumerState<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends ConsumerState<PermissionScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Re-check after the user returns from device settings.
    if (state == AppLifecycleState.resumed) {
      ref.read(startupControllerProvider.notifier).initialize();
    }
  }

  void _goHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const HomeShell()),
    );
  }

  Future<void> _onPrimaryPressed(StartupPhase phase) async {
    final controller = ref.read(startupControllerProvider.notifier);
    final location = ref.read(locationServiceProvider);
    switch (phase) {
      case StartupPhase.serviceDisabled:
        await location.openLocationSettings();
      case StartupPhase.permissionDeniedForever:
        await location.openAppSettings();
      default:
        await controller.requestPermission();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(startupControllerProvider, (_, phase) {
      if (phase == StartupPhase.ready) _goHome();
    });

    final phase = ref.watch(startupControllerProvider);
    final palette = context.palette;

    final (title, message, buttonLabel) = switch (phase) {
      StartupPhase.serviceDisabled => (
          'Turn on Location',
          'Location Services are switched off. Wander needs them to find '
              'tours, restaurants, pubs, resorts and guesthouses near you.',
          'Open Location Settings',
        ),
      StartupPhase.permissionDeniedForever => (
          'Allow location in Settings',
          'Location access is blocked for Wander. Allow it in your device '
              'settings to see places near you, sorted by distance.',
          'Open App Settings',
        ),
      _ => (
          "See what's around you",
          'Wander uses your location to surface nearby tours, restaurants, '
              'pubs, resorts and guesthouses — sorted by distance, updated '
              'as you move.',
          'Allow Location Access',
        ),
    };

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(),
              // Illustration: pin over a soft forest gradient card.
              Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(48),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.forestLight, AppColors.forestDeep],
                  ),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 108,
                      height: 108,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.06),
                      ),
                    ),
                    const Icon(
                      Icons.location_on_rounded,
                      color: AppColors.ember,
                      size: 56,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 36),
              Text(
                title,
                style: context.serif(32),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: palette.muted,
                  fontSize: 14.5,
                  height: 1.6,
                ),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: PrimaryButton(
                  label: buttonLabel,
                  onPressed: () => _onPrimaryPressed(phase),
                ),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _goHome,
                child: Text(
                  'Not now',
                  style: TextStyle(
                    color: palette.faint,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
