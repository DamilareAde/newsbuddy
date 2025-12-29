// File: lib/models/article_model.dart
class Article {
  final String title;
  final String? description;
  final String url;
  final String? urlToImage;
  final String sourceName;
  final String publishedAt;

  Article({
    required this.title,
    this.description,
    required this.url,
    this.urlToImage,
    required this.sourceName,
    required this.publishedAt,
  });

  factory Article.fromJson(Map<String, dynamic> json) {
    return Article(
      title: json['title'] ?? 'No Title',
      description: json['description'],
      url: json['url'] ?? '',
      urlToImage: json['urlToImage'],
      sourceName: json['source']?['name'] ?? 'Unknown Source',
      publishedAt: json['publishedAt'] ?? '',
    );
  }

  factory Article.fromGuardianJson(Map<String, dynamic> json) {
    return Article(
      title: json['webTitle'] ?? 'No Title',
      description: json['fields']?['trailText'],
      url: json['webUrl'] ?? '',
      urlToImage: json['fields']?['thumbnail'],
      sourceName: 'The Guardian',
      publishedAt: json['webPublicationDate'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'url': url,
      'urlToImage': urlToImage,
      'sourceName': sourceName,
      'publishedAt': publishedAt,
    };
  }

  Map<String, dynamic> toJson() => toMap();

  factory Article.fromMap(Map<String, dynamic> map) {
    return Article(
      title: map['title'],
      description: map['description'],
      url: map['url'],
      urlToImage: map['urlToImage'],
      sourceName: map['sourceName'],
      publishedAt: map['publishedAt'],
    );
  }
}
