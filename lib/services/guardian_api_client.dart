// File: lib/services/guardian_api_client.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/article_model.dart';

class GuardianApiClient {
  final String _apiKey = 'e3d6b1ce-e86d-4fbb-988e-c589a9164dd5';
  final String _baseUrl = 'https://content.guardianapis.com/search';

  Future<List<Article>> fetchNews(String query) async {
    final url =
        '$_baseUrl?q=$query&api-key=$_apiKey&show-fields=thumbnail,trailText';

    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final results = data['response']['results'] as List;
      return results.map((json) => Article.fromGuardianJson(json)).toList();
    } else {
      throw Exception('Failed to load news from The Guardian');
    }
  }
}
