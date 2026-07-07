import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Injects the Google Maps JavaScript API before the app starts, so the
/// same `--dart-define=MAPS_API_KEY=…` flag also powers the web build.
Future<void> loadGoogleMapsScript(String apiKey) {
  const scriptId = 'google-maps-js';
  if (apiKey.isEmpty || web.document.getElementById(scriptId) != null) {
    return Future.value();
  }

  final completer = Completer<void>();
  final script = web.document.createElement('script') as web.HTMLScriptElement
    ..id = scriptId
    ..src = 'https://maps.googleapis.com/maps/api/js?key=$apiKey'
    ..defer = true;

  script.addEventListener(
    'load',
    ((web.Event _) => completer.complete()).toJS,
  );
  script.addEventListener(
    'error',
    // Don't block startup on a bad key — the map shows its own error.
    ((web.Event _) => completer.complete()).toJS,
  );

  web.document.head!.appendChild(script);
  return completer.future;
}
