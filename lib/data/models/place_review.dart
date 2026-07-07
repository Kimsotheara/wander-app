/// A single user review attached to a place.
class PlaceReview {
  const PlaceReview({
    required this.author,
    required this.rating,
    required this.relativeTime,
    required this.text,
  });

  factory PlaceReview.fromApi(Map<String, dynamic> json) {
    final attribution = json['authorAttribution'] as Map<String, dynamic>?;
    final text = json['text'] as Map<String, dynamic>?;
    return PlaceReview(
      author: attribution?['displayName'] as String? ?? 'Traveller',
      rating: (json['rating'] as num?)?.toDouble() ?? 0,
      relativeTime: json['relativePublishTimeDescription'] as String? ?? '',
      text: text?['text'] as String? ?? '',
    );
  }

  final String author;
  final double rating;
  final String relativeTime;
  final String text;

  String get authorInitial => author.isEmpty ? '?' : author[0].toUpperCase();
}
