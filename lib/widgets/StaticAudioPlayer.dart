import 'dart:io';
import 'dart:math' as Math;
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

import '../constants/utils.dart';
import '../l10n/app_localizations.dart';

class StaticAudioPlayerWidget extends StatefulWidget {
  final String addedOn;
  final String id;
  const StaticAudioPlayerWidget(
      {Key? key, required this.addedOn, required this.id})
      : super(key: key);

  @override
  _StaticAudioPlayerWidgetState createState() =>
      _StaticAudioPlayerWidgetState();
}

class _StaticAudioPlayerWidgetState extends State<StaticAudioPlayerWidget> {
  late AudioPlayer _audioPlayer;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  double _volume = 1.0;
  bool _isPlaying = false;
  String? _fileSize; // ✅ Added variable for file size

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
      /* Directory? externalDir = await Utils.getDownloadDirectory();
      if (externalDir == null) throw Exception("External directory not found");*/

      //final recordingsDir = Directory('${externalDir.path}/MyRecordings');
      final recordingsDir =
          Directory('/storage/emulated/0/Download/MyRecordings');
      if (!await recordingsDir.exists()) {
        throw Exception("MyRecordings folder not found");
      }

      final DateTime addedOnTime = DateTime.parse(widget.addedOn);
      final String id = widget.id.toString();

      final files = recordingsDir
          .listSync()
          .where((file) =>
              file is File &&
              file.path.endsWith('.mp3') &&
              file.path.contains('Voice_$id'))
          .cast<File>()
          .toList();

      if (files.isEmpty) {
        throw Exception('No audio files found for appointment ID: $id');
      }

      File? closestFile;
      Duration? smallestDifference;

      for (var file in files) {
        final filename = file.path.split('/').last;
        final parts = filename.split('_');

        if (parts.length >= 8) {
          final dateTimeString =
              '${parts[2]}-${parts[3]}-${parts[4]} ${parts[5]}:${parts[6]}:${parts[7].replaceAll('.mp3', '')}';

          try {
            final fileTime = DateTime.parse(dateTimeString);

            if (fileTime.isAfter(addedOnTime)) continue; // skip future files

            final diff = addedOnTime.difference(fileTime);

            if (smallestDifference == null || diff < smallestDifference) {
              closestFile = file;
              smallestDifference = diff;
            }
          } catch (e) {
            print('Error parsing date from filename: $e');
          }
        }
      }

      if (closestFile == null) {
        throw Exception('No audio file found before or at ${widget.addedOn}');
      }

      print(closestFile.path);
      // ✅ Calculate and store file size
      final fileSizeBytes = await closestFile.length();
      _fileSize = _formatBytes(fileSizeBytes, 2);

      await _audioPlayer.setFilePath(closestFile.path);
      print("✅ Audio file set: ${closestFile.path} | Size: $_fileSize");

      setState(() {});
    } catch (e) {
      print("❌ Error loading audio: $e");
    }
  }

  // ✅ Helper: Convert bytes to readable format (KB, MB, etc.)
  String _formatBytes(int bytes, int decimals) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB"];
    final i = (Math.log(bytes) / Math.log(1024)).floor();
    return ((bytes / Math.pow(1024, i)).toStringAsFixed(decimals)) +
        ' ' +
        suffixes[i];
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
    final localText = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade100,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🎧 Audio Player UI
          Container(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
            decoration: const BoxDecoration(color: Colors.black),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    _isPlaying ? Icons.pause : Icons.play_arrow,
                    color: Colors.white,
                    size: 35,
                  ),
                  onPressed: handlePlayPause,
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 8),
                      overlayShape:
                          const RoundSliderOverlayShape(overlayRadius: 10),
                      trackHeight: 3,
                    ),
                    child: Slider(
                      activeColor: Colors.white,
                      inactiveColor: Colors.grey.shade700,
                      value: _position.inSeconds.toDouble(),
                      min: 0,
                      max: _duration.inSeconds.toDouble() > 0
                          ? _duration.inSeconds.toDouble()
                          : 1,
                      onChanged: handleSeek,
                    ),
                  ),
                ),
                Text(
                  formatDuration(_position),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
                const Text(" / ",
                    style: TextStyle(color: Colors.white, fontSize: 12)),
                Text(
                  formatDuration(_duration),
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
                const SizedBox(width: 10),
                const Icon(Icons.volume_up, color: Colors.white, size: 25),
                SizedBox(
                  width: 80,
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 8),
                      overlayShape:
                          const RoundSliderOverlayShape(overlayRadius: 10),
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

          const SizedBox(height: 6),

          // ✅ File size display
          if (_fileSize != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  "${localText.fileSize}: $_fileSize",
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
