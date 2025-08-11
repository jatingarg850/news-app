import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class NewsArticle {
  final String title;
  final String description;
  final String url;
  final String urlToImage;
  final String content;
  final String publishedAt;
  final String sourceName;

  NewsArticle({
    required this.title,
    required this.description,
    required this.url,
    required this.urlToImage,
    required this.content,
    required this.publishedAt,
    required this.sourceName,
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) {
    return NewsArticle(
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      url: json['url'] ?? '',
      urlToImage: json['urlToImage'] ?? '',
      content: json['content'] ?? '',
      publishedAt: json['publishedAt'] ?? '',
      sourceName: json['source']?['name'] ?? '',
    );
  }
}

enum NewsCategory { science, technology }

class NewsProvider extends ChangeNotifier {
  List<NewsArticle> _articles = [];
  bool _isLoading = false;
  String _error = '';
  NewsCategory _category = NewsCategory.science;

  List<NewsArticle> get articles => _articles;
  bool get isLoading => _isLoading;
  String get error => _error;
  NewsCategory get category => _category;

  NewsProvider() {
    fetchNews();
  }

  void setCategory(NewsCategory category) {
    _category = category;
    fetchNews();
    notifyListeners();
  }

  Future<void> fetchNews() async {
    _isLoading = true;
    _error = '';
    notifyListeners();
  final apiKey = 'e83b17d4c3f44e49b55062717e608aef';
  final categoryStr = _category == NewsCategory.science ? 'science' : 'technology';
  // Use country=us because NewsAPI supports science/technology only for US
  final url = 'https://newsapi.org/v2/top-headlines?country=us&category=$categoryStr&apiKey=$apiKey';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List articlesJson = data['articles'] ?? [];
        _articles = articlesJson.map((json) => NewsArticle.fromJson(json)).toList();
      } else {
        _error = 'Failed to load news';
      }
    } catch (e) {
      _error = 'Error: $e';
    }
    _isLoading = false;
    notifyListeners();
  }
}
