import 'package:equatable/equatable.dart';
import 'movie_common.dart';

class MovieImages extends Equatable {
  const MovieImages({
    required this.backdrops,
    required this.id,
    required this.logos,
    required this.posters,
  });

  final List<TmdbImage> backdrops;
  final int id;
  final List<TmdbImage> logos;
  final List<TmdbImage> posters;

  factory MovieImages.fromJson(Map<String, dynamic> json) {
    return MovieImages(
      backdrops: _parseImageList(json['backdrops']),
      id: parseInt(json['id']),
      logos: _parseImageList(json['logos']),
      posters: _parseImageList(json['posters']),
    );
  }

  static List<TmdbImage> _parseImageList(dynamic raw) {
    if (raw is! List) return const <TmdbImage>[];
    return raw
        .whereType<Map<String, dynamic>>()
        .map(TmdbImage.fromJson)
        .where((img) => img.filePath.isNotEmpty)
        .toList();
  }

  @override
  List<Object?> get props => [backdrops, id, logos, posters];
}

class TmdbImage extends Equatable {
  const TmdbImage({
    required this.aspectRatio,
    required this.height,
    this.iso6391,
    required this.filePath,
    required this.voteAverage,
    required this.voteCount,
    required this.width,
  });

  final double aspectRatio;
  final int height;
  final String? iso6391;
  final String filePath;
  final double voteAverage;
  final int voteCount;
  final int width;

  factory TmdbImage.fromJson(Map<String, dynamic> json) {
    return TmdbImage(
      aspectRatio: parseDouble(json['aspect_ratio'], fallback: 1.77),
      height: parseInt(json['height']),
      iso6391: parseNullableString(json['iso_639_1']),
      filePath: (json['file_path'] ?? '').toString(),
      voteAverage: parseDouble(json['vote_average']),
      voteCount: parseInt(json['vote_count']),
      width: parseInt(json['width']),
    );
  }

  @override
  List<Object?> get props => [
        aspectRatio,
        height,
        iso6391,
        filePath,
        voteAverage,
        voteCount,
        width,
      ];
}
