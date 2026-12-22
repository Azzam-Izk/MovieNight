import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:nobar_bareng/config/env_config.dart';
import 'package:nobar_bareng/services/tmdb_api_client.dart';

class MockHttpClientAdapter extends Mock implements HttpClientAdapter {}

class FakeRequestOptions extends Fake implements RequestOptions {}

void main() {
  late MockHttpClientAdapter adapter;
  late Dio dio;
  late TmdbApiClient client;

  setUpAll(() {
    registerFallbackValue(FakeRequestOptions());
  });

  setUp(() {
    adapter = MockHttpClientAdapter();
    dio = Dio(BaseOptions(baseUrl: EnvConfig.baseUrl))
      ..httpClientAdapter = adapter;
    client = TmdbApiClient(dio: dio);
    EnvConfig.setTestEnv({
      'TMDB_READ_ACCESS_TOKEN': 'test_bearer_token',
      'TMDB_API_KEY': 'test_api_key',
    });
  });

  tearDown(() {
    EnvConfig.setTestEnv(null);
  });

  ResponseBody jsonResponse(Map<String, dynamic> data, {int status = 200}) {
    return ResponseBody.fromString(
      jsonEncode(data),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  Map<String, dynamic> pagedMovieJson() => {
        'page': 1,
        'results': [
          {
            'id': 1,
            'title': 'Inception',
            'overview': 'Dream heist',
            'poster_path': '/p.jpg',
            'backdrop_path': '/b.jpg',
            'vote_average': 8.8,
            'vote_count': 1000,
            'release_date': '2010-07-16',
          }
        ],
        'total_pages': 3,
        'total_results': 30,
      };

  group('EnvConfig', () {
    test('reads credentials from env map and builds image URLs', () {
      expect(EnvConfig.tmdbReadAccessToken, 'test_bearer_token');
      expect(EnvConfig.tmdbApiKey, 'test_api_key');
      expect(EnvConfig.isConfigured, isTrue);
      expect(
        EnvConfig.posterUrl('/abc.jpg'),
        'https://image.tmdb.org/t/p/w500/abc.jpg',
      );
      expect(
        EnvConfig.backdropUrl('xyz.jpg'),
        'https://image.tmdb.org/t/p/w1280/xyz.jpg',
      );
      expect(EnvConfig.posterUrl(null), isNull);
      expect(EnvConfig.backdropUrl('  '), isNull);
    });
  });

  group('TmdbApiClient authentication & error handling', () {
    test('sends Authorization Bearer header when TMDB_READ_ACCESS_TOKEN is present', () async {
      RequestOptions? captured;
      when(() => adapter.fetch(any(), any(), any())).thenAnswer((inv) async {
        captured = inv.positionalArguments[0] as RequestOptions;
        return jsonResponse(pagedMovieJson());
      });

      await client.getNowPlaying();

      expect(captured?.headers['Authorization'], 'Bearer test_bearer_token');
      expect(captured?.queryParameters.containsKey('api_key'), isFalse);
    });

    test('falls back to api_key query param when token is missing', () async {
      EnvConfig.setTestEnv({'TMDB_API_KEY': 'fallback_key'});
      RequestOptions? captured;
      when(() => adapter.fetch(any(), any(), any())).thenAnswer((inv) async {
        captured = inv.positionalArguments[0] as RequestOptions;
        return jsonResponse(pagedMovieJson());
      });

      await client.getPopular();

      expect(captured?.headers['Authorization'], isNull);
      expect(captured?.queryParameters['api_key'], 'fallback_key');
    });

    test('throws TmdbApiException when no credentials are configured', () async {
      EnvConfig.setTestEnv({});

      expect(
        () => client.getNowPlaying(),
        throwsA(isA<TmdbApiException>()),
      );
    });

    test('throws TmdbApiException with statusCode on TMDB error response', () async {
      when(() => adapter.fetch(any(), any(), any())).thenAnswer((inv) async {
        return jsonResponse(
          {'status_message': 'Invalid API key'},
          status: 401,
        );
      });

      expect(
        () => client.getNowPlaying(),
        throwsA(
          isA<TmdbApiException>()
              .having((e) => e.statusCode, 'statusCode', 401)
              .having((e) => e.message, 'message', 'Invalid API key'),
        ),
      );
    });
  });

  group('TmdbApiClient all 10 endpoints', () {
    test('calls all 10 TMDB endpoints and parses responses', () async {
      final requestedPaths = <String>[];
      when(() => adapter.fetch(any(), any(), any())).thenAnswer((inv) async {
        final opts = inv.positionalArguments[0] as RequestOptions;
        requestedPaths.add(opts.path);

        if (opts.path == '/genre/movie/list') {
          return jsonResponse({
            'genres': [
              {'id': 28, 'name': 'Action'},
            ],
          });
        }
        if (opts.path == '/movie/42') {
          return jsonResponse({
            'id': 42,
            'title': 'Detail Movie',
            'overview': 'Overview',
            'status': 'Released',
            'tagline': 'Tag',
            'budget': 1000,
            'revenue': 2000,
            'runtime': 120,
            'vote_average': 7.5,
            'vote_count': 50,
            'genres': [],
            'production_companies': [],
            'production_countries': [],
            'spoken_languages': [],
          });
        }
        if (opts.path == '/movie/42/images') {
          return jsonResponse({
            'id': 42,
            'backdrops': [
              {'file_path': '/bd.jpg', 'width': 1920, 'height': 1080},
            ],
            'posters': [],
            'logos': [],
          });
        }
        if (opts.path == '/movie/42/videos') {
          return jsonResponse({
            'id': 42,
            'results': [
              {
                'id': 'v1',
                'name': 'Trailer',
                'key': 'xyz',
                'site': 'YouTube',
                'size': 1080,
                'type': 'Trailer',
                'official': true,
              },
            ],
          });
        }
        return jsonResponse(pagedMovieJson());
      });

      final nowPlaying = await client.getNowPlaying();
      final popular = await client.getPopular();
      final topRated = await client.getTopRated();
      final upcoming = await client.getUpcoming();
      final genres = await client.getGenres();
      final searched = await client.searchMovies(query: 'Inception');
      final discovered = await client.discoverMovies(withGenres: [28], page: 2);
      final details = await client.getMovieDetails(42);
      final images = await client.getMovieImages(42);
      final videos = await client.getMovieVideos(42);

      expect(nowPlaying.results.single.title, 'Inception');
      expect(popular.results, hasLength(1));
      expect(topRated.results, hasLength(1));
      expect(upcoming.results, hasLength(1));
      expect(genres.genres.single.name, 'Action');
      expect(searched.results, hasLength(1));
      expect(discovered.results, hasLength(1));
      expect(details.title, 'Detail Movie');
      expect(images.backdrops.single.filePath, '/bd.jpg');
      expect(videos.results.single.key, 'xyz');

      expect(requestedPaths, [
        '/movie/now_playing',
        '/movie/popular',
        '/movie/top_rated',
        '/movie/upcoming',
        '/genre/movie/list',
        '/search/movie',
        '/discover/movie',
        '/movie/42',
        '/movie/42/images',
        '/movie/42/videos',
      ]);
    });
  });
}
