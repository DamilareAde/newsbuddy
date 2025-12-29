// File: lib/providers/news_provider.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article_model.dart';
import '../services/database_helper.dart';
import '../services/news_service.dart';

class NewsProvider with ChangeNotifier {
  final NewsService _newsService = NewsService();
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // State for the main feed
  List<Article> _articles = [];
  bool _isLoading = true;
  String? _errorMessage;
  DateTime? _lastFetched;

  // --- NEW: State specifically for the search screen ---
  List<Article> _searchResults = [];
  bool _isSearching = false;

  // State for saved articles and preferences
  List<Article> _savedArticles = [];
  final List<String> _availableCategories = [
    'Technology',
    'Business',
    'Sports',
    'Science',
    'Health',
    'Entertainment'
  ];
  List<String> _selectedCategories = [];

  // Getters
  List<Article> get articles => _articles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  DateTime? get lastFetched => _lastFetched;
  List<Article> get savedArticles => _savedArticles;
  List<String> get availableCategories => _availableCategories;
  List<String> get selectedCategories => _selectedCategories;

  // --- NEW: Getters for search state ---
  List<Article> get searchResults => _searchResults;
  bool get isSearching => _isSearching;

  NewsProvider() {
    _loadPreferencesAndFetch();
  }

  Future<void> _loadPreferencesAndFetch() async {
    await _loadSelectedCategories();
    await fetchNews();
    await fetchSavedArticles();
  }

  Future<void> fetchNews() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      String query = _selectedCategories.isNotEmpty
          ? _selectedCategories.join(' OR ')
          : 'latest';
      _articles = await _newsService.fetchNews(query: query);
      _lastFetched = DateTime.now();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // --- UPDATED: Search method now updates its own state ---
  Future<void> searchNews(String query) async {
    _isSearching = true;
    notifyListeners();
    try {
      _searchResults = await _newsService.fetchNews(query: query);
    } catch (e) {
      // You could add a specific search error message here if desired
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  // --- NEW: Method to clear search results ---
  void clearSearch() {
    _searchResults = [];
    notifyListeners();
  }

  // ... (rest of the provider methods remain the same) ...
  Future<void> _loadSelectedCategories() async {
    final prefs = await SharedPreferences.getInstance();
    _selectedCategories = prefs.getStringList('selectedCategories') ?? [];
    notifyListeners();
  }

  Future<void> toggleCategory(String category) async {
    if (_selectedCategories.contains(category)) {
      _selectedCategories.remove(category);
    } else {
      _selectedCategories.add(category);
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('selectedCategories', _selectedCategories);
    notifyListeners();
    await fetchNews();
  }

  Future<void> fetchSavedArticles() async {
    _savedArticles = await _dbHelper.getSavedArticles();
    notifyListeners();
  }

  Future<void> toggleSavedArticle(Article article) async {
    final isSaved = await isArticleSaved(article.url);
    if (isSaved) {
      await _dbHelper.deleteArticle(article.url);
    } else {
      await _dbHelper.saveArticle(article);
    }
    await fetchSavedArticles();
  }

  Future<bool> isArticleSaved(String url) {
    return _dbHelper.isArticleSaved(url);
  }
}
