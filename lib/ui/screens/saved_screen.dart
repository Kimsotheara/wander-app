import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import '../../state/favorites_controller.dart';
import '../widgets/empty_state.dart';
import '../widgets/place_card.dart';

/// Everything the user has hearted, in one place. Stored locally —
/// no account required.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final palette = context.palette;
    final places = ref.watch(savedPlacesProvider);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Saved', style: context.serif(34)),
                  const SizedBox(height: 4),
                  Text(
                    '${places.length} '
                    '${places.length == 1 ? 'place' : 'places'} saved',
                    style: TextStyle(
                      color: palette.faint,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: places.isEmpty
                  ? const EmptyState(
                      icon: Icons.favorite_border_rounded,
                      title: 'Nothing saved yet',
                      message: 'Tap the heart on any place to keep it here '
                          'for quick access.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      itemCount: places.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) =>
                          PlaceCard(place: places[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
