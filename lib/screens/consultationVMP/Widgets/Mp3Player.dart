import 'dart:io';
import 'package:flutter/material.dart';
import 'package:audio_waveforms/audio_waveforms.dart';
import 'package:outpatient_department/constants/Theme.dart';

class Mp3player extends StatefulWidget {
  final String addedOn;
  final String id;
  final VoidCallback? onClick;

  const Mp3player({
    Key? key,
    required this.addedOn,
    required this.id,
    this.onClick,
  }) : super(key: key);

  @override
  State<Mp3player> createState() => _Mp3playerState();
}

class _Mp3playerState extends State<Mp3player>
    with SingleTickerProviderStateMixin {
  late PlayerController _playerController;

  bool _isLoaded = false;
  bool _fileNotFound = false;
  bool _isCompleted = false;

  String? _audioPath; // 🔑 REQUIRED FOR REPLAY

  late AnimationController _danceController;
  late Animation<double> _danceAnimation;

  @override
  void initState() {
    super.initState();

    _playerController = PlayerController();

    _danceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );

    _danceAnimation = Tween<double>(begin: 0.85, end: 1.15)
        .chain(CurveTween(curve: Curves.easeInOut))
        .animate(_danceController);

    _initAudioLogic();

    /// 🔁 AUDIO COMPLETED
    _playerController.onCompletion.listen((_) async {
      _isCompleted = true;
      _danceController.stop();

      // IMPORTANT: fully stop player
      await _playerController.stopPlayer();

      if (mounted) setState(() {});
    });
  }

  Future<void> _initAudioLogic() async {
    try {
      final recordingsDir =
          Directory('/storage/emulated/0/Download/MyRecordings');

      if (!await recordingsDir.exists()) {
        _setFileNotFound();
        return;
      }

      final DateTime addedOnTime = DateTime.parse(widget.addedOn);

      final files = recordingsDir
          .listSync()
          .where((file) =>
              file is File &&
              file.path.endsWith('.mp3') &&
              file.path.contains('Voice_${widget.id}'))
          .cast<File>()
          .toList();

      if (files.isEmpty) {
        _setFileNotFound();
        return;
      }

      File? closestFile;
      Duration? smallestDifference;

      for (var file in files) {
        final filename = file.path.split('/').last;
        final parts = filename.split('_');

        if (parts.length >= 8) {
          final dateTimeString = '${parts[2]}-${parts[3]}-${parts[4]} '
              '${parts[5]}:${parts[6]}:${parts[7].replaceAll('.mp3', '')}';

          try {
            final fileTime = DateTime.parse(dateTimeString);
            if (fileTime.isAfter(addedOnTime)) continue;

            final diff = addedOnTime.difference(fileTime);
            if (smallestDifference == null || diff < smallestDifference) {
              closestFile = file;
              smallestDifference = diff;
            }
          } catch (_) {}
        }
      }

      if (closestFile == null) {
        _setFileNotFound();
        return;
      }

      _audioPath = closestFile.path;

      await _playerController.preparePlayer(
        path: _audioPath!,
        shouldExtractWaveform: true,
        noOfSamples: 40,
      );

      if (mounted) {
        setState(() => _isLoaded = true);
        await _playerController.startPlayer();
        _danceController.repeat(reverse: true);
      }
    } catch (e) {
      debugPrint("❌ Error loading audio waveform: $e");
      _setFileNotFound();
    }
  }

  void _setFileNotFound() {
    if (mounted) {
      setState(() {
        _fileNotFound = true;
        _isLoaded = false;
      });
    }
  }

  @override
  void dispose() {
    _danceController.dispose();
    _playerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_fileNotFound) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 18, color: Colors.grey),
            const SizedBox(width: 6),
            const Text(
              "File not found",
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
            const SizedBox(width: 6),
            InkWell(
              onTap: widget.onClick,
              child:
                  const Icon(Icons.close_rounded, size: 20, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    if (!_isLoaded) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F7FF),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          /// ▶️ PLAY / PAUSE / REPLAY
          StreamBuilder<PlayerState>(
            stream: _playerController.onPlayerStateChanged,
            builder: (_, snapshot) {
              final isPlaying = snapshot.data == PlayerState.playing;

              return InkWell(
                onTap: () async {
                  if (isPlaying) {
                    await _playerController.pausePlayer();
                    _danceController.stop();
                  } else {
                    if (_isCompleted) {
                      // 🔁 REPLAY FIX
                      await _playerController.stopPlayer();

                      await _playerController.preparePlayer(
                        path: _audioPath!,
                        shouldExtractWaveform: true,
                        noOfSamples: 40,
                      );

                      _isCompleted = false;
                    }

                    await _playerController.startPlayer();
                    _danceController.repeat(reverse: true);
                  }
                },
                child: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: ArgonColors.primary,
                  size: 24,
                ),
              );
            },
          ),

          const SizedBox(width: 8),

          SizedBox(
            height: 30,
            child: AnimatedBuilder(
              animation: _danceAnimation,
              builder: (_, __) {
                return Transform.scale(
                  scaleY: _danceAnimation.value,
                  alignment: Alignment.center,
                  child: StaticWave(
                    height: 25,
                    width: 100,
                    color: ArgonColors.primary,
                  ),
                );
              },
            ),
          ),

          const SizedBox(width: 6),

          InkWell(
            onTap: () async {
              await _playerController.stopPlayer();
              _danceController.stop();
              widget.onClick?.call();
            },
            child:
                const Icon(Icons.close_rounded, size: 20, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

class StaticWave extends StatelessWidget {
  final double height;
  final double width;
  final Color color;

  const StaticWave({
    super.key,
    required this.height,
    required this.width,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(width, height),
      painter: _StaticWavePainter(color),
    );
  }
}

class _StaticWavePainter extends CustomPainter {
  final Color color;

  _StaticWavePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    const bars = 22;
    final spacing = size.width / bars;

    // 🔒 FIXED heights → no dots ever
    const heights = [
      0.5,
      0.7,
      0.9,
      1.0,
      0.8,
      0.6,
      0.75,
      0.95,
      0.65,
      0.85,
      1.0,
      1.0,
      0.85,
      0.65,
      0.95,
      0.75,
      0.6,
      0.8,
      1.0,
      0.9,
      0.7,
      0.5,
    ];

    for (int i = 0; i < bars; i++) {
      final x = i * spacing + spacing / 2;
      final barHeight = size.height * heights[i];

      canvas.drawLine(
        Offset(x, size.height / 2 - barHeight / 2),
        Offset(x, size.height / 2 + barHeight / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
