import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/place.dart';
import '../theme/app_theme.dart';

/// One-tap hand-offs to other apps: navigation, phone, web, share.
abstract final class Launchers {
  static Future<void> openDirections(BuildContext context, Place place) async {
    // iOS users get to pick between Apple and Google Maps.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
      final useApple = await _askMapsApp(context);
      if (useApple == null) return;
      await _launch(useApple ? _appleMapsUri(place) : _googleMapsUri(place));
      return;
    }
    await _launch(_googleMapsUri(place));
  }

  static Future<void> call(String phone) =>
      _launch(Uri(scheme: 'tel', path: phone.replaceAll(' ', '')));

  static Future<void> openWebsite(String url) => _launch(Uri.parse(url));

  static Future<void> share(Place place) {
    final link = place.googleMapsUri ??
        'https://www.google.com/maps/search/?api=1'
            '&query=${place.lat},${place.lng}&query_place_id=${place.id}';
    return Share.share('${place.name}\n$link', subject: place.name);
  }

  static Uri _googleMapsUri(Place place) => Uri.parse(
        'https://www.google.com/maps/dir/?api=1'
        '&destination=${place.lat},${place.lng}'
        '&destination_place_id=${place.id}',
      );

  static Uri _appleMapsUri(Place place) => Uri.parse(
        'https://maps.apple.com/?daddr=${place.lat},${place.lng}'
        '&q=${Uri.encodeComponent(place.name)}',
      );

  static Future<void> _launch(Uri uri) async {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  /// true = Apple Maps, false = Google Maps, null = dismissed.
  static Future<bool?> _askMapsApp(BuildContext context) {
    final palette = context.palette;
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: palette.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Text('Navigate with', style: context.serif(22)),
            const SizedBox(height: 4),
            ListTile(
              leading: Icon(Icons.map_rounded, color: palette.brand),
              title: Text('Apple Maps', style: TextStyle(color: palette.ink)),
              onTap: () => Navigator.pop(context, true),
            ),
            ListTile(
              leading: Icon(Icons.map_outlined, color: palette.brand),
              title: Text('Google Maps', style: TextStyle(color: palette.ink)),
              onTap: () => Navigator.pop(context, false),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
