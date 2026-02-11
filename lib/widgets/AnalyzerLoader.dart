import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
/*
class LoaderScreen extends StatelessWidget {
  const LoaderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            VoiceWaveLoader(),
            //SizedBox(height: 10), // Space between wave and text
            Text(
              "Analyzing Data",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

 */

class VoiceWaveLoader extends StatefulWidget {
  const VoiceWaveLoader({super.key});

  @override
  _VoiceWaveLoaderState createState() => _VoiceWaveLoaderState();
}

class _VoiceWaveLoaderState extends State<VoiceWaveLoader>
    with SingleTickerProviderStateMixin {
  late Ticker _ticker;
  double time = 0;
  final int barCount = 9;
  final List<double> phaseShifts = [];

  @override
  void initState() {
    super.initState();
    final random = Random();

    // Create a random phase shift for each bar
    for (int i = 0; i < barCount; i++) {
      phaseShifts.add(random.nextDouble() * pi * 2);
    }

    _ticker = Ticker((elapsed) {
      setState(() {
        time += 0.2; // Slower increment for smoother animation
      });
    });
    _ticker.start();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 100,
      height: 100,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(barCount, (index) {
          double height = 40 + 20 * sin(time * 1.0 + phaseShifts[index]); // Smooth wave
          return Container(
            width: 6,
            height: height.clamp(15, 40), // Adjusted height limits for a natural look
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(5),
            ),
          );
        }),
      ),
    );
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
