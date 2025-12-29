// File: lib/screens/feed_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/news_provider.dart';
import '../screens/search_screen.dart'; // <-- Import the new screen
import '../widgets/article_card.dart';
import '../widgets/shimmer_loading.dart';

class FeedScreen extends StatelessWidget {
  const FeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Feed'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            // --- UPDATED ---
            // Navigate to the new SearchScreen with a custom animation
            onPressed: () {
              Navigator.of(context).push(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      const SearchScreen(),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    // This creates the slide-up animation
                    const begin = Offset(0.0, 1.0);
                    const end = Offset.zero;
                    const curve = Curves.ease;
                    var tween = Tween(begin: begin, end: end)
                        .chain(CurveTween(curve: curve));
                    return SlideTransition(
                      position: animation.drive(tween),
                      child: child,
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
      body: Consumer<NewsProvider>(
        builder: (context, newsProvider, child) {
          String lastUpdated = newsProvider.lastFetched != null
              ? 'Last updated: ${DateFormat.jm().format(newsProvider.lastFetched!)}'
              : '';

          return Column(
            children: [
              if (lastUpdated.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(lastUpdated,
                      style: Theme.of(context).textTheme.bodySmall),
                ),
              Expanded(
                child: RefreshIndicator(
                  onRefresh: () => newsProvider.fetchNews(),
                  child: _buildArticleList(context, newsProvider),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildArticleList(BuildContext context, NewsProvider provider) {
    if (provider.isLoading && provider.articles.isEmpty) {
      return const ShimmerLoading();
    }
    if (provider.errorMessage != null && provider.articles.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text('Error: ${provider.errorMessage}',
              textAlign: TextAlign.center),
        ),
      );
    }
    if (provider.articles.isEmpty) {
      return const Center(child: Text('No articles found.'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(8.0),
      itemCount: provider.articles.length,
      itemBuilder: (context, index) {
        final article = provider.articles[index];
        return ArticleCard(article: article);
      },
    );
  }
}
