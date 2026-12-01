import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../models/article.dart';

/// Lokali NoSQL saugykla (Hive – raktas/reikšmė dokumentų principu).
///
/// Pirmą kartą paleidus, jei talpykla tuščia, užsėjama demo turinio,
/// kad aplikacija veiktų ir be REST API / debesų servisų.
class NoSqlStore {
  static const String _articlesBox = 'articles_cache';

  static const List<Article> _demoArticles = [
    Article(
      id: 'demo-1',
      title: 'Sveiki atvykę į skaitymo demo',
      body: 'Tai demo straipsnis, rodomas iš lokalią NoSQL saugyklą (Hive). '
          'Aplikacija naudoja Bloc būsenų valdymui, REST API duomenims gauti '
          'ir Cloud Firestore sinhronizavimui. Kai tinklas nepasiekiamas, '
          'rodoma talpykloje saugoma turinio versija.',
    ),
    Article(
      id: 'demo-2',
      title: 'Garso straipsnis su audioplayers',
      body: 'Šis straipsnis turi audioUrl lauką – jį atvėrus paleidžiama '
          'audio atkūrimo implementacija (audioplayers paketas). Skaitymo '
          'laikas fiksuojamas kas sekundę ir išsiunčiamas į REST API bei '
          'Cloud Firestore išėjimo metu.',
      audioUrl: 'https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3',
    ),
    Article(
      id: 'demo-3',
      title: 'Video straipsnis su video_player',
      body: 'Šis straipsnis turi videoUrl lauką – jo ekrane atsidaro video '
          'atkūrimo implementacija (video_player paketas) su Gemius media '
          'įvykių sekimu.',
      videoUrl: 'https://storage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4',
    ),
    Article(
      id: 'demo-4',
      title: 'Apie save – YouTube video įrašas',
      body: 'Šis straipsnis atidaro YouTube įterpintą grotuvą (WebView iframe). '
          'youtube.com arba youtu.be nuoroda atpažįstama automatiškai ir jos '
          'video atkūrimui naudojamas YouTube grotuvas vietoje video_player.',
      videoUrl: 'https://www.youtube.com/watch?v=vgwe2jNPmEo',
    ),
  ];

  Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isBoxOpen(_articlesBox)) {
      await Hive.openBox<String>(_articlesBox);
    }
    final box = Hive.box<String>(_articlesBox);
    if (box.get('all') == null) {
      await saveArticles(_demoArticles);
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
