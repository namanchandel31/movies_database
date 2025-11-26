import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/api/movie_response.dart';
import '../models/api/movie_details.dart';
import '../utils/constants.dart';

part 'tmdb_service.g.dart';

@RestApi(baseUrl: AppConstants.baseUrl)
abstract class TMDBService {
  factory TMDBService(Dio dio, {String baseUrl}) = _TMDBService;

  @GET('/trending/movie/day')
  Future<MovieResponse> getTrendingMovies(
    @Query('api_key') String apiKey,
    @Query('page') int page,
  );

  @GET('/movie/now_playing')
  Future<MovieResponse> getNowPlayingMovies(
    @Query('api_key') String apiKey,
    @Query('page') int page,
  );

  @GET('/search/movie')
  Future<MovieResponse> searchMovies(
    @Query('api_key') String apiKey,
    @Query('query') String query,
    @Query('page') int page,
  );

  @GET('/movie/{id}')
  Future<MovieDetails> getMovieDetails(
    @Path('id') int id,
    @Query('api_key') String apiKey,
  );
}

