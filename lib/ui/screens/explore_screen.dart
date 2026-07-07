import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/place.dart';
import '../../data/models/place_category.dart';
import '../../state/explore_controller.dart';
import '../../state/startup_controller.dart';
import '../map/map_styles.dart';
import '../widgets/category_chip.dart';
import '../widgets/empty_state.dart';
import '../widgets/place_card.dart';
import 'place_detail_screen.dart';
import 'search_screen.dart';

/// Map-first home: nearby pins, category tabs and a draggable results sheet.
class ExploreScreen extends ConsumerStatefulWidget {
  const ExploreScreen({super.key});

  @override
  ConsumerState<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends ConsumerState<ExploreScreen>
    with AutomaticKeepAliveClientMixin {
  static const _clusterManagerId = ClusterManagerId('places');

  /// Fallback camera (Siem Reap) until a first fix arrives.
  static const _fallbackCamera =
      CameraPosition(target: LatLng(13.3633, 103.8564), zoom: 12);

  final Completer<GoogleMapController> _map = Completer();

  // Keep the map alive when switching bottom tabs.
  @override
  bool get wantKeepAlive => true;

  Future<void> _animateTo(LatLng target, {double zoom = 14.5}) async {
    final controller = await _map.future;
    await controller.animateCamera(CameraUpdate.newLatLngZoom(target, zoom));
  }

  void _openDetail(Place place) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlaceDetailScreen(place: place),
      ),
    );
  }

  Set<Marker> _buildMarkers(List<Place> places) {
    return {
      for (final place in places)
        Marker(
          markerId: MarkerId(place.id),
          clusterManagerId: _clusterManagerId,
          position: LatLng(place.lat, place.lng),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            place.category?.markerHue ?? BitmapDescriptor.hueOrange,
          ),
          infoWindow: InfoWindow(
            title: place.name,
            snippet: place.categoryLabel,
            onTap: () => _openDetail(place),
          ),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final palette = context.palette;
    final position = ref.watch(currentPositionProvider);
    final places = ref.watch(exploreControllerProvider);

    // Recenter when the first fix arrives.
    ref.listen(currentPositionProvider, (previous, next) {
      if (previous == null && next != null) {
        _animateTo(LatLng(next.latitude, next.longitude));
      }
    });

    return Scaffold(
      body: Stack(
        children: [
          if (!AppConfig.hasMapsApiKey)
            const _MissingKeyNotice()
          else
            GoogleMap(
              initialCameraPosition: position == null
                  ? _fallbackCamera
                  : CameraPosition(
                      target: LatLng(position.latitude, position.longitude),
                      zoom: 14.5,
                    ),
              style: context.isDark ? MapStyles.dark : MapStyles.light,
              onMapCreated: _map.complete,
              myLocationEnabled: true,
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              clusterManagers: {
                const ClusterManager(clusterManagerId: _clusterManagerId),
              },
              markers: _buildMarkers(places.valueOrNull ?? const []),
              padding: const EdgeInsets.only(bottom: 220),
            ),

          // Search bar + category chips floating on top.
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                  child: _SearchBar(
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SearchScreen(),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const _CategoryRow(),
              ],
            ),
          ),

          // My-location button, floating above the collapsed sheet.
          Positioned(
            right: 16,
            bottom: 240,
            child: Material(
              color: palette.card,
              shape: const CircleBorder(),
              elevation: 3,
              shadowColor: Colors.black26,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: position == null
                    ? null
                    : () => _animateTo(
                          LatLng(position.latitude, position.longitude),
                        ),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Icon(
                    Icons.my_location_rounded,
                    size: 20,
                    color: palette.brand,
                  ),
                ),
              ),
            ),
          ),

          _ResultsSheet(places: places, hasPosition: position != null),
        ],
      ),
    );
  }
}

