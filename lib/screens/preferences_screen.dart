// File: lib/screens/preferences_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/news_provider.dart';

class PreferencesScreen extends StatelessWidget {
  const PreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Customize Your Feed'),
      ),
      body: Consumer<NewsProvider>(
        builder: (context, newsProvider, child) {
          return ListView(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Select topics you are interested in.',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              ...newsProvider.availableCategories.map((category) {
                final isSelected =
                    newsProvider.selectedCategories.contains(category);
                return CheckboxListTile(
                  title: Text(category),
                  value: isSelected,
                  onChanged: (bool? value) {
                    newsProvider.toggleCategory(category);
                  },
                );
              }).toList(),
            ],
          );
        },
      ),
    );
  }
}
