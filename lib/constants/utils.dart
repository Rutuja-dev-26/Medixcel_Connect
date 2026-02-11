import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/Model/Appointment/GetAppointments.dart';
import 'package:outpatient_department/constants/Constant.dart';
import 'package:outpatient_department/screens/home/home.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../Model/Login/VerifyOTPResponse.dart';
import '../Model/patient/search_patient.dart';
import '../screens/appointment/consultation_manual.dart';
import '../screens/appointment/consultation_photo.dart';
import '../screens/appointment/consultation_voice.dart';
import '../screens/clinic/clinic_list.dart';
import '../screens/consultation/consultation_manual.dart';
import '../screens/home/home_today_visit.dart';
import '../widgets/snackbar.dart';
import 'package:just_audio/just_audio.dart';

class Utils {
/*  static Future<void> shareBase64File(String base64String, String fileName) async {
    try {
      // 1️⃣ Decode Base64
      Uint8List bytes = base64Decode(base64String);

      // 2️⃣ Create temporary directory
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/$fileName';

      // 3️⃣ Write file
      File file = File(filePath);
      await file.writeAsBytes(bytes);

      // 4️⃣ Share the file using native share sheet
      await Share.shareXFiles([XFile(file.path)], text: "Sharing file");

    } catch (e) {
      print("Error while sharing file: $e");
    }
  }*/

  static Future<void> shareBase64(String base64String) async {
    try {
      // Split metadata and base64 content
      final parts = base64String.split(',');
      final metadata = parts[0];
      final dataPart = parts.length > 1 ? parts[1] : base64String;

      String? fileName;

      // 1️⃣ Extract filename if present: name=xyz.pdf
      if (metadata.contains("name=")) {
        final namePart = metadata.split("name=")[1];
        fileName = namePart.split(";").first.replaceAll('"', '');
      }

      // 2️⃣ If filename is NOT inside base64, extract extension from MIME type
      if (fileName == null) {
        String? mime;
        if (metadata.contains(':') && metadata.contains(';')) {
          mime = metadata.substring(
            metadata.indexOf(":") + 1,
            metadata.indexOf(";"),
          );
        }

        // Decide extension
        String ext = "";
        if (mime != null) {
          if (mime.contains("pdf"))
            ext = ".pdf";
          else if (mime.contains("png"))
            ext = ".png";
          else if (mime.contains("jpeg") || mime.contains("jpg"))
            ext = ".jpg";
          else if (mime.contains("audio"))
            ext = ".mp3";
          else if (mime.contains("text/plain")) ext = ".txt";
        }

        fileName = "file$ext"; // Only fallback — still NO static label
      }

      // 3️⃣ Decode base64 content
      final bytes = base64Decode(dataPart);

      // 4️⃣ Save to temporary directory
      final dir = await getTemporaryDirectory();
      final filePath = "${dir.path}/$fileName";

      final file = File(filePath);
      await file.writeAsBytes(bytes);

      // 5️⃣ Share the file
      await Share.shareXFiles([XFile(file.path)]);
    } catch (e) {
      print("Error sharing base64 file: $e");
    }
  }

  static Future<int?> getAudioDuration(String filePath) async {
    final player = AudioPlayer();
    try {
      await player.setFilePath(filePath);
      Duration? duration = player.duration;
      return duration?.inSeconds;
    } catch (e) {
      print("Error getting audio duration: $e");
      return null;
    } finally {
      player.dispose();
    }
  }

  static String formatDoctorName(String name) {
    String trimmedName = name.trim();
    String lowerName = trimmedName.toLowerCase();

    // Check if name already starts with "dr" or "dr."
    if (lowerName.startsWith('dr ') || lowerName.startsWith('dr.')) {
      return trimmedName;
    } else {
      return 'Dr. $trimmedName';
    }
  }

  static Future<String?> getAudioDurationInMinute(String filePath) async {
    final _audioPlayer = AudioPlayer();
    final completer = Completer<String?>();

    try {
      await _audioPlayer.setFilePath(filePath);

      _audioPlayer.durationStream.listen((duration) {
        duration = duration ?? Duration.zero;
        final minutes = duration.inMinutes;
        final seconds = duration.inSeconds.remainder(60);
        completer.complete('$minutes:${seconds.toString().padLeft(2, '0')}');
      });

      return completer.future;
    } catch (e) {
      print("Error getting audio duration: $e");
      return null;
    } finally {
      _audioPlayer.dispose();
    }
  }

  static showToastMessage(String message,
      {Toast toastLength = Toast.LENGTH_SHORT}) {
    Fluttertoast.cancel();
    Fluttertoast.showToast(
        msg: message,
        toastLength: toastLength,
        gravity: ToastGravity.BOTTOM,
        timeInSecForIosWeb: 1,
        textColor: Colors.white,
        //backgroundColor: Colors.black,
        fontSize: 16.0);
  }

