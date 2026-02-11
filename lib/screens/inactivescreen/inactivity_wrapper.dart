import 'package:flutter/material.dart';
import '../login/login_with_OTP.dart';
import 'inactivity_service.dart'; // or your logout screen

class InactivityWrapper extends StatefulWidget {
  final Widget child;
  const InactivityWrapper({required this.child, Key? key}) : super(key: key);

  @override
  State<InactivityWrapper> createState() => _InactivityWrapperState();
}

class _InactivityWrapperState extends State<InactivityWrapper>
    with WidgetsBindingObserver {
  final _inactivityService = InactivityService();
  bool _locked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // initialize your inactivity timer
    _inactivityService.initialize(onTimeout: _onTimeout);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _inactivityService.dispose();
    super.dispose();
  }

  // 🔒 Handle when app goes background
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _locked = true; // app moved to background
    } else if (state == AppLifecycleState.resumed && _locked) {
      _locked = false;
      _showLockScreen();
    }
  }

  void _onTimeout() {
    _showLockScreen();
  }

  void _showLockScreen() {
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => LoginWithOTPPage(firstCall: false,)),
          (Route<dynamic> route) => false,
    );
  }

  void _handleUserActivity() {
    _inactivityService.userActivityDetected();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _handleUserActivity(),
      onPointerMove: (_) => _handleUserActivity(),
      onPointerHover: (_) => _handleUserActivity(),
      child: widget.child,
    );
  }
}
