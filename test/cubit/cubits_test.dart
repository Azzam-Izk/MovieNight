import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nobar_bareng/cubit/discover/discover_cubit.dart';
import 'package:nobar_bareng/cubit/discover/discover_state.dart';
import 'package:nobar_bareng/cubit/home/home_cubit.dart';
import 'package:nobar_bareng/cubit/home/home_state.dart';
import 'package:nobar_bareng/cubit/movie_detail/movie_detail_cubit.dart';
import 'package:nobar_bareng/cubit/movie_detail/movie_detail_state.dart';
import 'package:nobar_bareng/model/movie.dart';
import 'package:nobar_bareng/model/movie_common.dart';
import 'package:nobar_bareng/model/movie_details.dart';
import 'package:nobar_bareng/model/movie_images.dart';
import 'package:nobar_bareng/model/movie_list.dart';
import 'package:nobar_bareng/model/movie_videos.dart';
import 'package:nobar_bareng/model/now_playing.dart';
import 'package:nobar_bareng/model/popular.dart';
import 'package:nobar_bareng/model/top_rated.dart';
import 'package:nobar_bareng/model/upcoming.dart';
import 'package:nobar_bareng/repositories/movie_repository.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;

  const sampleMovie = MovieResult(
    adult: false,
    genreIds: [28],
    id: 1,
    originalLanguage: OriginalLanguage.en,
    originalLanguageCode: 'en',
    originalTitle: 'Dune',
    overview: 'Desert planet',
    popularity: 100.0,
    title: 'Dune',
    video: false,
    voteAverage: 8.5,
    voteCount: 500,
  );

  const sampleMovie2 = MovieResult(
    adult: false,
    genreIds: [28],
    id: 2,
    originalLanguage: OriginalLanguage.en,
    originalLanguageCode: 'en',
    originalTitle: 'Dune: Part Two',
    overview: 'Sequel',
    popularity: 150.0,
    title: 'Dune: Part Two',
    video: false,
    voteAverage: 8.9,
    voteCount: 800,
  );

  setUp(() {
    repository = MockMovieRepository();
  });

  group('HomeCubit', () {
    blocTest<HomeCubit, HomeState>(
      'emits [loading, loaded] when loadHome succeeds',
      build: () {
        when(() => repository.getNowPlaying()).thenAnswer(
          (_) async => const NowPlaying(
            page: 1,
            results: [sampleMovie],
            totalPages: 1,
            totalResults: 1,
          ),
        );
        when(() => repository.getPopular()).thenAnswer(
          (_) async => const Popular(
            page: 1,
            results: [sampleMovie],
            totalPages: 1,
            totalResults: 1,
          ),
        );
        when(() => repository.getTopRated()).thenAnswer(
          (_) async => const TopRated(
            page: 1,
            results: [sampleMovie],
            totalPages: 1,
            totalResults: 1,
          ),
        );
        when(() => repository.getUpcoming()).thenAnswer(
          (_) async => const Upcoming(
            page: 1,
            results: [sampleMovie],
            totalPages: 1,
            totalResults: 1,
          ),
        );
        when(() => repository.getGenres()).thenAnswer(
          (_) async => const MovieList(
            genres: [Genre(id: 28, name: 'Action')],
          ),
        );
        return HomeCubit(repository);
      },
      act: (cubit) => cubit.loadHome(),
      expect: () => [
        const HomeState(status: HomeStatus.loading),
        const HomeState(
          status: HomeStatus.loaded,
          nowPlaying: [sampleMovie],
          popular: [sampleMovie],
          topRated: [sampleMovie],
          upcoming: [sampleMovie],
          genres: [Genre(id: 28, name: 'Action')],
        ),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'emits [loading, error] when loadHome fails',
      build: () {
        when(() => repository.getNowPlaying()).thenThrow(Exception('Network down'));
        when(() => repository.getPopular()).thenAnswer(
          (_) async => const Popular(page: 1, results: [], totalPages: 1, totalResults: 0),
        );
        when(() => repository.getTopRated()).thenAnswer(
          (_) async => const TopRated(page: 1, results: [], totalPages: 1, totalResults: 0),
        );
        when(() => repository.getUpcoming()).thenAnswer(
          (_) async => const Upcoming(page: 1, results: [], totalPages: 1, totalResults: 0),
        );
        when(() => repository.getGenres()).thenAnswer(
          (_) async => const MovieList(genres: []),
        );
        return HomeCubit(repository);
      },
      act: (cubit) => cubit.loadHome(),
      expect: () => [
        const HomeState(status: HomeStatus.loading),
        isA<HomeState>()
            .having((s) => s.status, 'status', HomeStatus.error)
            .having((s) => s.errorMessage, 'errorMessage', contains('Network down')),
      ],
    );

    blocTest<HomeCubit, HomeState>(
      'selectGenre filters via discoverMovies and clears when null',
      build: () {
        when(() => repository.discoverMovies(withGenres: [28])).thenAnswer(
          (_) async => const Movie(
            page: 1,
            results: [sampleMovie],
            totalPages: 1,
            totalResults: 1,
          ),
        );
        return HomeCubit(repository);
      },
      act: (cubit) async {
        await cubit.selectGenre(28);
        await cubit.selectGenre(null);
      },
      expect: () => [
        const HomeState(selectedGenreId: 28, isFiltering: true),
        const HomeState(
          selectedGenreId: 28,
          filteredMovies: [sampleMovie],
          isFiltering: false,
        ),
        const HomeState(
          selectedGenreId: null,
          filteredMovies: [],
          isFiltering: false,
        ),
      ],
    );
  });

  group('DiscoverCubit', () {
    blocTest<DiscoverCubit, DiscoverState>(
      'searches movies and loads more pages',
      build: () {
        when(() => repository.searchMovies(query: 'Dune', page: 1)).thenAnswer(
          (_) async => const Movie(
            page: 1,
            results: [sampleMovie],
            totalPages: 2,
            totalResults: 2,
          ),
        );
        when(() => repository.searchMovies(query: 'Dune', page: 2)).thenAnswer(
          (_) async => const Movie(
            page: 2,
            results: [sampleMovie2],
            totalPages: 2,
            totalResults: 2,
          ),
        );
        return DiscoverCubit(repository);
      },
      act: (cubit) async {
        await cubit.searchMovies('Dune');
        await cubit.loadMore();
      },
      expect: () => [
        const DiscoverState(status: DiscoverStatus.loading, query: 'Dune'),
        const DiscoverState(
          status: DiscoverStatus.loaded,
          query: 'Dune',
          movies: [sampleMovie],
          currentPage: 1,
          totalPages: 2,
        ),
        const DiscoverState(
          status: DiscoverStatus.loadingMore,
          query: 'Dune',
          movies: [sampleMovie],
          currentPage: 1,
          totalPages: 2,
        ),
        const DiscoverState(
          status: DiscoverStatus.loaded,
          query: 'Dune',
          movies: [sampleMovie, sampleMovie2],
          currentPage: 2,
          totalPages: 2,
        ),
      ],
    );
  });

  group('MovieDetailCubit', () {
    const details = MovieDetails(
      adult: false,
      budget: 1000,
      genres: [Genre(id: 878, name: 'Sci-Fi')],
      id: 1,
      originCountry: ['US'],
      originalLanguage: 'en',
      originalTitle: 'Dune',
      overview: 'Epic sci-fi',
      popularity: 100,
      productionCompanies: [
        ProductionCompany(id: 1, name: 'Legendary', originCountry: 'US'),
      ],
      productionCountries: [],
      revenue: 5000,
      runtime: 155,
      spokenLanguages: [],
      status: 'Released',
      tagline: 'Fear is the mind-killer.',
      title: 'Dune',
      video: false,
      voteAverage: 8.5,
      voteCount: 500,
    );

    const images = MovieImages(backdrops: [], id: 1, logos: [], posters: []);
    const videos = MovieVideos(
      id: 1,
      results: [
        VideoResult(
          name: 'Main Trailer',
          key: 'n9xhJrPXop4',
          site: 'YouTube',
          size: 1080,
          type: VideoType.trailer,
          official: true,
          id: 'v1',
        ),
      ],
    );

    blocTest<MovieDetailCubit, MovieDetailState>(
      'emits [loading, loaded] on success',
      build: () {
        when(() => repository.getMovieDetails(1)).thenAnswer((_) async => details);
        when(() => repository.getMovieImages(1)).thenAnswer((_) async => images);
        when(() => repository.getMovieVideos(1)).thenAnswer((_) async => videos);
        return MovieDetailCubit(repository);
      },
      act: (cubit) => cubit.loadMovieDetail(1),
      expect: () => [
        const MovieDetailState(status: MovieDetailStatus.loading),
        MovieDetailState(
          status: MovieDetailStatus.loaded,
          details: details,
          images: images,
          videos: videos.results,
        ),
      ],
    );

    blocTest<MovieDetailCubit, MovieDetailState>(
      'emits [loading, error] when detail fetch fails',
      build: () {
        when(() => repository.getMovieDetails(1)).thenThrow(Exception('404'));
        when(() => repository.getMovieImages(1)).thenAnswer((_) async => images);
        when(() => repository.getMovieVideos(1)).thenAnswer((_) async => videos);
        return MovieDetailCubit(repository);
      },
      act: (cubit) => cubit.loadMovieDetail(1),
      expect: () => [
        const MovieDetailState(status: MovieDetailStatus.loading),
        isA<MovieDetailState>()
            .having((s) => s.status, 'status', MovieDetailStatus.error),
      ],
    );
  });
}