  static Future<bool> isConnected() async {
    try {
      List<InternetAddress> result = await InternetAddress.lookup(
          'google.com') /*.timeout(Duration(seconds: 5))*/;

      //
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        return true;
      }
      //
      else {
        return false;
      }
    } on SocketException catch (_) {
      return false;
    }
  }

  static void onLoading(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          child: Padding(
            padding: EdgeInsets.all(15),
            child: new Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                new CircularProgressIndicator(),
                SizedBox(
                  width: 10,
                ),
                new Text("Loading"),
              ],
            ),
          ),
        );
      },
    );
  }
/*
  static Future<String> selectDate(BuildContext context) async {
    var date = '';
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );

    if (pickedDate != null) {
      date = DateFormat('dd-MM-yyyy').format(pickedDate);
    }
    return date;
  }*/

  static Future<String> selectDate(BuildContext context,
      {DateTime? initialDate}) async {
    var date = '';
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate ??
          DateTime.now(), // 👈 Use passed date or today as fallback
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
    );

    if (pickedDate != null) {
      date = DateFormat('dd-MM-yyyy').format(pickedDate);
    }
    return date;
  }

  static int calculateAge(String dateString) {
    // Define the date format (dd/MM/yyyy)
    DateFormat dateFormat = DateFormat('dd-MM-yyyy');

    // Parse the dateString to DateTime
    DateTime birthDate = dateFormat.parse(dateString);

    // Get the current date
    DateTime currentDate = DateTime.now();

    // Calculate the difference in years
    int age = currentDate.year - birthDate.year;

    // Adjust age if the current date hasn't passed the birthday yet this year
    if (currentDate.month < birthDate.month ||
        (currentDate.month == birthDate.month &&
            currentDate.day < birthDate.day)) {
      age--;
    }

    return age;
  }

  static String convertDateFormat(String dateString) {
    // Parse the original date string (yyyy-mm-dd)
    DateTime parsedDate = DateTime.parse(dateString);

    // Format it to dd-mm-yyyy
    String formattedDate = DateFormat('dd-MM-yyyy').format(parsedDate);

    return formattedDate;
  }

  // Regular expression for email validation
  static bool isValidEmail(String input) {
    String pattern = r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
    RegExp regExp = RegExp(pattern);
    return regExp.hasMatch(input);
  }

  // Regular expression for mobile phone validation (basic example for 10 digits)
  static bool isValidPhone(String input) {
    String pattern =
        r'^[0-9]{10}$'; // You can adjust this pattern for different formats
    RegExp regExp = RegExp(pattern);
    return regExp.hasMatch(input);
  }

  static void navigateToHome(BuildContext context) {
    final box = GetStorage();
    VerifyOtpResponse? verifyOtpResponse;
    var loginresponse = box.read(Constant.loginResponse);
    var selectedClinic = box.read(Constant.selectedClinic);
    if (selectedClinic == null || selectedClinic == '') {
      if (loginresponse != null && loginresponse != '') {
        verifyOtpResponse =
            VerifyOtpResponse.fromJson(json.decode(loginresponse));

        /* Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => ClinicListScreen(
                    verifyOtpResponse: verifyOtpResponse,
                  )),
        );*/
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (_) => ClinicListScreen(
              verifyOtpResponse: verifyOtpResponse,
            ),
          ),
          (route) => false,
        );
      }
    } else {
      showSnackBar(context, 1, 'welcome');
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => HomeScreen()),
      );
    }
  }

  static void navigateToConsultation(
      BuildContext context, Appointments appointment) {
    final box = GetStorage();
    String selectedOption = box.read('selectedOption') ?? '';
    if (selectedOption == "Use AI") {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              VoiceConsultationScreen(appointment: appointment),
        ),
      );
    } else if (selectedOption == "Write Clinical Notes") {
      /*Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ManualConsultationScreen(
            appointment: appointment,
            analysedTime: "",
            audioLength: "",
          ),
        ),
      );*/
      Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ConsultationManualPage(
              appointment: appointment,
              getAppointmentData: null,
            ),
          ));
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ConsultationPhotoScreen(
            appointment: appointment,
            getAppointmentData: null,
          ),
        ),
      );
      box.write('selectedOption', "Take Photo");
    }
  }

  static dialNumber(
    String phoneNumber,
  ) async {
    final url = "tel:$phoneNumber";
    if (await canLaunch(url)) {
      try {
        await launch(url);
      } catch (e) {
        Utils.showToastMessage('Error: Unable to initiate call');
      }
    } else {
      Utils.showToastMessage(
          'Unable to call $phoneNumber. No suitable app found.');
    }
  }

  static String searchPatientDropdown(Patients patientval) {
    String value = '';

    var name = patientval.patientName != null
        ? Utils.toCamelCase(patientval.patientName ?? '')
        : '';

    var age = (patientval.age != null &&
            patientval.age!.isNotEmpty &&
            patientval.age != '0')
        ? '${patientval.age} ${patientval.ageType == 'Years' ? '' : patientval.ageType}'
        : '';

    // 🔹 Gender (add separator only if something comes before it)
    var gender = (patientval.gender != null && patientval.gender!.isNotEmpty)
        ? patientval.gender!
        : '';

    // 🔹 Mobile (add separator only if something comes before it)
    var mobile = (patientval.mobile != null && patientval.mobile!.isNotEmpty)
        ? patientval.mobile!
        : '';

    // ✅ Patient ID added
    var patientNo =
        (patientval.patientNo != null && patientval.patientNo!.isNotEmpty)
            ? patientval.patientNo!
            : '';

    // Build the list of non-empty details
    List<String> details = [];
    /*if (age.isNotEmpty) details.add(age.trim());
    if (gender.isNotEmpty) details.add(gender.trim());*/
    if (mobile.isNotEmpty) details.add(mobile.trim());
    if (patientNo.isNotEmpty) details.add(patientNo.trim());

    // Join with " | " and show inside [ ]
    String info = details.isNotEmpty ? " [${details.join(' | ')}]" : '';

    value = '$info';
    return value;
  }

  // Convert a full name (or any string) to camelCase
  static String toCamelCase(String name) {
    List<String> words =
        name.split(RegExp(r'[\s_]+')); // Split by spaces or underscores

    // Convert the first word to lowercase, and the rest to capitalized
    for (int i = 0; i < words.length; i++) {
      if (words[i].trim().isNotEmpty) {
        words[i] = words[i].capitalize();
      }
    }

    // Join all words back together without spaces
    return words.join(' ');
  }

  static Widget base64ToImage(String base64String) {
    try {
      var bytes = base64Decode(base64String);
      return Image.memory(
        bytes,
        width: 150.0,
        height: 150.0,
        fit: BoxFit.cover,
      );
    } catch (e) {
      print('error in view UPI QR Code : $e');
      return Container(); //Image.asset('assets/img/qr_code.png');
    }
  }

  static Future<void> requestMediaPermissions() async {
    try {
      var statuses = await [
        Permission.storage, // For older Android versions
        Permission.photos, // For media storage access
        Permission.videos,
      ].request();

      if (statuses.values.any((status) => status.isDenied)) {
        throw "Media permission is required to save the file.";
      }

      print("Permissions granted.");
    } catch (e) {
      print("Permission error: $e");
    }
  }

  static Future<void> saveImageToDownloads(
      String base64, String filename) async {
    try {
      // Decode the base64 string
      List<int> imageBytes = base64Decode(base64);

      // Get the Downloads directory path
      Directory? downloadsDirectory = Directory('/storage/emulated/0/Download');
      if (!downloadsDirectory.existsSync()) {
        throw "Cannot access Downloads directory.";
      }

      // Create the file in the Downloads folder
      File file = File('${downloadsDirectory.path}/$filename');
      await file.writeAsBytes(imageBytes);

      // Notify the user
      Utils.showToastMessage("Image downloaded successfully at ${file.path}");
      print('File saved at ${file.path}');
    } catch (e) {
      print('Error saving file: $e');
    }
  }

  static Future<Directory?> getDownloadDirectory() async {
    try {
      Directory? externalDir;

      if (Platform.isAndroid) {
        final deviceInfo = DeviceInfoPlugin();
        final androidInfo = await deviceInfo.androidInfo;
        final sdkInt = androidInfo.version.sdkInt;

        // For all versions: request standard storage permission (only needed for < API 33)
        if (sdkInt < 33) {
          final status = await Permission.storage.request();
          if (status != PermissionStatus.granted) {
            throw Exception('Storage permission not granted');
          }
        }

        // Use app-specific external storage directory
        externalDir = await getExternalStorageDirectory();

        // Optional: Create a custom subdirectory inside app-scoped storage
        if (externalDir != null) {
          final customDir = Directory('${externalDir.path}/MyAppDownloads');
          if (!await customDir.exists()) {
            await customDir.create(recursive: true);
          }
          externalDir = customDir;
        }
      }

      return externalDir;
    } catch (e) {}
  }

  static Future<String?> getDeviceId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
    try {
      if (Platform.isAndroid) {
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
        String? deviceId = androidInfo.id; // Unique ID for Android
        print("Device ID: $deviceId");
        return deviceId;
      } else if (Platform.isIOS) {
        IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        String? deviceId = iosInfo.identifierForVendor; // Unique ID for iOS
        print("Device ID: $deviceId");
        return deviceId;
      } else {
        print("Unsupported platform for device ID");
        return null;
      }
    } catch (e) {
      print("Error fetching device ID: $e");
      //CustomToast.show("Failed to fetch device ID.");
      return null;
    }
  }

}

extension StringExtensions on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${this.substring(1)}";
  }
}
