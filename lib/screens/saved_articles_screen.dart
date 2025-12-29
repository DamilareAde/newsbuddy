// File: lib/screens/saved_articles_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/news_provider.dart';
import '../widgets/article_card.dart';

// --- FIX: Converted to a StatefulWidget ---
class SavedArticlesScreen extends StatefulWidget {
  const SavedArticlesScreen({super.key});

  @override
  State<SavedArticlesScreen> createState() => _SavedArticlesScreenState();
}

class _SavedArticlesScreenState extends State<SavedArticlesScreen> {
  // --- FIX: The data fetching logic is moved to initState ---
  @override
  void initState() {
    super.initState();
    // This is the correct place to call one-time setup functions.
    // We use addPostFrameCallback to ensure the context is available.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NewsProvider>(context, listen: false).fetchSavedArticles();
    });
  }

  @override
  Widget build(BuildContext context) {
    // The problematic line has been removed from here.

    return Scaffold(
      appBar: AppBar(
        title: const Text('Saved Articles'),
      ),
      body: Consumer<NewsProvider>(
        builder: (context, newsProvider, child) {
          if (newsProvider.savedArticles.isEmpty) {
            return const Center(
              child: Text(
                'You have no saved articles.\nTap the bookmark icon on an article to save it.',
                textAlign: TextAlign.center,
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: newsProvider.savedArticles.length,
            itemBuilder: (context, index) {
              final article = newsProvider.savedArticles[index];
              return ArticleCard(article: article);
            },
          );
        },
      ),
    );
  }
}
