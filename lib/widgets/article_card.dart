// File: lib/widgets/article_card.dart
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:news_reader_app/providers/news_provider.dart';
import 'package:provider/provider.dart';
import '../models/article_model.dart';
import '../screens/details_screen.dart';

class ArticleCard extends StatelessWidget {
  final Article article;
  const ArticleCard({super.key, required this.article});

  @override
  Widget build(BuildContext context) {
    final heroTagImage = 'image-${article.url}';
    final heroTagTitle = 'title-${article.url}';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => DetailsScreen(article: article)),
        );
      },
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          // --- THE FIX ---
          // IntrinsicHeight forces the Row's children to have the same height,
          // giving the inner Column a bounded height. This allows the Spacer
          // inside the Column to work correctly without causing an overflow.
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: heroTagImage,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8.0),
                    child: CachedNetworkImage(
                      imageUrl: article.urlToImage ?? '',
                      width: 100,
                      height: 100,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                          Container(color: Colors.grey[300]),
                      errorWidget: (context, url, error) => Container(
                          width: 100,
                          height: 100,
                          color: Colors.grey[300],
                          child: const Icon(Icons.image, color: Colors.grey)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Hero(
                        tag: heroTagTitle,
                        child: Material(
                          color: Colors.transparent,
                          child: Text(
                            article.title,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      // This Spacer now works perfectly because IntrinsicHeight gave its parent Column a fixed height.
                      const Spacer(),
                      Consumer<NewsProvider>(
                        builder: (context, provider, child) {
                          return Row(
                            children: [
                              Flexible(
                                child: Text(
                                  article.sourceName,
                                  style: Theme.of(context).textTheme.bodySmall,
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                ),
                              ),
                              const Spacer(), // Pushes icon to the right
                              FutureBuilder<bool>(
                                future: provider.isArticleSaved(article.url),
                                builder: (context, snapshot) {
                                  final isSaved = snapshot.data ?? false;
                                  return IconButton(
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(),
                                    icon: Icon(
                                      isSaved
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                      size: 20,
                                    ),
                                    onPressed: () {
                                      provider.toggleSavedArticle(article);
                                    },
                                  );
                                },
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
