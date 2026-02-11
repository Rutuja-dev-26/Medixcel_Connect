import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:is_first_run/is_first_run.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:permission_handler/permission_handler.dart';

import '../screens/login/login_with_OTP.dart';

class PermissionsScreen extends StatelessWidget {
  PermissionsScreen({super.key});
  static Widget builder(BuildContext context) {
    return PermissionsScreen();
  }



  Future<void> requestAllPermissions(BuildContext context) async {
    // Check current statuses
    var storageStatus = await Permission.storage.status;
    var micStatus = await Permission.microphone.status;
    PermissionStatus cameraStatus = await Permission.camera.status;
   // PermissionStatus photosStatus = await Permission.photos.status;
    var phoneStatus = await Permission.phone.status;

    print("Storage: $storageStatus");
    print("Mic: $micStatus");
    print("Camera: $cameraStatus");
   // print("Photos: $photosStatus");
    print("Phone: $phoneStatus");

    // Request all core permissions together
    Map<Permission, PermissionStatus> statuses = await [
      Permission.camera,
      Permission.microphone,
      Permission.storage,
      //Permission.photos,
      Permission.phone,
    ].request();

    // Additionally request individually if needed
    final newCameraStatus = await Permission.camera.request();
    final newMicStatus = await Permission.microphone.request();
    //final newPhotosStatus = await Permission.photos.request();
    final newPhoneStatus = await Permission.phone.request();
    final newStorageStatus = await Permission.storage.request();

    print("After Request:");
    print("Camera: $newCameraStatus");
    print("Mic: $newMicStatus");
    //print("Photos: $newPhotosStatus");
    print("Phone: $newPhoneStatus");
    print("Storage: $newStorageStatus");

    // Handle permanently denied once
    final permanentlyDenied = statuses.entries.any(
      (entry) => entry.value == PermissionStatus.permanentlyDenied,
    );

    if (permanentlyDenied) {
      await openAppSettings();
    }

    // Finally navigate
    checkAppCall(context);
  }

  checkAppCall(BuildContext context) async {
    bool firstRun = await IsFirstRun.isFirstRun();
    bool firstCall = await IsFirstRun.isFirstCall();
    // Timer(const Duration(seconds: 3), () {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
          builder: (context) => LoginWithOTPPage(
                firstCall: firstRun,
              )),
    );
    // });
    print('11');
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      elevation: 0,
      backgroundColor: Colors.white,
      centerTitle: true,
      /*title: Text(
          "Update PIN",
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),*/
      leading: GestureDetector(
        onTap: () {
          checkAppCall(context);
        },
        child: Container(
          padding: const EdgeInsets.all(2.0),
          margin: const EdgeInsets.only(left: 16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 4.0,
                spreadRadius: 1.0,
              ),
            ],
          ),
          child: const Icon(
            Icons.arrow_back,
            color: Colors.black,
            size: 24,
          ),
        ),
      ),
    );
  }

  onTap(BuildContext context) {
    final box = GetStorage();
    // box.write('permissions_granted', true);
    checkAppCall(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 0),
              Text(
                'Permissions and privacy',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Please review the key points in our Privacy policy and Terms of service below',
                style: TextStyle(color: Colors.black, fontSize: 14),
              ),
              const SizedBox(height: 20),

              // ✅ Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      _buildPermissionSection(
                        icon: Icons.camera_alt,
                        title: "Camera",
                        description: "Required for capturing photos and scanning.",
                      ),
                      const SizedBox(height: 20),
                      _buildPermissionSection(
                        icon: Icons.mic,
                        title: "Microphone",
                        description: "Needed for voice recording and calls.",
                      ),
                      const SizedBox(height: 20),
                      _buildPermissionSection(
                        icon: Icons.folder,
                        title: "Storage",
                        description: "Required to save files on the device.",
                      ),
                      const SizedBox(height: 20),
                      _buildPermissionSection(
                        icon: Icons.phone,
                        title: "Phone",
                        description: "Required for OTP verification and call features.",
                      ),
                      const SizedBox(height: 30),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Icon(Icons.privacy_tip_outlined,
                              color: Colors.black54, size: 18),
                          const SizedBox(width: 6),
                          Expanded(
                            child: RichText(
                              textAlign: TextAlign.center,
                              text: const TextSpan(
                                style: TextStyle(fontSize: 14, color: Colors.black),
                                children: [
                                  TextSpan(
                                      text:
                                      'By clicking agree & continue you agree to our '),
                                  TextSpan(
                                      text: 'Privacy Policy',
                                      style: TextStyle(fontWeight: FontWeight.bold)),
                                  TextSpan(text: ' and '),
                                  TextSpan(
                                      text: 'Terms of Service',
                                      style: TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),

              // ✅ Fixed bottom button
              SizedBox(
                height: 60,
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ArgonColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => requestAllPermissions(context),
                  child: const Text(
                    "Agree & continue",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  /*@override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildAppBar(context),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              Text(
                'Permissions and privacy',
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Please review the key points in our Privacy policy and Terms of service below',
                style: TextStyle(color: Colors.black, fontSize: 14),
              ),
              const SizedBox(height: 30),
              _buildPermissionSection(
                icon: Icons.camera_alt,
                title: "Camera",
                description: "Required for capturing photos and scanning.",
              ),
              const SizedBox(height: 20),
              _buildPermissionSection(
                icon: Icons.mic,
                title: "Microphone",
                description: "Needed for voice recording and calls.",
              ),
             *//* const SizedBox(height: 20),
              _buildPermissionSection(
                icon: Icons.photo,
                title: "Photos / Media",
                description: "Required to select and upload files.",
              ),*//*
              const SizedBox(height: 20),
              _buildPermissionSection(
                icon: Icons.folder,
                title: "Storage",
                description: "Required to save files on the device.",
              ),
              const SizedBox(height: 20),
              _buildPermissionSection(
                icon: Icons.phone,
                title: "Phone",
                description: "Required for OTP verification and call features.",
              ),
              const Spacer(),
              Align(
                alignment: Alignment.center,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(Icons.privacy_tip_outlined,
                        color: Colors.black54, size: 18),
                    const SizedBox(width: 6),
                    Expanded(
                      child: RichText(
                        textAlign: TextAlign.center,
                        text: const TextSpan(
                          style: TextStyle(fontSize: 14, color: Colors.black),
                          children: [
                            TextSpan(
                                text:
                                    'By clicking agree & continue you agree to our '),
                            TextSpan(
                                text: 'Privacy Policy',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                            TextSpan(text: ' and '),
                            TextSpan(
                                text: 'Terms of Service',
                                style: TextStyle(fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 60,
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ArgonColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () => requestAllPermissions(context),
                  child: const Text(
                    "Agree & continue",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }*/

  Widget _buildPermissionSection({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.black, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: TextStyle(
                      fontSize: 16,
                      color: Colors.black,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(description,
                  style: TextStyle(fontSize: 13, color: Colors.black)),
            ],
          ),
        )
      ],
    );
  }
}
