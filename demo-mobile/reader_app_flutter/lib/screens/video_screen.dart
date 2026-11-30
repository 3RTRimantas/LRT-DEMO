import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../models/article.dart';
import '../services/gemius_analytics.dart';

/// Video media player implementacija (video_player paketas).
class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key, required this.article});

  final Article article;

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  late final VideoPlayerController _controller;
  final GemiusAnalytics _gemius = GemiusAnalytics();

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.networkUrl(Uri.parse(widget.article.videoUrl!));
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
      _controller.play();
      unawaited(_gemius.trackMediaEvent(
        mediaId: widget.article.id,
        action: 'play',
        positionSeconds: 0,
      ));
    }).catchError((Object _) {});
  }

  @override
  void dispose() {
    unawaited(_gemius
        .trackMediaEvent(
          mediaId: widget.article.id,
          action: 'stop',
          positionSeconds: _controller.value.position.inSeconds,
        )
        .catchError((Object _) {}));
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.article.title)),
      body: Center(
        child: _controller.value.isInitialized
            ? AspectRatio(
                aspectRatio: _controller.value.aspectRatio,
                child: VideoPlayer(_controller),
              )
            : const CircularProgressIndicator(),
      ),
      floatingActionButton: _controller.value.isInitialized
          ? FloatingActionButton(
              onPressed: () => setState(() {
                _controller.value.isPlaying ? _controller.pause() : _controller.play();
              }),
              child: Icon(_controller.value.isPlaying ? Icons.pause : Icons.play_arrow),
            )
          : null,
    );
  }
}
