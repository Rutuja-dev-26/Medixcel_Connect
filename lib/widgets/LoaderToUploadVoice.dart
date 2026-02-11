import 'package:flutter/material.dart';

class LoaderToUploadVoice extends StatelessWidget {
  const LoaderToUploadVoice({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ModalBarrier(color: Colors.black.withOpacity(0.3), dismissible: false),
        Center(
          child: _RotatingImage(assetPath: "assets/img/upload_voice_loader.png"),
        ),

      ],
    );
  }
}

class _RotatingImage extends StatefulWidget {
  final String assetPath;

  const _RotatingImage({Key? key, required this.assetPath}) : super(key: key);

  @override
  State<_RotatingImage> createState() => _RotatingImageState();
}

class _RotatingImageState extends State<_RotatingImage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 1),
      vsync: this,
    )..repeat();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: Image.asset(
        widget.assetPath, // Fixed the syntax issue
        width: 100,
        height: 100,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
