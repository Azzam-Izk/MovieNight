import 'package:equatable/equatable.dart';

import '../../model/movie_common.dart';
import '../../model/movie_list.dart';

enum HomeStatus { initial, loading, loaded, error }

class HomeState extends Equatable {
  const HomeState({
    this.status = HomeStatus.initial,
    this.nowPlaying = const <MovieResult>[],
    this.popular = const <MovieResult>[],
    this.topRated = const <MovieResult>[],
    this.upcoming = const <MovieResult>[],
    this.genres = const <Genre>[],
    this.selectedGenreId,
    this.filteredMovies = const <MovieResult>[],
    this.isFiltering = false,
    this.errorMessage,
  });

  final HomeStatus status;
  final List<MovieResult> nowPlaying;
  final List<MovieResult> popular;
  final List<MovieResult> topRated;
  final List<MovieResult> upcoming;
  final List<Genre> genres;
  final int? selectedGenreId;
  final List<MovieResult> filteredMovies;
  final bool isFiltering;
  final String? errorMessage;

  HomeState copyWith({
    HomeStatus? status,
    List<MovieResult>? nowPlaying,
    List<MovieResult>? popular,
    List<MovieResult>? topRated,
    List<MovieResult>? upcoming,
    List<Genre>? genres,
    int? selectedGenreId,
    bool clearSelectedGenre = false,
    List<MovieResult>? filteredMovies,
    bool? isFiltering,
    String? errorMessage,
    bool clearError = false,
  }) {
    return HomeState(
      status: status ?? this.status,
      nowPlaying: nowPlaying ?? this.nowPlaying,
      popular: popular ?? this.popular,
      topRated: topRated ?? this.topRated,
      upcoming: upcoming ?? this.upcoming,
      genres: genres ?? this.genres,
      selectedGenreId:
          clearSelectedGenre ? null : (selectedGenreId ?? this.selectedGenreId),
      filteredMovies: filteredMovies ?? this.filteredMovies,
      isFiltering: isFiltering ?? this.isFiltering,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
        status,
        nowPlaying,
        popular,
        topRated,
        upcoming,
        genres,
        selectedGenreId,
        filteredMovies,
        isFiltering,
        errorMessage,
      ];
}
