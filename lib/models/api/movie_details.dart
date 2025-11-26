import 'package:json_annotation/json_annotation.dart';
import '../../utils/constants.dart';
import 'genre.dart';

part 'movie_details.g.dart';

@JsonSerializable()
class MovieDetails {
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
  final int? runtime;
  final List<Genre>? genres;
  @JsonKey(name: 'production_companies')
  final List<ProductionCompany>? productionCompanies;

  MovieDetails({
    required this.id,
    required this.title,
    this.overview,
    this.posterPath,
    this.backdropPath,
    this.releaseDate,
    this.voteAverage,
    this.voteCount,
    this.popularity,
    this.runtime,
    this.genres,
    this.productionCompanies,
  });

  factory MovieDetails.fromJson(Map<String, dynamic> json) =>
      _$MovieDetailsFromJson(json);

  Map<String, dynamic> toJson() => _$MovieDetailsToJson(this);

  String get posterUrl {
    if (posterPath == null) return '';
    return '${AppConstants.imageBaseUrl}$posterPath';
  }

  String get backdropUrl {
    if (backdropPath == null) return '';
    return '${AppConstants.imageBaseUrlOriginal}$backdropPath';
  }
}

@JsonSerializable()
class ProductionCompany {
  final int id;
  final String name;
  @JsonKey(name: 'logo_path')
  final String? logoPath;

  ProductionCompany({
    required this.id,
    required this.name,
    this.logoPath,
  });

  factory ProductionCompany.fromJson(Map<String, dynamic> json) =>
      _$ProductionCompanyFromJson(json);

  Map<String, dynamic> toJson() => _$ProductionCompanyToJson(this);
}

