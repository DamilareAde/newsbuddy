// File: lib/screens/search_screen.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/article_model.dart';
import '../providers/news_provider.dart';
import '../widgets/article_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);

    // --- THE FIX ---
    // The call to clearSearch() is moved inside a post-frame callback.
    // This ensures it runs safely after the initial build is complete,
    // preventing the "setState() called during build" error.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NewsProvider>(context, listen: false).clearSearch();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      final query = _searchController.text;
      // We check if the widget is still mounted before using the provider
      if (mounted) {
        if (query.isNotEmpty) {
          Provider.of<NewsProvider>(context, listen: false).searchNews(query);
        } else {
          Provider.of<NewsProvider>(context, listen: false).clearSearch();
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchController,
          autofocus: true,
          style: TextStyle(
            color: Theme.of(context).textTheme.bodyLarge?.color,
            fontSize: 18,
          ),
          decoration: const InputDecoration(
            hintText: 'Search topics, sources...',
            border: InputBorder.none,
            hintStyle: TextStyle(color: Colors.grey),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
            },
          )
        ],
      ),
      body: Consumer<NewsProvider>(
        builder: (context, newsProvider, child) {
          if (newsProvider.isSearching) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.grey));
          }

          if (newsProvider.searchResults.isEmpty &&
              _searchController.text.isNotEmpty) {
            return Center(
                child:
                    Text('No results found for "${_searchController.text}"'));
          }

          if (newsProvider.searchResults.isEmpty) {
            return const Center(
                child: Text('Start typing to search for articles.'));
          }

          return ListView.builder(
            itemCount: newsProvider.searchResults.length,
            itemBuilder: (context, index) {
              final Article article = newsProvider.searchResults[index];
              return ArticleCard(article: article);
            },
          );
        },
      ),
    );
  }
}
