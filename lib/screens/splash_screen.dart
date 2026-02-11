import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:is_first_run/is_first_run.dart';
import 'package:outpatient_department/screens/login/login.dart';
import 'package:outpatient_department/widgets/permission_screen.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:async';

import 'login/login_with_OTP.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkAppCall();
    //checkPermissionsAfterSettings();
  }

  Future<void> checkPermissionsAfterSettings() async {
    final cameraStatus = await Permission.camera.status;
    final micStatus = await Permission.microphone.status;
    //final photosStatus = await Permission.photos.status;
    final phoneStatus = await Permission.phone.status;
    final storageStatus = await Permission.storage.status;

    if (cameraStatus.isGranted &&
        micStatus.isGranted &&
      //  photosStatus.isGranted &&
        phoneStatus.isGranted &&
        storageStatus.isGranted) {
      print("✅ All permissions granted after settings.");

      checkAppCall();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => PermissionsScreen()),
      );
    }
  }

  checkAppCall() async {
    bool firstRun = await IsFirstRun.isFirstRun();
    bool firstCall = await IsFirstRun.isFirstCall();
    Timer(const Duration(seconds: 3), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => LoginWithOTPPage(
                  firstCall: firstRun,
                )),
      );
    });
    print('11');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(children: [
        Opacity(
          opacity: 0.2,
          child: Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/img/connect_bg.png'),
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/img/medixcel_logo.png',
                height: 72.sp,
              ),
              SizedBox(height: 12.sp),
              Text(
                'Consult Freely. Practice Anywhere',
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right:
              0, // To stretch the content across the entire width of the screen
          child: Padding(
            padding: EdgeInsets.only(bottom: 10.sp),
            child: Align(
              alignment: Alignment
                  .bottomCenter, // This ensures the content is centered horizontally
              child: Column(
                mainAxisSize: MainAxisSize
                    .min, // Ensures the column only takes necessary space
                children: [
                  Text(
                    '©${DateTime.now().year} All Rights Reserved. MediXcel™ is a registered',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                  ),
                  SizedBox(height: 0.5.h),
                  Text(
                    'trademark of Plus91 Technologies Pvt Ltd.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
