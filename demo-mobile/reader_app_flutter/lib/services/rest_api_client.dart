import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/article.dart';

/// REST API priemonių pavyzdys (HTTP klientas straipsniams gauti ir įvykiams siųsti).
class RestApiClient {
  RestApiClient({http.Client? client, this.baseUrl = 'https://demo-api.example.com/v1'})
      : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Future<List<Article>> fetchArticles() async {
    final response = await _client.get(
      Uri.parse('$baseUrl/articles'),
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw http.ClientException('REST klaida: ${response.statusCode}', response.request?.url);
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => Article.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
  }

  Future<void> sendReadingEvent({
    required String articleId,
    required String userId,
    required int secondsRead,
  }) async {
    final response = await _client.post(
      Uri.parse('$baseUrl/events/reading'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'articleId': articleId,
        'userId': userId,
        'secondsRead': secondsRead,
        'sentAt': DateTime.now().toUtc().toIso8601String(),
      }),
    );

    if (response.statusCode >= 400) {
      throw http.ClientException('Nepavyko išsiųsti įvykio: ${response.statusCode}');
    }
  }
}
