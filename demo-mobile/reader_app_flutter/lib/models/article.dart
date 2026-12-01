import 'package:equatable/equatable.dart';

/// Modelis, naudojamas REST API, NoSQL (Hive/Firestore) ir Bloc sluoksniuose.
class Article extends Equatable {
  final String id;
  final String title;
  final String body;
  final String? videoUrl;
  final String? audioUrl;

  const Article({
    required this.id,
    required this.title,
    required this.body,
    this.videoUrl,
    this.audioUrl,
  });

  factory Article.fromJson(Map<String, dynamic> json) => Article(
        id: json['id'] as String,
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        videoUrl: json['videoUrl'] as String?,
        audioUrl: json['audioUrl'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'videoUrl': videoUrl,
        'audioUrl': audioUrl,
      };

  @override
  List<Object?> get props => [id, title, body, videoUrl, audioUrl];
}
