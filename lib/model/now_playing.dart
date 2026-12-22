import 'package:equatable/equatable.dart';
import 'movie_common.dart';

class NowPlaying extends Equatable {
  const NowPlaying({
    this.dates,
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  final Dates? dates;
  final int page;
  final List<MovieResult> results;
  final int totalPages;
  final int totalResults;

  factory NowPlaying.fromJson(Map<String, dynamic> json) {
    final rawResults = json['results'];
    return NowPlaying(
      dates: json['dates'] is Map<String, dynamic>
          ? Dates.fromJson(json['dates'] as Map<String, dynamic>)
          : null,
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
        'dates': dates?.toJson(),
        'page': page,
        'results': results.map((e) => e.toJson()).toList(),
        'total_pages': totalPages,
        'total_results': totalResults,
      };

  @override
  List<Object?> get props => [dates, page, results, totalPages, totalResults];
}
