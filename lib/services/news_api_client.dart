// File: lib/services/news_api_client.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';

class NewsApiClient {
  final String _apiKey = '7d695eef006f444da102d1b0c229290a';
  final String _baseUrl = 'https://newsapi.org/v2/everything';

  Future<List<Article>> fetchNews(String query) async {
    if (_apiKey == 'YOUR_NEWSAPI_KEY') {
      throw Exception('Please provide your NewsAPI key');
    }

    final url = '$_baseUrl?q=$query&sortBy=publishedAt&apiKey=$_apiKey';

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final articlesJson = data['articles'] as List;
      return articlesJson.map((json) => Article.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load news from NewsAPI');
    }
  }
}
