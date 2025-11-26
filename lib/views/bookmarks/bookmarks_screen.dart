import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/bookmarks_viewmodel.dart';
import '../../viewmodels/movie_details_viewmodel.dart';
import '../../repositories/movie_repository.dart';
import '../widgets/movie_card.dart';
import '../details/movie_details_screen.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BookmarksViewModel>().loadBookmarks();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A),
      appBar: AppBar(
        title: const Text('Bookmarked Movies'),
        backgroundColor: const Color(0xFF1A1A1A),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<BookmarksViewModel>().refresh();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => context.read<BookmarksViewModel>().refresh(),
        child: Consumer<BookmarksViewModel>(
          builder: (context, viewModel, child) {
            if (viewModel.isLoading && viewModel.bookmarkedMovies.isEmpty) {
              return const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFF4CAF50),
                ),
              );
            }

            if (viewModel.error != null && viewModel.bookmarkedMovies.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Error: ${viewModel.error}'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => viewModel.loadBookmarks(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              );
            }

            if (viewModel.bookmarkedMovies.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.bookmark_border, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'No bookmarked movies yet',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            return GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.55,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: viewModel.bookmarkedMovies.length,
              itemBuilder: (context, index) {
                final movie = viewModel.bookmarkedMovies[index];
                return MovieCard(
                  movie: movie,
                  onTap: () async {
                    final repository = context.read<MovieRepository>();
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ChangeNotifierProvider(
                          create: (_) => MovieDetailsViewModel(repository, movie.id),
                          child: MovieDetailsScreen(movieId: movie.id),
                        ),
                      ),
                    );
                    // Refresh bookmarks after returning from details
                    if (mounted) {
                      viewModel.refresh();
                    }
                  },
                );
              },
            );
          },
        ),
      ),
    );
  }
}

