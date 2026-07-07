import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../state/startup_controller.dart';
import 'home_shell.dart';
import 'permission_screen.dart';

/// Cold-start branding while the location flow resolves.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const _minimumBrandingTime = Duration(milliseconds: 1400);

  late final Future<void> _brandingDelay;

  @override
  void initState() {
    super.initState();
    _brandingDelay = Future<void>.delayed(_minimumBrandingTime);
    // Kick off the location flow as soon as the first frame is up.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(startupControllerProvider.notifier).initialize();
    });
  }

  Future<void> _goNext(StartupPhase phase) async {
    await _brandingDelay;
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => phase == StartupPhase.ready
            ? const HomeShell()
            : const PermissionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(startupControllerProvider, (_, phase) {
      if (phase != StartupPhase.initializing) _goNext(phase);
    });

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: [0.0, 0.55, 1.0],
            colors: [
              AppColors.forestLight,
              AppColors.forest,
              AppColors.forestDeep,
            ],
          ),
        ),
        child: Stack(
          children: [
            // Soft decorative shapes from the design.
            Positioned(
              top: -80,
              left: -100,
              child:
                  _Blob(size: 280, color: Colors.white.withValues(alpha: 0.04)),
            ),
            Positioned(
              bottom: -120,
              right: -80,
              child: _Blob(
                size: 320,
                color: AppColors.ember.withValues(alpha: 0.12),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.18),
                      ),
                    ),
                    child: const Icon(
                      Icons.location_on_outlined,
                      color: Colors.white,
                      size: 38,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    AppConfig.appName,
                    style: context.serif(42, color: Colors.white),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Finding what's around you…",
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.65),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: 120,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        minHeight: 4,
                        color: AppColors.ember,
                        backgroundColor: Colors.white.withValues(alpha: 0.15),
                      ),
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

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
