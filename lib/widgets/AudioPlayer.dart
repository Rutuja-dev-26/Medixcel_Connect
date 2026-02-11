import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'dart:async';

import '../constants/Theme.dart';

class AudioPlayerWidget extends StatefulWidget {
  final String filePath;

  const AudioPlayerWidget({Key? key, required this.filePath}) : super(key: key);

  @override
  _AudioPlayerWidgetState createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  late AudioPlayer _audioPlayer;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  double _volume = 1.0;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _setAudioSource();

    _audioPlayer.positionStream.listen((position) {
      setState(() {
        _position = position;
      });
    });

    _audioPlayer.durationStream.listen((duration) {
      setState(() {
        _duration = duration ?? Duration.zero;
      });
    });

    _audioPlayer.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        setState(() {
          _isPlaying = false;
          _position = Duration.zero;
        });
        _audioPlayer.stop();
        _audioPlayer.seek(Duration.zero);
      }
    });

    _audioPlayer.playingStream.listen((isPlaying) {
      setState(() {
        _isPlaying = isPlaying;
      });
    });
  }

  Future<void> _setAudioSource() async {
    try {
      await _audioPlayer.setFilePath(widget.filePath);
    } catch (e) {
      print("Error loading audio: $e");
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  String formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes);
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  void handlePlayPause() {
    if (_isPlaying) {
      _audioPlayer.pause();
    } else {
      _audioPlayer.play();
    }
  }

  void handleSeek(double value) {
    _audioPlayer.seek(Duration(seconds: value.toInt()));
  }

  void changeVolume(double value) {
    _audioPlayer.setVolume(value);
    setState(() {
      _volume = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade100, // Outer Container Color
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.black,

        ),
        child: Row(
          children: [
            // Play/Pause Button
            IconButton(
              icon: Icon(
                _isPlaying ? Icons.pause : Icons.play_arrow,
                color: Colors.white,
                size: 35,
              ),
              onPressed: handlePlayPause,
            ),

            // Audio Progress Slider
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8),
                  overlayShape: RoundSliderOverlayShape(overlayRadius: 10),
                  trackHeight: 3,
                ),
                child: Slider(
                  activeColor: Colors.white,
                  inactiveColor: Colors.grey.shade700,
                  value: _position.inSeconds.toDouble(),
                  min: 0,
                  max: _duration.inSeconds.toDouble(),
                  onChanged: handleSeek,
                ),
              ),
            ),

            // Time Display
            Text(
              formatDuration(_position),
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
            Text(" / ", style: TextStyle(color: Colors.white, fontSize: 12)),
            Text(
              formatDuration(_duration),
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),

            const SizedBox(width: 10),

            // Volume Icon
            Icon(Icons.volume_up, color: Colors.white, size: 25),

            // Volume Slider
            Container(
              width: 80, // Adjust width for better spacing
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  thumbShape: RoundSliderThumbShape(enabledThumbRadius: 8),
                  overlayShape: RoundSliderOverlayShape(overlayRadius: 10),
                  trackHeight: 3,
                ),
                child: Slider(
                  activeColor: Colors.white,
                  inactiveColor: Colors.grey.shade700,
                  value: _volume,
                  min: 0,
                  max: 1,
                  onChanged: changeVolume,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
