import 'package:equatable/equatable.dart';
import 'movie_common.dart';

class Movie extends Equatable {
  const Movie({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  final int page;
  final List<MovieResult> results;
  final int totalPages;
  final int totalResults;

  factory Movie.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    return Movie(
      page: parseInt(json['page'], fallback: 1),
      results: rawResults is List
          ? rawResults
              .whereType<Map<String, dynamic>>()
              .map(MovieResult.fromJson)
              .toList()
          : const <MovieResult>[],
      totalPages: parseInt(json['total_pages'], fallback: 1),
      totalResults: parseInt(json['total_results']),
    );
  }

  Map<String, dynamic> toJson() => {
        'page': page,
        'results': results.map((e) => e.toJson()).toList(),
        'total_pages': totalPages,
        'total_results': totalResults,
      };

  @override
  List<Object?> get props => [page, results, totalPages, totalResults];
}
