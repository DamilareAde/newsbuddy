// File: lib/api/news_service.dart

// Import necessary packages.
// 'dart:convert' is for decoding the JSON response from the server.
// 'http' is the package used to make network requests.
// 'article_model.dart' is our custom data model to structure the news data.
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:news_reader_app/models/article_model.dart';

/// Service class responsible for all communication with the NewsAPI.
class NewsService {
  // IMPORTANT: This is where you must paste your personal API key from newsapi.org
  // The app will not work without a valid key.
  final String _apiKey = '7d695eef006f444da102d1b0c229290a';

  // The base URL for all NewsAPI endpoints.
  final String _baseUrl = 'https://newsapi.org/v2';

  /// Fetches a list of news articles.
  ///
  /// Takes an optional [query] parameter.
  /// - If [query] is provided, it searches for articles matching the query.
  /// - If [query] is null or empty, it fetches the top headlines for the US.
  Future<List<Article>> fetchNews({String? query}) async {
    String url;

    if (query != null && query.isNotEmpty) {
      // Build the URL for searching articles with the user's query.
      // We sort by "popularity" to get the most relevant results first.
      url = '$_baseUrl/everything?q=$query&sortBy=popularity&apiKey=$_apiKey';
    } else {
      // Build the URL for fetching top headlines in the US.
      // You could change 'us' to another country code if you wish.
      url =
          '$_baseUrl/top-headlines?country=us&category=general&apiKey=$_apiKey';
    }

    // Use a try-catch block to handle potential network errors,
    // like no internet connection.
    try {
      // Send the GET request to the constructed URL and wait for the response.
      final response = await http.get(Uri.parse(url));

      // Check if the request was successful (status code 200 means "OK").
      if (response.statusCode == 200) {
        // Decode the JSON response body into a Dart Map.
        final Map<String, dynamic> data = json.decode(response.body);

        // The NewsAPI response has a 'status' field. We check if it's 'ok'.
        if (data['status'] == 'ok') {
          // Extract the list of articles from the JSON data.
          final List<dynamic> articlesJson = data['articles'];

          // Map the raw JSON list into a List<Article> using our model's
          // fromJson factory constructor.
          // We also filter out any articles that NewsAPI marks as "[Removed]"
          // to keep our list clean.
          return articlesJson
              .map((json) => Article.fromJson(json))
              .where((article) => article.title != '[Removed]')
              .toList();
        } else {
          // If the API status is not 'ok', throw an error with the message from the API.
          throw Exception('API Error: ${data['message']}');
        }
      } else {
        // If the HTTP status code is not 200, the request failed.
        throw Exception(
            'Failed to load news. Status code: ${response.statusCode}');
      }
    } catch (e) {
      // If any other error occurs (e.g., no internet), rethrow it so the
      // calling code (NewsProvider) can handle it.
      throw Exception('Failed to connect to the server: $e');
    }
  }
}
