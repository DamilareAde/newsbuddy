// File: lib/screens/details_screen.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import 'package:news_reader_app/providers/news_provider.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/article_model.dart';

class DetailsScreen extends StatelessWidget {
  final Article article;
  const DetailsScreen({super.key, required this.article});

  String _formatDate(String dateString) {
    if (dateString.isEmpty) return 'No date';
    try {
      final dateTime = DateTime.parse(dateString);
      return DateFormat.yMMMMd().add_jm().format(dateTime);
    } catch (e) {
      return dateString;
    }
  }

  @override
  Widget build(BuildContext context) {
    final heroTagImage = 'image-${article.url}';
    final heroTagTitle = 'title-${article.url}';

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250.0,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: heroTagImage,
                child: CachedNetworkImage(
                  imageUrl: article.urlToImage ?? '',
                  fit: BoxFit.cover,
                  errorWidget: (context, url, error) => Container(
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.image, color: Colors.grey)),
                ),
              ),
            ),
            actions: [
              // --- FIX ---
              // Wrapping the FutureBuilder in a Consumer ensures the UI
              // rebuilds instantly when the list of saved articles changes.
              Consumer<NewsProvider>(
                builder: (context, provider, child) {
                  return FutureBuilder<bool>(
                    future: provider.isArticleSaved(article.url),
                    builder: (context, snapshot) {
                      final isSaved = snapshot.data ?? false;
                      return IconButton(
                        icon: Icon(
                            isSaved ? Icons.bookmark : Icons.bookmark_border),
                        onPressed: () {
                          provider.toggleSavedArticle(article);
                          // No need to manually trigger a rebuild here anymore
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Hero(
                    tag: heroTagTitle,
                    child: Material(
                      color: Colors.transparent,
                      child: Text(article.title,
                          style: Theme.of(context).textTheme.titleLarge),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${article.sourceName} • ${_formatDate(article.publishedAt)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    article.description ?? 'No content available.',
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton.icon(
                    onPressed: () async {
                      final uri = Uri.parse(article.url);
                      if (await canLaunchUrl(uri)) {
                        await launchUrl(uri);
                      }
                    },
                    icon: const Icon(Icons.open_in_browser),
                    label: const Text('Read Full Article'),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
