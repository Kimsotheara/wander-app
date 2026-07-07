import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../data/services/location_service.dart';
import 'providers.dart';

/// Where the app is in its cold-start location flow.
enum StartupPhase {
  initializing,
  serviceDisabled,
  permissionRequired,
  permissionDeniedForever,
  ready,
}

final startupControllerProvider =
    NotifierProvider<StartupController, StartupPhase>(StartupController.new);

/// Latest known device position; kept fresh by a stream once granted.
final currentPositionProvider =
    NotifierProvider<CurrentPositionNotifier, Position?>(
  CurrentPositionNotifier.new,
);

class CurrentPositionNotifier extends Notifier<Position?> {
  StreamSubscription<Position>? _subscription;

  @override
  Position? build() {
    ref.onDispose(() => _subscription?.cancel());
    return null;
  }

  void set(Position position) => state = position;

  /// Starts live updates (~every 50 m); safe to call more than once.
  void startTracking() {
    _subscription ??= ref
        .read(locationServiceProvider)
        .positionStream()
        .listen((position) => state = position, onError: (_) {});
  }
}

class StartupController extends Notifier<StartupPhase> {
  @override
  StartupPhase build() => StartupPhase.initializing;

  LocationService get _location => ref.read(locationServiceProvider);

  /// Runs the flow from the splash screen: service check → permission
  /// check → first fix.
  Future<void> initialize() async {
    try {
      state =
          _toPhase(await _location.checkStatus()) ?? await _acquirePosition();
    } on Exception {
      // Plugin unavailable or an unexpected platform error — fall back to
      // asking, which also surfaces the manual retry path.
      state = StartupPhase.permissionRequired;
    }
  }

  /// Triggered by the permission screen's primary button.
  Future<void> requestPermission() async {
    try {
      state = _toPhase(await _location.requestPermission()) ??
          await _acquirePosition();
    } on Exception {
      state = StartupPhase.permissionRequired;
    }
  }

  Future<StartupPhase> _acquirePosition() async {
    try {
      final position = await _location.currentPosition();
      ref.read(currentPositionProvider.notifier)
        ..set(position)
        ..startTracking();
      return StartupPhase.ready;
    } on Exception {
      // Permission is granted but no fix arrived (e.g. timeout indoors) —
      // let the user in and keep listening for a first position.
      ref.read(currentPositionProvider.notifier).startTracking();
      return StartupPhase.ready;
    }
  }

  /// Maps a status to a blocking phase, or null when location is granted.
  static StartupPhase? _toPhase(LocationStatus status) => switch (status) {
        LocationStatus.serviceDisabled => StartupPhase.serviceDisabled,
        LocationStatus.denied => StartupPhase.permissionRequired,
        LocationStatus.deniedForever => StartupPhase.permissionDeniedForever,
        LocationStatus.granted => null,
      };
}
