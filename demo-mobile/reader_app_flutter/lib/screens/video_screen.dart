import 'dart:async';

import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../models/article.dart';
import '../services/gemius_analytics.dart';

/// Video media player implementacijos:
/// - video_player paketas tiesioginiams media URL (mp4),
/// - YouTube grotuvas per WebView iframe (youtube.com / youtu.be nuorodos).
class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key, required this.article});

  final Article article;

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  VideoPlayerController? _controller;
  WebViewController? _webController;
  final GemiusAnalytics _gemius = GemiusAnalytics();

  String? get _youTubeVideoId {
    final url = widget.article.videoUrl;
    if (url == null) return null;
    return RegExp(r'(?:youtu\.be/|[?&]v=|/embed/|/shorts/)([A-Za-z0-9_-]{11})')
        .firstMatch(url)
        ?.group(1);
  }

  @override
  void initState() {
    super.initState();
    final videoId = _youTubeVideoId;
    if (videoId != null) {
      _webController = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..loadHtmlString(
          '<!DOCTYPE html><html><head>'
          '<meta name="viewport" content="width=device-width, initial-scale=1">'
          '<style>html,body{margin:0;height:100%;background:#000}</style></head>'
          '<body><iframe width="100%" height="100%" '
          'src="https://www.youtube.com/embed/$videoId?autoplay=1" '
          'frameborder="0" allow="autoplay; encrypted-media; fullscreen" '
          'allowfullscreen></iframe></body></html>',
        );
      unawaited(_gemius.trackMediaEvent(
        mediaId: widget.article.id,
        action: 'play',
        positionSeconds: 0,
      ));
      return;
    }

    final videoUrl = widget.article.videoUrl;
    if (videoUrl == null) return;
    _controller = VideoPlayerController.networkUrl(Uri.parse(videoUrl));
    _controller!.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
      _controller!.play();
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
          positionSeconds: _controller?.value.position.inSeconds ?? 0,
        )
        .catchError((Object _) {}));
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final videoId = _youTubeVideoId;
    return Scaffold(
      appBar: AppBar(title: Text(widget.article.title)),
      body: Center(
        child: videoId != null
            ? AspectRatio(
                aspectRatio: 16 / 9,
                child: WebViewWidget(controller: _webController!),
              )
            : _controller != null && _controller!.value.isInitialized
                ? AspectRatio(
                    aspectRatio: _controller!.value.aspectRatio,
                    child: VideoPlayer(_controller!),
                  )
                : const CircularProgressIndicator(),
      ),
      floatingActionButton:
          videoId == null && _controller != null && _controller!.value.isInitialized
              ? FloatingActionButton(
                  onPressed: () => setState(() {
                    _controller!.value.isPlaying
                        ? _controller!.pause()
                        : _controller!.play();
                  }),
                  child: Icon(
                      _controller!.value.isPlaying ? Icons.pause : Icons.play_arrow),
                )
              : null,
    );
  }
}
