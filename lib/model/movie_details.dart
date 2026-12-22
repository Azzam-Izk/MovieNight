import 'package:equatable/equatable.dart';
import 'movie_common.dart';
import 'movie_list.dart';

class MovieDetails extends Equatable {
  const MovieDetails({
    required this.adult,
    this.backdropPath,
    this.belongsToCollection,
    required this.budget,
    required this.genres,
    this.homepage,
    required this.id,
    this.imdbId,
    required this.originCountry,
    required this.originalLanguage,
    required this.originalTitle,
    required this.overview,
    required this.popularity,
    this.posterPath,
    required this.productionCompanies,
    required this.productionCountries,
    this.releaseDate,
    required this.revenue,
    this.runtime,
    required this.spokenLanguages,
    required this.status,
    required this.tagline,
    required this.title,
    required this.video,
    required this.voteAverage,
    required this.voteCount,
  });

  final bool adult;
  final String? backdropPath;
  final BelongsToCollection? belongsToCollection;
  final int budget;
  final List<Genre> genres;
  final String? homepage;
  final int id;
  final String? imdbId;
  final List<String> originCountry;
  final String originalLanguage;
  final String originalTitle;
  final String overview;
  final double popularity;
  final String? posterPath;
  final List<ProductionCompany> productionCompanies;
  final List<ProductionCountry> productionCountries;
  final DateTime? releaseDate;
  final int revenue;
  final int? runtime;
  final List<SpokenLanguage> spokenLanguages;
  final String status;
  final String tagline;
  final String title;
  final bool video;
  final double voteAverage;
  final int voteCount;

  String get releaseYear =>
      releaseDate != null ? releaseDate!.year.toString() : 'TBA';

  String get formattedRuntime {
    final mins = runtime ?? 0;
    if (mins <= 0) return 'N/A';
    final hours = mins ~/ 60;
    final rem = mins % 60;
    if (hours == 0) return '${rem}m';
    return '${hours}h ${rem}m';
  }

  factory MovieDetails.fromJson(Map<String, dynamic> json) {
    return MovieDetails(
      adult: json['adult'] == true,
      backdropPath: parseNullableString(json['backdrop_path']),
      belongsToCollection: json['belongs_to_collection'] is Map<String, dynamic>
          ? BelongsToCollection.fromJson(
              json['belongs_to_collection'] as Map<String, dynamic>,
            )
          : null,
      budget: parseInt(json['budget']),
      genres: json['genres'] is List
          ? (json['genres'] as List)
              .whereType<Map<String, dynamic>>()
              .map(Genre.fromJson)
              .toList()
          : const <Genre>[],
      homepage: parseNullableString(json['homepage']),
      id: parseInt(json['id']),
      imdbId: parseNullableString(json['imdb_id']),
      originCountry: json['origin_country'] is List
          ? (json['origin_country'] as List).map((e) => e.toString()).toList()
          : const <String>[],
      originalLanguage: (json['original_language'] ?? '').toString(),
      originalTitle: (json['original_title'] ?? '').toString(),
      overview: (json['overview'] ?? '').toString(),
      popularity: parseDouble(json['popularity']),
      posterPath: parseNullableString(json['poster_path']),
      productionCompanies: json['production_companies'] is List
          ? (json['production_companies'] as List)
              .whereType<Map<String, dynamic>>()
              .map(ProductionCompany.fromJson)
              .toList()
          : const <ProductionCompany>[],
      productionCountries: json['production_countries'] is List
          ? (json['production_countries'] as List)
              .whereType<Map<String, dynamic>>()
              .map(ProductionCountry.fromJson)
              .toList()
          : const <ProductionCountry>[],
      releaseDate: parseTmdbDate(json['release_date']),
      revenue: parseInt(json['revenue']),
      runtime: json['runtime'] == null ? null : parseInt(json['runtime']),
      spokenLanguages: json['spoken_languages'] is List
          ? (json['spoken_languages'] as List)
              .whereType<Map<String, dynamic>>()
              .map(SpokenLanguage.fromJson)
              .toList()
          : const <SpokenLanguage>[],
      status: (json['status'] ?? 'Unknown').toString(),
      tagline: (json['tagline'] ?? '').toString(),
      title: (json['title'] ?? json['original_title'] ?? 'Untitled').toString(),
      video: json['video'] == true,
      voteAverage: parseDouble(json['vote_average']),
      voteCount: parseInt(json['vote_count']),
    );
  }

  @override
  List<Object?> get props => [
        adult,
        backdropPath,
        belongsToCollection,
        budget,
        genres,
        homepage,
        id,
        imdbId,
        originCountry,
        originalLanguage,
        originalTitle,
        overview,
        popularity,
        posterPath,
        productionCompanies,
        productionCountries,
        releaseDate,
        revenue,
        runtime,
        spokenLanguages,
        status,
        tagline,
        title,
        video,
        voteAverage,
        voteCount,
      ];
}

class BelongsToCollection extends Equatable {
  const BelongsToCollection({
    required this.id,
    required this.name,
    this.posterPath,
    this.backdropPath,
  });

  final int id;
  final String name;
  final String? posterPath;
  final String? backdropPath;

  factory BelongsToCollection.fromJson(Map<String, dynamic> json) {
    return BelongsToCollection(
      id: parseInt(json['id']),
      name: (json['name'] ?? '').toString(),
      posterPath: parseNullableString(json['poster_path']),
      backdropPath: parseNullableString(json['backdrop_path']),
    );
  }

  @override
  List<Object?> get props => [id, name, posterPath, backdropPath];
}

class ProductionCompany extends Equatable {
  const ProductionCompany({
    required this.id,
    this.logoPath,
    required this.name,
    required this.originCountry,
  });

  final int id;
  final String? logoPath;
  final String name;
  final String originCountry;

  factory ProductionCompany.fromJson(Map<String, dynamic> json) {
    return ProductionCompany(
      id: parseInt(json['id']),
      logoPath: parseNullableString(json['logo_path']),
      name: (json['name'] ?? '').toString(),
      originCountry: (json['origin_country'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [id, logoPath, name, originCountry];
}

class ProductionCountry extends Equatable {
  const ProductionCountry({
    required this.iso31661,
    required this.name,
  });

  final String iso31661;
  final String name;

  factory ProductionCountry.fromJson(Map<String, dynamic> json) {
    return ProductionCountry(
      iso31661: (json['iso_3166_1'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [iso31661, name];
}

class SpokenLanguage extends Equatable {
  const SpokenLanguage({
    required this.englishName,
    required this.iso6391,
    required this.name,
  });

  final String englishName;
  final String iso6391;
  final String name;

  factory SpokenLanguage.fromJson(Map<String, dynamic> json) {
    return SpokenLanguage(
      englishName: (json['english_name'] ?? '').toString(),
      iso6391: (json['iso_639_1'] ?? '').toString(),
      name: (json['name'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [englishName, iso6391, name];
}
