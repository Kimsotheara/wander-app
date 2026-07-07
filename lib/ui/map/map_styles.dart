/// Custom Google Map styles matching the Wander palette.
abstract final class MapStyles {
  /// Cream/parchment look used in the design's Explore screen.
  static const light = '''
[
  {"elementType": "geometry", "stylers": [{"color": "#F0E9DB"}]},
  {"elementType": "labels.text.fill", "stylers": [{"color": "#8A8072"}]},
  {"elementType": "labels.text.stroke", "stylers": [{"color": "#F8F3E9"}]},
  {"featureType": "poi", "stylers": [{"visibility": "off"}]},
  {"featureType": "transit", "stylers": [{"visibility": "off"}]},
  {"featureType": "road", "elementType": "geometry", "stylers": [{"color": "#E3D5B9"}]},
  {"featureType": "road", "elementType": "labels.icon", "stylers": [{"visibility": "off"}]},
  {"featureType": "landscape.natural", "elementType": "geometry", "stylers": [{"color": "#EDE6D8"}]},
  {"featureType": "water", "elementType": "geometry", "stylers": [{"color": "#CBDCD3"}]},
  {"featureType": "water", "elementType": "labels.text.fill", "stylers": [{"color": "#7E958B"}]}
]
''';

  /// Deep forest look for dark mode.
  static const dark = '''
[
  {"elementType": "geometry", "stylers": [{"color": "#16382F"}]},
  {"elementType": "labels.text.fill", "stylers": [{"color": "#A8BCB2"}]},
  {"elementType": "labels.text.stroke", "stylers": [{"color": "#0D2621"}]},
  {"featureType": "poi", "stylers": [{"visibility": "off"}]},
  {"featureType": "transit", "stylers": [{"visibility": "off"}]},
  {"featureType": "road", "elementType": "geometry", "stylers": [{"color": "#1D4A40"}]},
  {"featureType": "road", "elementType": "labels.icon", "stylers": [{"visibility": "off"}]},
  {"featureType": "landscape.natural", "elementType": "geometry", "stylers": [{"color": "#12312A"}]},
  {"featureType": "water", "elementType": "geometry", "stylers": [{"color": "#0D2621"}]}
]
''';
}
