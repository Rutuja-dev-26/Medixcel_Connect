import 'dart:async';
import 'package:flutter/material.dart';

class InactivityService {
  static final InactivityService _instance = InactivityService._internal();
  factory InactivityService() => _instance;
  InactivityService._internal();

  Timer? _timer;
  final Duration _timeoutDuration = const Duration(seconds: 10);
  VoidCallback? onTimeout;

  void initialize({required VoidCallback onTimeout}) {
    this.onTimeout = onTimeout;
    _resetTimer();
  }

  void _resetTimer() {
    _timer?.cancel();
    _timer = Timer(_timeoutDuration, () {
      onTimeout?.call();
    });
  }

  void userActivityDetected() {
    _resetTimer();
  }

  void dispose() {
    _timer?.cancel();
  }
}
