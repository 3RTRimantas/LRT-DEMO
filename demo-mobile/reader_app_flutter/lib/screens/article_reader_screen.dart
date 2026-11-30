import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/articles/articles_bloc.dart';
import '../bloc/articles/articles_event.dart';
import '../models/article.dart';
import '../services/auth0_service.dart';
import '../services/firestore_service.dart';
import '../services/gemius_analytics.dart';
import '../services/rest_api_client.dart';

class ArticleReaderScreen extends StatefulWidget {
  const ArticleReaderScreen({super.key, required this.article});

  final Article article;

  @override
  State<ArticleReaderScreen> createState() => _ArticleReaderScreenState();
}

class _ArticleReaderScreenState extends State<ArticleReaderScreen> {
  final Auth0Service _auth = Auth0Service();
  final RestApiClient _api = RestApiClient();
  final FirestoreService _firestore = FirestoreService();
  final GemiusAnalytics _gemius = GemiusAnalytics();

  final AudioPlayer _audioPlayer = AudioPlayer();
  Timer? _timer;
  int _secondsRead = 0;

  @override
  void initState() {
    super.initState();
    _gemius.trackPageView('article:${widget.article.id}');
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _secondsRead++);

    if (widget.article.audioUrl != null) {
      unawaited(
        _audioPlayer.play(UrlSource(widget.article.audioUrl!)).catchError((Object _) {}),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(
      _api
          .sendReadingEvent(
            articleId: widget.article.id,
            userId: _auth.userId,
            secondsRead: _secondsRead,
          )
          .catchError((Object _) {}),
    );
    unawaited(_firestore.logReadingSession(
      articleId: widget.article.id,
      userId: _auth.userId,
      secondsRead: _secondsRead,
    ));
    _audioPlayer.dispose();
      articleId: widget.article.id,
      userId: _auth.userId,
      secondsRead: _secondsRead,
    );
    if (context.mounted) {
      context.read<ArticlesBloc>().add(const RefreshArticles());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.article.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Text(widget.article.body, style: const TextStyle(fontSize: 16, height: 1.5)),
      ),
      floatingActionButton: widget.article.audioUrl == null
          ? null
          : FloatingActionButton(
              onPressed: () => _audioPlayer.state == PlayerState.playing
                  ? _audioPlayer.pause()
                  : _audioPlayer.resume(),
              child: const Icon(Icons.headphones),
            ),
    );
  }
}
