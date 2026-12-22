import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nobar_bareng/cubit/discover/discover_cubit.dart';
import 'package:nobar_bareng/cubit/home/home_cubit.dart';
import 'package:nobar_bareng/cubit/movie_detail/movie_detail_cubit.dart';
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
import 'package:nobar_bareng/ui/screens/discover_screen.dart';
import 'package:nobar_bareng/ui/screens/home_screen.dart';
import 'package:nobar_bareng/ui/screens/movie_detail_screen.dart';
import 'package:nobar_bareng/ui/theme/vodex_theme.dart';

class MockMovieRepository extends Mock implements MovieRepository {}

void main() {
  late MockMovieRepository repository;

  const sampleMovie = MovieResult(
    adult: false,
    genreIds: [28],
    id: 10,
    originalLanguage: OriginalLanguage.en,
    originalLanguageCode: 'en',
    originalTitle: 'Interstellar',
    overview: 'Space exploration.',
    popularity: 200,
    title: 'Interstellar',
    video: false,
    voteAverage: 8.7,
    voteCount: 1500,
  );

  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    repository = MockMovieRepository();
  });

  void stubHomeSuccess() {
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
  }

  group('Movienight Widget Tests', () {
    testWidgets('HomeScreen renders Movienight branding and filters by genre', (tester) async {
      stubHomeSuccess();
      when(() => repository.discoverMovies(withGenres: [28])).thenAnswer(
        (_) async => const Movie(
          page: 1,
          results: [sampleMovie],
          totalPages: 1,
          totalResults: 1,
        ),
      );

      await tester.pumpWidget(
        RepositoryProvider<MovieRepository>.value(
          value: repository,
          child: MaterialApp(
            theme: VodexTheme.darkTheme,
            home: BlocProvider(
              create: (_) => HomeCubit(repository)..loadHome(),
              child: const HomeScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('MOVIENIGHT'), findsOneWidget);
      expect(find.text('Your next movie night'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      expect(find.text('Now Playing'), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);

      await tester.tap(find.text('Action'));
      await tester.pumpAndSettle();

      verify(() => repository.discoverMovies(withGenres: [28])).called(1);
    });

    testWidgets('HomeScreen shows error view and retries on Retry tap', (tester) async {
      when(() => repository.getNowPlaying()).thenThrow(Exception('API Error'));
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

      await tester.pumpWidget(
        RepositoryProvider<MovieRepository>.value(
          value: repository,
          child: MaterialApp(
            theme: VodexTheme.darkTheme,
            home: BlocProvider(
              create: (_) => HomeCubit(repository)..loadHome(),
              child: const HomeScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Retry'), findsOneWidget);

      stubHomeSuccess();
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Now Playing'), findsOneWidget);
    });

    testWidgets('DiscoverScreen searches movies by title', (tester) async {
      when(() => repository.getGenres()).thenAnswer(
        (_) async => const MovieList(genres: [Genre(id: 28, name: 'Action')]),
      );
      when(() => repository.discoverMovies(page: 1, withGenres: null)).thenAnswer(
        (_) async => const Movie(page: 1, results: [], totalPages: 1, totalResults: 0),
      );
      when(() => repository.searchMovies(query: 'Interstellar', page: 1)).thenAnswer(
        (_) async => const Movie(
          page: 1,
          results: [sampleMovie],
          totalPages: 1,
          totalResults: 1,
        ),
      );

      await tester.pumpWidget(
        RepositoryProvider<MovieRepository>.value(
          value: repository,
          child: MaterialApp(
            theme: VodexTheme.darkTheme,
            home: BlocProvider(
              create: (_) => DiscoverCubit(repository)..loadInitial(),
              child: const DiscoverScreen(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Interstellar');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Interstellar'), findsWidgets);
    });

    testWidgets('MovieDetailScreen displays details, trailer, and studio', (tester) async {
      when(() => repository.getMovieDetails(10)).thenAnswer(
        (_) async => const MovieDetails(
          adult: false,
          budget: 165000000,
          genres: [Genre(id: 878, name: 'Sci-Fi')],
          id: 10,
          originCountry: ['US'],
          originalLanguage: 'en',
          originalTitle: 'Interstellar',
          overview: 'A team of explorers travel through a wormhole.',
          popularity: 200,
          productionCompanies: [
            ProductionCompany(id: 1, name: 'Syncopy', originCountry: 'GB'),
          ],
          productionCountries: [],
          revenue: 700000000,
          runtime: 169,
          spokenLanguages: [],
          status: 'Released',
          tagline: 'Mankind was born on Earth.',
          title: 'Interstellar',
          video: false,
          voteAverage: 8.7,
          voteCount: 2000,
        ),
      );
      when(() => repository.getMovieImages(10)).thenAnswer(
        (_) async => const MovieImages(backdrops: [], id: 10, logos: [], posters: []),
      );
      when(() => repository.getMovieVideos(10)).thenAnswer(
        (_) async => const MovieVideos(
          id: 10,
          results: [
            VideoResult(
              name: 'Official Trailer',
              key: 'zSWdZVtXT7E',
              site: 'YouTube',
              size: 1080,
              type: VideoType.trailer,
              official: true,
              id: 'v1',
            ),
          ],
        ),
      );

      await tester.pumpWidget(
        RepositoryProvider<MovieRepository>.value(
          value: repository,
          child: MaterialApp(
            theme: VodexTheme.darkTheme,
            home: BlocProvider(
              create: (_) => MovieDetailCubit(repository)..loadMovieDetail(10),
              child: const MovieDetailScreen(movieId: 10),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Interstellar'), findsWidgets);
      expect(find.text('Syncopy'), findsOneWidget);
      expect(find.text('Official Trailer'), findsOneWidget);
      expect(find.text('2h 49m'), findsOneWidget);
    });
  });
}
