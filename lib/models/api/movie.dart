import 'package:json_annotation/json_annotation.dart';
import '../../utils/constants.dart';

part 'movie.g.dart';

@JsonSerializable()
class Movie {
  final int id;
  final String title;
  final String? overview;
  @JsonKey(name: 'poster_path')
  final String? posterPath;
  @JsonKey(name: 'backdrop_path')
  final String? backdropPath;
  @JsonKey(name: 'release_date')
  final String? releaseDate;
  @JsonKey(name: 'vote_average')
  final double? voteAverage;
  @JsonKey(name: 'vote_count')
  final int? voteCount;
  final double? popularity;
  @JsonKey(name: 'genre_ids')
  final List<int>? genreIds;

  Movie({
    required this.id,
    required this.title,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.voteAverage,
    this.voteCount,
    this.popularity,
    this.genreIds,
  });

  factory Movie.fromJson(Map<String, dynamic> json) => _$MovieFromJson(json);

  Map<String, dynamic> toJson() => _$MovieToJson(this);

  String get posterUrl {
    if (posterPath == null) return '';
    return '${AppConstants.imageBaseUrl}$posterPath';
  }

  String get backdropUrl {
    if (backdropPath == null) return '';
    return '${AppConstants.imageBaseUrlOriginal}$backdropPath';
  }
}

