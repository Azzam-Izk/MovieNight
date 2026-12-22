import 'package:equatable/equatable.dart';
import 'movie_common.dart';

enum VideoType {
  trailer('Trailer'),
  teaser('Teaser'),
  clip('Clip'),
  featurette('Featurette'),
  behindTheScenes('Behind the Scenes'),
  bloopers('Bloopers'),
  unknown('Unknown');

  const VideoType(this.label);
  final String label;

  static VideoType fromJson(dynamic value) {
    final raw = value?.toString().trim().toLowerCase() ?? '';
    for (final type in VideoType.values) {
      if (type.label.toLowerCase() == raw) return type;
    }
    return VideoType.unknown;
  }
}

class MovieVideos extends Equatable {
  const MovieVideos({
    required this.id,
    required this.results,
  });

  final int id;
  final List<VideoResult> results;

  factory MovieVideos.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    return MovieVideos(
      id: parseInt(json['id']),
      results: rawResults is List
          ? rawResults
              .whereType<Map<String, dynamic>>()
              .map(VideoResult.fromJson)
              .toList()
          : const <VideoResult>[],
    );
  }

  @override
  List<Object?> get props => [id, results];
}

class VideoResult extends Equatable {
  const VideoResult({
    this.iso6391,
    this.iso31661,
    required this.name,
    required this.key,
    required this.site,
    required this.size,
    required this.type,
    required this.official,
    this.publishedAt,
    required this.id,
  });

  final String? iso6391;
  final String? iso31661;
  final String name;
  final String key;
  final String site;
  final int size;
  final VideoType type;
  final bool official;
  final DateTime? publishedAt;
  final String id;

  bool get isYouTube => site.toLowerCase() == 'youtube' && key.isNotEmpty;

  String? get youtubeUrl =>
      isYouTube ? 'https://www.youtube.com/watch?v=$key' : null;

  String? get youtubeThumbnailUrl =>
      isYouTube ? 'https://img.youtube.com/vi/$key/hqdefault.jpg' : null;

  factory VideoResult.fromJson(Map<String, dynamic> json) {
    return VideoResult(
      iso6391: parseNullableString(json['iso_639_1']),
      iso31661: parseNullableString(json['iso_3166_1']),
      name: (json['name'] ?? 'Untitled Video').toString(),
      key: (json['key'] ?? '').toString(),
      site: (json['site'] ?? '').toString(),
      size: parseInt(json['size'], fallback: 1080),
      type: VideoType.fromJson(json['type']),
      official: json['official'] == true,
      publishedAt: parseTmdbDate(json['published_at']),
      id: (json['id'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [
        iso6391,
        iso31661,
        name,
        key,
        site,
        size,
        type,
        official,
        publishedAt,
        id,
      ];
}
