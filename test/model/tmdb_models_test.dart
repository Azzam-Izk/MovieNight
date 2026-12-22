import 'package:flutter_test/flutter_test.dart';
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

void main() {
  Map<String, dynamic> sampleMovieJson({
    String? releaseDate = '2025-05-01',
    String? posterPath = '/poster.jpg',
    String? backdropPath = '/backdrop.jpg',
    String originalLanguage = 'en',
  }) =>
      {
        'adult': false,
        'backdrop_path': backdropPath,
        'genre_ids': [28, 12],
        'id': 101,
        'original_language': originalLanguage,
        'original_title': 'Sample Original',
        'overview': 'A thrilling test movie.',
        'popularity': 123.45,
        'poster_path': posterPath,
        'release_date': releaseDate,
        'title': 'Sample Movie',
        'video': false,
        'vote_average': 8.4,
        'vote_count': 420,
      };

  group('TMDB Models parsing & edge cases', () {
    test('NowPlaying & Upcoming parse dates and movie results safely', () {
      final nowPlaying = NowPlaying.fromJson({
        'dates': {'maximum': '2025-06-01', 'minimum': '2025-05-01'},
        'page': 1,
        'results': [sampleMovieJson()],
        'total_pages': 5,
        'total_results': 100,
      });

      expect(nowPlaying.page, 1);
      expect(nowPlaying.dates?.maximum, DateTime(2025, 6, 1));
      expect(nowPlaying.results.single.title, 'Sample Movie');

      final upcoming = Upcoming.fromJson({
        'dates': {'maximum': '', 'minimum': null},
        'page': 2,
        'results': [
          sampleMovieJson(
            releaseDate: '',
            posterPath: null,
            backdropPath: null,
            originalLanguage: 'xx_unknown',
          ),
        ],
        'total_pages': 3,
        'total_results': 50,
      });

      expect(upcoming.dates?.maximum, isNull);
      expect(upcoming.dates?.minimum, isNull);
      final item = upcoming.results.single;
      expect(item.releaseDate, isNull);
      expect(item.releaseYear, 'TBA');
      expect(item.posterPath, isNull);
      expect(item.backdropPath, isNull);
      expect(item.originalLanguage, OriginalLanguage.unknown);
    });

    test('Popular, TopRated, and Movie parse lists and handle empty results', () {
      final popular = Popular.fromJson({
        'page': 1,
        'results': [sampleMovieJson()],
        'total_pages': 2,
        'total_results': 20,
      });
      final topRated = TopRated.fromJson({
        'page': 1,
        'results': [sampleMovieJson()],
        'total_pages': 2,
        'total_results': 20,
      });
      final movie = Movie.fromJson({
        'page': 1,
        'results': null,
        'total_pages': 1,
        'total_results': 0,
      });

      expect(popular.results, hasLength(1));
      expect(topRated.results, hasLength(1));
      expect(movie.results, isEmpty);
    });

    test('MovieList parses genres', () {
      final list = MovieList.fromJson({
        'genres': [
          {'id': 28, 'name': 'Action'},
          {'id': 18, 'name': 'Drama'},
        ],
      });
      expect(list.genres, hasLength(2));
      expect(list.genres.first.name, 'Action');
    });

    test('MovieDetails handles nullable fields and empty release_date', () {
      final details = MovieDetails.fromJson({
        'adult': false,
        'backdrop_path': null,
        'belongs_to_collection': null,
        'budget': 150000000,
        'genres': [
          {'id': 878, 'name': 'Sci-Fi'},
        ],
        'homepage': '',
        'id': 999,
        'imdb_id': null,
        'origin_country': ['US'],
        'original_language': 'en',
        'original_title': 'Orbital',
        'overview': 'Deep space mission.',
        'popularity': 99.1,
        'poster_path': '/orbital.jpg',
        'production_companies': [
          {'id': 1, 'logo_path': null, 'name': 'Vodex Studios', 'origin_country': 'US'},
        ],
        'production_countries': [
          {'iso_3166_1': 'US', 'name': 'United States of America'},
        ],
        'release_date': '',
        'revenue': 500000000,
        'runtime': 134,
        'spoken_languages': [
          {'english_name': 'English', 'iso_639_1': 'en', 'name': 'English'},
        ],
        'status': 'Released',
        'tagline': 'Beyond the horizon.',
        'title': 'Orbital',
        'video': false,
        'vote_average': 8.7,
        'vote_count': 1200,
      });

      expect(details.backdropPath, isNull);
      expect(details.homepage, isNull);
      expect(details.releaseDate, isNull);
      expect(details.releaseYear, 'TBA');
      expect(details.formattedRuntime, '2h 14m');
      expect(details.productionCompanies.single.name, 'Vodex Studios');
    });

    test('MovieImages filters empty file_path and parses backdrops/posters/logos', () {
      final images = MovieImages.fromJson({
        'id': 999,
        'backdrops': [
          {
            'aspect_ratio': 1.778,
            'height': 1080,
            'iso_639_1': null,
            'file_path': '/bd1.jpg',
            'vote_average': 5.2,
            'vote_count': 10,
            'width': 1920,
          },
          {'file_path': ''},
        ],
        'posters': [
          {
            'aspect_ratio': 0.667,
            'height': 1500,
            'iso_639_1': 'en',
            'file_path': '/p1.jpg',
            'vote_average': 5.5,
            'vote_count': 12,
            'width': 1000,
          },
        ],
        'logos': [],
      });

      expect(images.backdrops, hasLength(1));
      expect(images.posters, hasLength(1));
      expect(images.logos, isEmpty);
    });

    test('MovieVideos handles known and unknown VideoType enum values', () {
      final videos = MovieVideos.fromJson({
        'id': 999,
        'results': [
          {
            'iso_639_1': 'en',
            'iso_3166_1': 'US',
            'name': 'Official Trailer',
            'key': 'dQw4w9WgXcQ',
            'site': 'YouTube',
            'size': 1080,
            'type': 'Trailer',
            'official': true,
            'published_at': '2025-04-01T12:00:00.000Z',
            'id': 'v1',
          },
          {
            'name': 'Special Look',
            'key': 'abc123',
            'site': 'YouTube',
            'size': 720,
            'type': 'SneakPeekCustom',
            'official': false,
            'id': 'v2',
          },
        ],
      });

      expect(videos.results, hasLength(2));
      expect(videos.results[0].type, VideoType.trailer);
      expect(videos.results[0].youtubeUrl, 'https://www.youtube.com/watch?v=dQw4w9WgXcQ');
      expect(videos.results[1].type, VideoType.unknown);
    });
  });
}
