import 'package:equatable/equatable.dart';

/// Parses an optional date string safely, returning `null` for `null` or empty/invalid strings.
DateTime? parseTmdbDate(dynamic value) {
  if (value == null) return null;
  final raw = value.toString().trim();
  if (raw.isEmpty) return null;
  return DateTime.tryParse(raw);
}

int parseInt(dynamic value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? fallback;
  return fallback;
}

double parseDouble(dynamic value, {double fallback = 0.0}) {
  if (value is double) return value;
  if (value is num) return value.toDouble();
  if (value is String) return double.tryParse(value) ?? fallback;
  return fallback;
}

String? parseNullableString(dynamic value) {
  if (value == null) return null;
  final s = value.toString().trim();
  return s.isEmpty ? null : s;
}

/// Supported original languages with an [unknown] fallback for unrecognized codes.
enum OriginalLanguage {
  en('en'),
  ja('ja'),
  ko('ko'),
  es('es'),
  fr('fr'),
  de('de'),
  id('id'),
  zh('zh'),
  hi('hi'),
  it('it'),
  pt('pt'),
  ru('ru'),
  unknown('unknown');

  const OriginalLanguage(this.code);
  final String code;

  static OriginalLanguage fromJson(dynamic value) {
    final code = value?.toString().toLowerCase().trim();
    if (code == null || code.isEmpty) return OriginalLanguage.unknown;
    for (final lang in OriginalLanguage.values) {
      if (lang.code == code) return lang;
    }
    return OriginalLanguage.unknown;
  }
}

class Dates extends Equatable {
  const Dates({
    this.maximum,
    this.minimum,
  });

  final DateTime? maximum;
  final DateTime? minimum;

  factory Dates.fromJson(Map<String, dynamic> json) {
    return Dates(
      maximum: parseTmdbDate(json['maximum']),
      minimum: parseTmdbDate(json['minimum']),
    );
  }

  Map<String, dynamic> toJson() => {
        'maximum': maximum?.toIso8601String(),
        'minimum': minimum?.toIso8601String(),
      };

  @override
  List<Object?> get props => [maximum, minimum];
}

class MovieResult extends Equatable {
  const MovieResult({
    required this.adult,
    this.backdropPath,
    required this.genreIds,
    required this.id,
    required this.originalLanguage,
    required this.originalLanguageCode,
    required this.originalTitle,
    required this.overview,
    required this.popularity,
    this.posterPath,
    this.releaseDate,
    required this.title,
    required this.video,
    required this.voteAverage,
    required this.voteCount,
  });

  final bool adult;
  final String? backdropPath;
  final List<int> genreIds;
  final int id;
  final OriginalLanguage originalLanguage;
  final String originalLanguageCode;
  final String originalTitle;
  final String overview;
  final double popularity;
  final String? posterPath;
  final DateTime? releaseDate;
  final String title;
  final bool video;
  final double voteAverage;
  final int voteCount;

  String get releaseYear =>
      releaseDate != null ? releaseDate!.year.toString() : 'TBA';

  factory MovieResult.fromJson(Map<String, dynamic> json) {
    final rawLang = (json['original_language'] ?? '').toString();
    final rawGenreIds = json['genre_ids'];
    return MovieResult(
      adult: json['adult'] == true,
      backdropPath: parseNullableString(json['backdrop_path']),
      genreIds: rawGenreIds is List
          ? rawGenreIds.map((e) => parseInt(e)).toList()
          : const <int>[],
      id: parseInt(json['id']),
      originalLanguage: OriginalLanguage.fromJson(rawLang),
      originalLanguageCode: rawLang.isEmpty ? 'unknown' : rawLang,
      originalTitle: (json['original_title'] ?? '').toString(),
      overview: (json['overview'] ?? '').toString(),
      popularity: parseDouble(json['popularity']),
      posterPath: parseNullableString(json['poster_path']),
      releaseDate: parseTmdbDate(json['release_date']),
      title: (json['title'] ?? json['original_title'] ?? 'Untitled').toString(),
      video: json['video'] == true,
      voteAverage: parseDouble(json['vote_average']),
      voteCount: parseInt(json['vote_count']),
    );
  }

  Map<String, dynamic> toJson() => {
        'adult': adult,
        'backdrop_path': backdropPath,
        'genre_ids': genreIds,
        'id': id,
        'original_language': originalLanguageCode,
        'original_title': originalTitle,
        'overview': overview,
        'popularity': popularity,
        'poster_path': posterPath,
        'release_date': releaseDate?.toIso8601String().split('T').first ?? '',
        'title': title,
        'video': video,
        'vote_average': voteAverage,
        'vote_count': voteCount,
      };

  @override
  List<Object?> get props => [
        adult,
        backdropPath,
        genreIds,
        id,
        originalLanguage,
        originalLanguageCode,
        originalTitle,
        overview,
        popularity,
        posterPath,
        releaseDate,
        title,
        video,
        voteAverage,
        voteCount,
      ];
}
