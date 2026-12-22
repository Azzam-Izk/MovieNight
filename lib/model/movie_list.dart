import 'package:equatable/equatable.dart';
import 'movie_common.dart';

class MovieList extends Equatable {
  const MovieList({required this.genres});

  final List<Genre> genres;

  factory MovieList.fromJson(Map<String, dynamic> json) {
    final rawGenres = json['genres'];
    return MovieList(
      genres: rawGenres is List
          ? rawGenres
              .whereType<Map<String, dynamic>>()
              .map(Genre.fromJson)
              .toList()
          : const <Genre>[],
    );
  }

  Map<String, dynamic> toJson() => {
        'genres': genres.map((e) => e.toJson()).toList(),
      };

  @override
  List<Object?> get props => [genres];
}

class Genre extends Equatable {
  const Genre({
    required this.id,
    required this.name,
  });

  final int id;
  final String name;

  factory Genre.fromJson(Map<String, dynamic> json) {
    return Genre(
      id: parseInt(json['id']),
      name: (json['name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
      };

  @override
  List<Object?> get props => [id, name];
}
