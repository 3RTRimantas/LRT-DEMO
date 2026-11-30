import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/article.dart';

/// Lokali NoSQL saugykla (Hive – raktas/reikšmė dokumentų principu).
class NoSqlStore {
  static const String _articlesBox = 'articles_cache';

  Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isBoxOpen(_articlesBox)) {
      await Hive.openBox<String>(_articlesBox);
    }
  }

  Future<void> saveArticles(List<Article> articles) async {
    final box = Hive.box<String>(_articlesBox);
    await box.put('all', jsonEncode(articles.map((a) => a.toJson()).toList()));
  }

  Future<List<Article>> loadArticles() async {
    final box = Hive.box<String>(_articlesBox);
    final raw = box.get('all');
    if (raw == null) return const [];
    final List<dynamic> data = jsonDecode(raw) as List<dynamic>;
    return data.map((item) => Article.fromJson(item as Map<String, dynamic>)).toList();
  }
}
