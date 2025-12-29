// File: lib/services/news_service.dart
import '../models/article_model.dart';
import 'guardian_api_client.dart';
import 'news_api_client.dart';

class NewsService {
  final NewsApiClient _newsApiClient = NewsApiClient();
  final GuardianApiClient _guardianApiClient = GuardianApiClient();

  Future<List<Article>> fetchNews({required String query}) async {
    // We will try to fetch from both sources and handle errors gracefully.
    final results = await Future.wait([
      // If a client fails, catch the error and return an empty list for that source.
      _newsApiClient.fetchNews(query).catchError((_) => <Article>[]),
      _guardianApiClient.fetchNews(query).catchError((_) => <Article>[]),
    ]);

    // Combine the successful results into a single list.
    final allArticles = results.expand((articles) => articles).toList();

    // If, after trying both sources, our list is still empty, something went wrong.
    if (allArticles.isEmpty) {
      // This is a more specific error that the user will see on the screen.
      throw Exception(
          'Could not fetch news from any source. Check API keys and network connection.');
    }

    // Sort the combined list by date, with the newest articles first.
    allArticles.sort((a, b) => b.publishedAt.compareTo(a.publishedAt));

    return allArticles;
  }
}