/// Shown in place of the map when the app was built without an API key.
class _MissingKeyNotice extends StatelessWidget {
  const _MissingKeyNotice();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      color: palette.background,
      alignment: Alignment.center,
      padding: const EdgeInsets.fromLTRB(40, 120, 40, 240),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.map_outlined, size: 48, color: palette.faint),
          const SizedBox(height: 16),
          Text(
            'Map needs an API key',
            style: context.serif(24),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Run the app with\n--dart-define=MAPS_API_KEY=YOUR_KEY\n'
            'to load Google Maps and nearby places.',
            textAlign: TextAlign.center,
            style: TextStyle(color: palette.muted, fontSize: 13, height: 1.6),
          ),
        ],
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.card.withValues(alpha: 0.94),
      borderRadius: BorderRadius.circular(26),
      elevation: 3,
      shadowColor: Colors.black26,
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: onTap,
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: palette.faint, size: 21),
              const SizedBox(width: 10),
              Text(
                'Search restaurants, tours, pubs…',
                style: TextStyle(color: palette.faint, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryRow extends ConsumerWidget {
  const _CategoryRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(exploreCategoryProvider);

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: CategoryChip(
              label: 'All',
              dotColor: AppColors.ember,
              selected: selected == null,
              elevated: true,
              onTap: () =>
                  ref.read(exploreCategoryProvider.notifier).state = null,
            ),
          ),
          for (final category in PlaceCategory.values)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: CategoryChip.category(
                category,
                selected: selected == category,
                elevated: true,
                onTap: () => ref.read(exploreCategoryProvider.notifier).state =
                    selected == category ? null : category,
              ),
            ),
        ],
      ),
    );
  }
}

class _ResultsSheet extends ConsumerWidget {
  const _ResultsSheet({required this.places, required this.hasPosition});

  final AsyncValue<List<Place>> places;
  final bool hasPosition;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;

    return DraggableScrollableSheet(
      initialChildSize: 0.30,
      minChildSize: 0.12,
      maxChildSize: 0.85,
      snap: true,
      snapSizes: const [0.30],
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: palette.background,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            boxShadow: const [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 16,
                offset: Offset(0, -4),
              ),
            ],
          ),
          child: CustomScrollView(
            controller: scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  children: [
                    const SizedBox(height: 10),
                    Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: palette.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          Text(
                            '${places.valueOrNull?.length ?? 0} places nearby',
                            style: context.serif(21),
                          ),
                          const Spacer(),
                          Text(
                            'Sorted by distance',
                            style: TextStyle(
                              color: palette.faint,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
              ..._body(context, ref),
              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _body(BuildContext context, WidgetRef ref) {
    if (!hasPosition) {
      return [
        SliverToBoxAdapter(
          child: EmptyState(
            icon: Icons.location_off_rounded,
            title: 'Waiting for location',
            message: 'Allow location access to see tours, restaurants and '
                'more around you.',
            actionLabel: 'Retry',
            onAction: () =>
                ref.read(startupControllerProvider.notifier).initialize(),
          ),
        ),
      ];
    }

    return places.when(
      loading: () => const [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.ember),
            ),
          ),
        ),
      ],
      error: (error, _) => [
        SliverToBoxAdapter(
          child: EmptyState(
            icon: Icons.cloud_off_rounded,
            title: "Couldn't load places",
            message: '$error',
            actionLabel: 'Try again',
            onAction: () => ref.invalidate(exploreControllerProvider),
          ),
        ),
      ],
      data: (data) {
        if (data.isEmpty) {
          return const [
            SliverToBoxAdapter(
              child: EmptyState(
                icon: Icons.travel_explore_rounded,
                title: 'Nothing here yet',
                message: 'Try another category or widen your search radius '
                    'in Settings.',
              ),
            ),
          ];
        }
        return [
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList.separated(
              itemCount: data.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, index) => PlaceCard(place: data[index]),
            ),
          ),
        ];
      },
    );
  }
}
