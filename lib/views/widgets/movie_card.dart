import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../../models/api/movie.dart' as api;
import '../../utils/genre_helper.dart';

class MovieCard extends StatelessWidget {
  final api.Movie movie;
  final VoidCallback onTap;

  const MovieCard({
    super.key,
    required this.movie,
    required this.onTap,
  });

  int _getStarCount(double? rating) {
    if (rating == null) return 0;
    // Convert 0-10 rating to 0-5 stars
    return (rating / 2).round().clamp(0, 5);
  }

  @override
  Widget build(BuildContext context) {
    final starCount = _getStarCount(movie.voteAverage);
    final genreText = GenreHelper.getGenreNames(movie.genreIds);

    return Card(
      elevation: 0,
      color: const Color(0xFF2A2A2A),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Poster
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              child: AspectRatio(
                aspectRatio: 2 / 3,
                child: movie.posterPath != null
                    ? CachedNetworkImage(
                        imageUrl: movie.posterUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (context, url) => Container(
                          color: const Color(0xFF2A2A2A),
                          width: double.infinity,
                          child: const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF4CAF50),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: const Color(0xFF2A2A2A),
                          width: double.infinity,
                          child: const Icon(Icons.movie, size: 48, color: Colors.grey),
                        ),
                      )
                    : Container(
                        color: const Color(0xFF2A2A2A),
                        width: double.infinity,
                        child: const Icon(Icons.movie, size: 48, color: Colors.grey),
                      ),
              ),
            ),
            // Title, Genre and Rating
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    movie.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (genreText.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      genreText,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 8),
                  // Star Rating
                  Row(
                    children: List.generate(5, (index) {
                      return Icon(
                        index < starCount ? Icons.star : Icons.star_border,
                        size: 16,
                        color: index < starCount 
                            ? const Color(0xFF4CAF50) 
                            : Colors.grey,
                      );
                    }),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

