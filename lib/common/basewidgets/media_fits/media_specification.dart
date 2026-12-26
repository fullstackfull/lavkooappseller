/// What fits one upload field, as the server's own rules state it.
class MediaSpecification {
  const MediaSpecification({
    this.width,
    this.height,
    this.ratio,
    this.largestKb,
    this.formats = const <String>[],
  });

  factory MediaSpecification.fromJson(Map<String, dynamic> json) =>
      MediaSpecification(
        width: (json['width'] as num?)?.toInt(),
        height: (json['height'] as num?)?.toInt(),
        ratio: json['ratio'] as String?,
        largestKb: (json['largest_kb'] as num?)?.toInt(),
        formats: <String>[
          for (final Object? format
              in (json['formats'] as List<dynamic>? ?? const <dynamic>[]))
            '$format'
        ],
      );

  static MediaSpecification? orNone(Object? sent) => sent is Map
      ? MediaSpecification.fromJson(Map<String, dynamic>.from(sent))
      : null;

  final int? width;
  final int? height;
  final String? ratio;
  final int? largestKb;
  final List<String> formats;
}
