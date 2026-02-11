import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoPlayer extends StatefulWidget {
  final String videoUrl;

  const VideoPlayer({required this.videoUrl, super.key});

  @override
  _VideoPlayerDialogState createState() => _VideoPlayerDialogState();
}

class _VideoPlayerDialogState extends State<VideoPlayer> {
  late YoutubePlayerController _controller;
  bool _isEnded = false; // track if video ended

  @override
  void initState() {
    super.initState();
    _controller = YoutubePlayerController(
      initialVideoId: YoutubePlayer.convertUrlToId(widget.videoUrl) ?? '',
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
        loop: false,
      ),
    )..addListener(_listener);
  }

  void _listener() {
    // Video ended detection
    if (_controller.value.playerState == PlayerState.ended) {
      setState(() {
        _isEnded = true;
      });
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_listener);
    _controller.dispose();
    super.dispose();
  }

  void _forward() {
    final pos = _controller.value.position;
    _controller.seekTo(pos + const Duration(seconds: 10));
  }

  void _backward() {
    final pos = _controller.value.position;
    final newPos = pos - const Duration(seconds: 10);
    _controller.seekTo(newPos < Duration.zero ? Duration.zero : newPos);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 350,
      child: Column(
        children: [
          Align(
            alignment: Alignment.topRight,
            child: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                Container(
                  height: 300,
                  child: YoutubePlayer(
                    controller: _controller,
                    showVideoProgressIndicator: true,
                    progressIndicatorColor: Colors.red,
                  ),
                ),

                // Double-tap gestures
                Positioned.fill(
                  child: Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onDoubleTap: _backward,
                        ),
                      ),
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.translucent,
                          onDoubleTap: _forward,
                        ),
                      ),
                    ],
                  ),
                ),

                // Show “Replay” overlay when video ended
                if (_isEnded)
                  Positioned.fill(
                    child: Container(
                      color: Colors.black54,
                      child: Center(
                        child: IconButton(
                          icon: const Icon(Icons.replay, color: Colors.white, size: 64),
                          onPressed: () {
                            _controller.seekTo(const Duration(seconds: 0));
                            _controller.play();
                            setState(() {
                              _isEnded = false;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
