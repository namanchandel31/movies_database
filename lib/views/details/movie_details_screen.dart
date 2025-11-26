import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import '../../viewmodels/movie_details_viewmodel.dart';
import '../../utils/constants.dart';

class MovieDetailsScreen extends StatefulWidget {
  final int movieId;

  const MovieDetailsScreen({super.key, required this.movieId});

  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MovieDetailsViewModel>().loadMovieDetails();
    });
  }

  void _shareMovie() {
    final viewModel = context.read<MovieDetailsViewModel>();
    final movie = viewModel.movieDetails;
    if (movie != null) {
      final deepLink = '${AppConstants.deepLinkScheme}://${AppConstants.deepLinkHost}/${movie.id}';
      Share.share(
        deepLink,
        subject: movie.title,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<MovieDetailsViewModel>(
        builder: (context, viewModel, child) {
          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.error != null || viewModel.movieDetails == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${viewModel.error ?? "Movie not found"}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => viewModel.loadMovieDetails(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final movie = viewModel.movieDetails!;
          final dateFormat = DateFormat(AppConstants.displayDateFormat);
          String? releaseDate;
          if (movie.releaseDate != null && movie.releaseDate!.isNotEmpty) {
            try {
              final date = DateFormat(AppConstants.dateFormat).parse(movie.releaseDate!);
              releaseDate = dateFormat.format(date);
            } catch (e) {
              releaseDate = movie.releaseDate;
            }
          }

          return CustomScrollView(
            slivers: [
              // App Bar with Backdrop
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                leading: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                flexibleSpace: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Backdrop Image
                    movie.backdropPath != null
                        ? CachedNetworkImage(
                            imageUrl: movie.backdropUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey[300],
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey[300],
                            ),
                          )
                        : Container(color: Colors.grey[300]),
                    // Gradient overlay for better visibility
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      height: 120,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withOpacity(0.7),
                              Colors.black.withOpacity(0.3),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              // Content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title and Actions
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              movie.title,
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(
                              viewModel.isBookmarked
                                  ? Icons.bookmark
                                  : Icons.bookmark_border,
                            ),
                            onPressed: () async {
                              await viewModel.toggleBookmark();
                            },
                          ),
                          IconButton(
                            icon: const Icon(Icons.share),
                            onPressed: _shareMovie,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Rating and Release Date
                      Row(
                        children: [
                          if (movie.voteAverage != null) ...[
                            const Icon(Icons.star, color: Colors.amber, size: 20),
                            const SizedBox(width: 4),
                            Text(
                              movie.voteAverage!.toStringAsFixed(1),
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(width: 16),
                          ],
                          if (releaseDate != null)
                            Text(
                              releaseDate,
                              style: const TextStyle(fontSize: 16),
                            ),
                          if (movie.runtime != null) ...[
                            const SizedBox(width: 16),
                            Text(
                              '${movie.runtime} min',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Genres
                      if (movie.genres != null && movie.genres!.isNotEmpty) ...[
                        Wrap(
                          spacing: 8,
                          children: movie.genres!.map((genre) {
                            return Chip(
                              label: Text(genre.name),
                              labelStyle: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                              backgroundColor: const Color(0xFF2A2A2A),
                              side: const BorderSide(
                                color: Color(0xFF4CAF50),
                                width: 0.5,
                              ),
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 16),
                      ],
                      // Overview
                      Text(
                        'Overview',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        movie.overview ?? 'No overview available',
                        style: const TextStyle(fontSize: 16, height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

