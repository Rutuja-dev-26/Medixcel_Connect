import 'dart:convert';
import 'dart:io';
import 'dart:ui' show ImageFilter;
import 'package:audioplayers/audioplayers.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/foundation.dart';
/*import 'package:device_info_plus/device_info_plus.dart';
import 'package:ffmpeg_kit_flutter/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter/return_code.dart';*/
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/Database/VAMaster.dart';
import 'package:outpatient_department/Model/Appointment/GetAppointmentData.dart';
import 'package:outpatient_department/Model/Appointment/GetAppointments.dart';
import 'package:outpatient_department/Model/VoiceAnalyzer/AudioAnalyzerResponse.dart';
import 'package:outpatient_department/Model/VoiceAnalyzer/AuthTokenVA.dart';
import 'package:outpatient_department/constants/Constant.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/screens/appointment/DoctorNotesAnalyzerVC.dart';
import 'package:outpatient_department/screens/appointment/consultation_photo.dart';
import 'package:outpatient_department/screens/patient/patient_history_screen.dart';
import 'package:outpatient_department/widgets/app_bar.dart';
import 'package:outpatient_department/widgets/drawer.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:record_mp3_plus/record_mp3_plus.dart';
import 'package:workmanager/workmanager.dart';
import '../../Controller/AppointmentController.dart';
import '../../Controller/consultation_manual_controller.dart';
import '../../Controller/get_patient_appoinment_controller.dart';
import '../../Controller/login_controller.dart';
import '../../Database/PrescriptionMaster.dart';
import '../../Model/Appointment/PrescriptionResponce.dart';
import '../../Model/Appointment/VoiceAnalyserClass.dart';
import '../../Model/Login/VerifyOTPResponse.dart' show VerifyOtpResponse;
import '../../Model/Login/sync_concierge_responce.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../networking/api_endpoints.dart';
import '../../widgets/AnalyzerLoader.dart';
import '../../widgets/AudioPlayer.dart';
import '../../widgets/LoaderToUploadVoice.dart';
import '../../widgets/StaticAudioPlayer.dart';
import '../../widgets/TeleConsultPopup.dart';
import '../../widgets/searchbar.dart';
import '../consultation/consultation_manual.dart';
import '../consultation/widgets/header.dart';
import '../consultation/widgets/medical_summary_widget.dart';
import 'consultation_manual.dart';
import 'dart:async';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_sound_platform_interface/flutter_sound_recorder_platform_interface.dart'
    show AudioSource;

const theSource = AudioSource.microphone;

class VoiceConsultationScreen extends StatefulWidget {
  final Appointments appointment;
  final AppointmentData? appointmentData;

  const VoiceConsultationScreen(
      {super.key, required this.appointment, this.appointmentData});

  @override
  State<VoiceConsultationScreen> createState() =>
      _VoiceConsultationScreenState();
}

class _VoiceConsultationScreenState extends State<VoiceConsultationScreen>
    with WidgetsBindingObserver {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  bool isSummaryExpanded = false;
  List<File> _uploadedFiles = []; // To store uploaded files
  final ImagePicker _picker = ImagePicker();
  final box = GetStorage();

  StateSetter? _dialogSetState;
  String _msg = "";

  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  bool searchFlag = false;
  bool hideTakePhotoButton = true;
  bool hideWriteNotesButton = true;
  late Appointments appointment;
  bool isExpanded = false;
  String? transcribedText;
  String? recordedAudioFilePath;
  bool isError = false;
  String apiResponseTimestampString = "";
  String apiCallTimestampString = "";

  Codec _codec = Codec.aacADTS;
  String _directoryPath = '';
  String _currentFilePath = ''; // Path for the current recording
  String _currentFilePathMp3 = ''; // Path for the current recording
  FlutterSoundPlayer? _mPlayer = FlutterSoundPlayer();
  FlutterSoundRecorder? _mRecorder = FlutterSoundRecorder();
  bool _mPlayerIsInited = false;
  bool _mRecorderIsInited = false;

  void resetButtonVisibility() {
    box.write('hideTakePhotoButton', false);
    box.write('hideWriteNotesButton', false);
    setState(() {
      hideTakePhotoButton = false;
      hideWriteNotesButton = false;
    });
  }

  final ConsultationManualController _controller =
      ConsultationManualController();
  AppointmentData? getAppointmentData;
  Future<void> _fetchGetAppointmentData(String appointmentId) async {
    if (await Utils.isConnected()) {
      try {
        Utils.onLoading(context);
        final controller = GetPatientAppointmentsController();
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response =
            await controller.getAppointmentData(appointmentId, token);
        print('GetAppointmentData: ${response?.data}');

        if (response != null && response.statusCode == 200) {
          final result = GetAppointmentData.fromJson(response.data);
          setState(() {
            getAppointmentData = result.sData?.appointmentData!;

            if ((getAppointmentData?.helpers?.vitals != null &&
                getAppointmentData!.helpers!.vitals!.isNotEmpty)) {
              String createddate =
                  getAppointmentData!.helpers!.vitals?.last.createdAt ?? '';
              String cleanedCreatedDate =
                  createddate.contains('01-01-1970 05:30:00')
                      ? createddate.replaceAll('01-01-1970 05:30:00', '').trim()
                      : createddate;
              getAppointmentData!.helpers!.vitals?.last.createdAt =
                  cleanedCreatedDate;
            }
          });
        }
      } catch (e) {
      } finally {
        Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> saveConsultationDetails(Map<String, dynamic> requestData) async {
    bool isLoading = false;
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
        SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;
    final String appointmentId =
        widget.appointment.appointmentId?.toString() ?? '';

    try {
      Utils.onLoading(context);
      print("Request Data save: ${jsonEncode(requestData)}");
      var voice = jsonEncode(requestData);
      final response = await _controller.saveManualConsultationDetails(
          appointmentId, requestData, token);

      if (response != null && response.statusCode == 200) {
        Utils.showToastMessage(
            "Received a 200 OK response from the Save Consultation API");
        print("Consultation details saved successfully");
        String successMessage = response.data['sMessage'] ?? "";
        isLoading = true;
        Navigator.pop(context);
      } else {
        Utils.showToastMessage(
            "Received a Error response from the Save Consultation API");
        Utils.showToastMessage(
            'Error ::: ${response?.statusCode ?? ""}, ${response?.statusMessage ?? ''}');
        print("Failed to save consultation details");
      }
    } catch (e) {
      Utils.showToastMessage(
          "An exception occurred in the Save Consultation API");
      Utils.showToastMessage(e.toString());
      print("Error while saving consultation details: $e");
    } finally {
      if (!isLoading) {
        Navigator.pop(context);
      }
    }
  }

  @override
  void initState() {
    openTheRecorder();

    appointment = widget.appointment;

    //uploadFile(appointment);
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final localText = AppLocalizations.of(context)!;

      setState(() {
        _msg = localText.analysingData;
      });
    });

    print('a');
    _mPlayer!.openPlayer().then((value) {
      setState(() {
        _mPlayerIsInited = true;
      });
    });

    /* openTheRecorder().then((value) {
      setState(() {
        _mRecorderIsInited = true;
      });
    });*/

    filteredPatientData = Constant.samplePatientData;
    _searchPatientController.addListener(_filterAppointments);
    var swipedOptions = box.read('swipedOptions')?.cast<String>() ?? [];
    for (var option in swipedOptions) {
      if (option == 'Take Photo') {
        hideTakePhotoButton = false;
      } else if (option == 'Use AI') {
        //hideUseAIButton = false;
      } else if (option == 'Write Clinical Notes') {
        hideWriteNotesButton = false;
      }
    }
    /*var a = box.read('swipedOptions')?.cast<String>() ?? [];

    hideTakePhotoButton = box.read('hideTakePhotoButton') ?? false;
    hideWriteNotesButton = box.read('hideWriteNotesButton') ?? false;*/
  }

  Future<void> reInitRecorder() async {
    try {
      var micStatus = await Permission.microphone.status;

      if (micStatus.isGranted) {
        if (!_mRecorderIsInited || _mRecorder!.isStopped) {
          await openTheRecorder();
          setState(() {});
        }
      }
    } catch (e) {
      print("Reinit error: $e");
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.resumed) {
      reInitRecorder();

      // App came back from background or settings
      openTheRecorder().then((value) {
        if (mounted) {
          setState(() => _mRecorderIsInited = true);
        }
      });
    }
  }

  Future<void> openTheRecorder() async {
    try {
      var status = await Permission.microphone.request();
      if (!status.isGranted) {
        print("Microphone permission denied.");
        return;
      }

      Directory externalDir = Directory('/storage/emulated/0/Download');
      String folder = '${externalDir.path}/MyRecordings';

      Directory(folder).createSync(recursive: true);
      _directoryPath = folder;

      _currentFilePath = _generateFilePath(".aac");

      await _mRecorder!.openRecorder();

      if (!await _mRecorder!.isEncoderSupported(_codec)) {
        throw Exception("WAV codec not supported");
      }

      _mRecorderIsInited = true;
      setState(() {});
    } catch (e) {
      print("Open recorder error: $e");
    }
  }

  String _generateFilePath(String extention) {
    final now = DateTime.now();
    final timestamp =
        '${now.year}_${_twoDigits(now.month)}_${_twoDigits(now.day)}_'
        '${_twoDigits(now.hour)}_${_twoDigits(now.minute)}_${_twoDigits(now.second)}';

    print(
        'path ::::: $_directoryPath/Voice_${widget!.appointment!.appointmentId.toString()}_${timestamp.toString()}$extention');
    return '$_directoryPath/Voice_${widget!.appointment!.appointmentId.toString()}_${timestamp.toString()}$extention';
  }

  String _twoDigits(int n) => n.toString().padLeft(2, '0');
  Future<void> record() async {
    try {
      if (!_mRecorderIsInited) {
        await openTheRecorder();
      }

      File old = File(_currentFilePath);
      if (old.existsSync()) {
        old.deleteSync();
      }

      await _mRecorder!.startRecorder(
        toFile: _currentFilePath,
        codec: _codec,
        audioSource: theSource,
      );

      startRecordMp3();

      setState(() {});
    } catch (e) {
      print("Record error: $e");
    }
  }

  void startRecordMp3() async {
    // bool hasPermission = await checkPermission();
    // if (hasPermission) {

    try {
      String path = _generateFilePath(".mp3");
      _currentFilePathMp3 = path;
      RecordMp3.instance.start(path, (type) {
        //tatusText = "Record error--->$type";
        setState(() {});
      });
    } catch (e) {
      print("1");
    }

    setState(() {});
  }

  void stopRecordMp3() {
    bool s = RecordMp3.instance.stop();
    if (s) {
      // statusText = "Record complete";
      // isComplete = true;
      setState(() {});
    }
  }

  void stopRecorder(Appointments appointment) async {
    try {
      await _mRecorder!.stopRecorder().then((value) {
        setState(() {});
      });
      stopRecordMp3();

      final outputPath = _currentFilePath.replaceAll('.aac', '.mp3');

      // mp3Path = "${dir.path}/record.mp3";

      // await FFmpegKit.execute('-i $_currentFilePath $outputPath');

      /*String mp3Path = _generateFilePath(".mp3");

      final command = '-i $_currentFilePath -codec:a libmp3lame $mp3Path';

      // String outputPath = _currentFilePath.replaceAll('.aac', '.mp3');
      final audioToolkit = FlutterAudioToolkit();

      final outputPath = '${_directoryPath}/converted_audio.mp3';
      // Convert the file
      final result = await audioToolkit.convertAudio(
        inputPath: _currentFilePath,
        outputPath: outputPath,
        format: AudioFormat.m4a,
        // Optional: add progress callback
        onProgress: (progress) {
          print('Conversion progress: ${(progress * 100).toStringAsFixed(1)}%');
        },
      );
      String? _convertedPath = result.outputPath;
      print("_convertedPath: $_convertedPath");

*/
      uploadFile(appointment, _currentFilePathMp3.toString() ?? "");
    } catch (e) {
      print(e);
    }
  }

  void play() {
    _mPlayer!
        .startPlayer(
      fromURI: _currentFilePath,
      whenFinished: () {
        setState(() {});
      },
    )
        .then((value) {
      setState(() {});
    });
  }

  void stopPlayer() {
    _mPlayer!.stopPlayer().then((value) {
      setState(() {});
    });
  }

  void deleteFile() {
    final file = File(_currentFilePath);
    if (file.existsSync()) {
      file.deleteSync();
    }
    setState(() {});
  }

  Future<void> uploadFile(Appointments appointment, String filePath) async {
    // _generateTokenToUploadFile(appointment);
    //_analyzeAudio();
    // await compressWavFile(filePath);

    _analyzeAudio(appointment, _currentFilePathMp3);
  }

  /*Future<void> compressWavFile(String filePath) async {
    final originalFile = File(filePath);

    if (!originalFile.existsSync()) {
      throw Exception('File not found: $filePath');
    }

    // Temporary path for compressed file
    final compressedPath = filePath.replaceAll(".wav", "_compressed.wav");

    // FFmpeg command: reduce sample rate and convert to mono
    final command = '-i "$filePath" -ar 16000 -ac 1 "$compressedPath"';

    final session = await FFmpegKit.execute(command);

    final returnCode = await session.getReturnCode();

    if (returnCode != null && ReturnCode.isSuccess(returnCode)) {
      // Replace original file
      await originalFile.delete(); // delete old WAV
      await File(compressedPath).rename(filePath); // rename compressed to original
      print('WAV file compressed successfully: $filePath');
    } else {
      print('FFmpeg compression failed');
      final failStackTrace = await session.getFailStackTrace();
      print(failStackTrace);
    }
  }*/

  VoiceAnalyserClass? tokenResponse;

  String getDayWithSuffix(int day) {
    if (day >= 11 && day <= 13) {
      return '${day}th';
    }
    switch (day % 10) {
      case 1:
        return '${day}st';
      case 2:
        return '${day}nd';
      case 3:
        return '${day}rd';
      default:
        return '${day}th';
    }
  }

  final Appointmentcontroller appointmentcontroller = Appointmentcontroller();
  PrescriptionResponce? prescriptionResponce;

  Future<String> getPrescription(var medicineName) async {
    try {
      final requestData = {
        "keyword": medicineName,
      };
      var clinicResponse = box.read(Constant.clinicTokenResponse);
      if (clinicResponse == null) {
        debugPrint("Clinic response is null.");
        return '';
      }
      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      String token = selectClinicResponse.sData?.sAuthToken ?? '';
      final response =
          await appointmentcontroller.getPrescription(requestData, token);
      if (response?.statusCode == 200 && response?.data != null) {
        prescriptionResponce = PrescriptionResponce.fromJson(response!.data);
        if (prescriptionResponce?.sData?.prescriptions != null &&
            prescriptionResponce?.sData?.prescriptions != []) {
          return prescriptionResponce?.sData?.prescriptions?[0].drugId ?? '';
        }
        debugPrint(
            "Message: ${prescriptionResponce?.sMessage ?? 'No message'}");
      } else {
        debugPrint(
            "API Error: ${response?.statusCode} - ${response?.statusMessage}");
      }
    } catch (e) {
      debugPrint("Exception occurred: $e");
    }
    return '';
  }

  Future<Map<String, String>> getPrescriptionDetails(
      String medicineName) async {
    try {
      List<Map<String, dynamic>> results =
          await PrescriptionMasterTable.fetchRecords(
        'isactive = ?',
        ['1'],
      );

      if (results.isNotEmpty) {
        for (var row in results) {
          final data = json.decode(row['response']);
          final sData = data['sData'];
          final prescriptions = sData['prescriptions'];

          // Find the first matching item
          var match = prescriptions.firstWhere(
            (item) =>
                item['drug_name'].toString().toLowerCase() ==
                medicineName.toLowerCase(),
            orElse: () => null,
          );

          if (match != null) {
            String drugId = match['drug_id']?.toString() ?? '';
            String genericName = match['generic_name']?.toString() ?? '';
            return {
              'drug_id': drugId,
              'generic_name': genericName,
            };
          }
        }
      }
    } catch (e) {
      print('Error in getPrescriptionDetails: $e');
    }

    // Return empty values if not found
    return {
      'drug_id': '0',
      'generic_name': '',
    };
  }

  /*Future<String> getPrescriptionDetails(var medicineName) async {
    try {
      List<Map<String, dynamic>> results =
      await PrescriptionMasterTable.fetchRecords(
        'isactive = ?',
        ['1'],
      );

      if (results.isNotEmpty) {
        // Loop through the results and print to the console
        for (var row in results) {

          final data = json.decode(row['response']);
          final sData = data['sData'];
          final prescriptions = sData['prescriptions'];

          // Filter drug_ids with a specific drug_name
         // String targetDrugName = 'Paracetamol';
          List<String> matchingDrugIds = prescriptions
              .where((item) => item['drug_name'].toString().toLowerCase() == medicineName.toLowerCase())
              .map<String>((item) => item['drug_id'].toString())
              .toList();

          print('Drug IDs for "$medicineName": $matchingDrugIds');
          //final res = jsonDecode(row['response']);
          return matchingDrugIds[0]??'';
          // PrescriptionResponce prescriptionResponce = PrescriptionResponce.fromJson(res);

          print("avshgf");
        }
      }
    }
    catch(e){
      print(e);
    }
    return '0';
  }
*/

/*
  void showVoiceDialog(BuildContext context,String filepath) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.white,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            // Save the setState so you can call it from outside
            _dialogSetState = setState;
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment:
                    CrossAxisAlignment.center, // Center horizontally
                children: [
                  if (!isError) const VoiceWaveLoader(),
                  if (isError) Icon(Icons.error, color: Colors.red, size: 50),
                  Center(
                    child: Text(
                      _msg,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ),
                  if (isError) AudioPlayerWidget(filePath: filepath ?? ""),
                ],
              ),
            );
          },
        );
      },
    );
  }
*/
  /* void showVoiceDialog(BuildContext context, String filepath) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.white,
      builder: (BuildContext context) {
        // File size string
        String fileSizeText = "";
        if (filepath.isNotEmpty) {
          try {
            final fileSize = File(filepath).lengthSync();
            final sizeInKB = fileSize / 1024;
            fileSizeText = sizeInKB > 1024
                ? "${(sizeInKB / 1024).toStringAsFixed(2)} MB"
                : "${sizeInKB.toStringAsFixed(2)} KB";
          } catch (e) {
            fileSizeText = "Unknown size";
          }
        }

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            _dialogSetState = setState; // Save state updater for external use
            return PopScope(
              canPop: false,
              child: Material(
                color: Colors.white,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: isError
                      ? Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                                child: Icon(Icons.error_outline,
                                    color: Colors.red, size: 50)),
                            const SizedBox(height: 20),
                            Flexible(
                              child: Text(
                                _msg,
                                textAlign: TextAlign.left,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                  decoration: TextDecoration.none,
                                ),
                              ),
                            ),

                            const SizedBox(height: 20),

                            // Summary Section

                            const Text(
                              "Summary",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Builder(
                              builder: (_) {
                                try {
                                  DateTime apiCallTime =
                                      DateTime.parse(apiCallTimestampString);
                                  DateTime apiResponseTime = DateTime.parse(
                                      apiResponseTimestampString);

                                  final difference =
                                      apiResponseTime.difference(apiCallTime);

                                  final minutes = difference.inMinutes;
                                  final seconds = difference.inSeconds % 60;
                                  final milliseconds =
                                      difference.inMilliseconds % 1000;

                                  final formattedDifference =
                                      "$minutes min $seconds sec $milliseconds ms";

                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                          "API Call Time: ${apiCallTime.toLocal()}"),
                                      Text(
                                          "API Response Time: ${apiResponseTime.toLocal()}"),
                                      Text("Difference: $formattedDifference"),
                                    ],
                                  );
                                } catch (e) {
                                  return const Text(
                                    "Error getting API timestamps",
                                    style: TextStyle(color: Colors.red),
                                  );
                                }
                              },
                            ),

                            const SizedBox(height: 30),

                            // Audio Player
                            AudioPlayerWidget(filePath: filepath),

                            const SizedBox(height: 6),

                            // File Size
                            if (fileSizeText.isNotEmpty)
                              Text(
                                "File Size: $fileSizeText",
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey,
                                ),
                              ),

                            const SizedBox(height: 20),

                            // Retry Button
                            Center(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          VoiceConsultationScreen(
                                        appointment: widget.appointment,
                                      ),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.refresh,
                                    color: Colors.white),
                                label: const Text(
                                  "Retry",
                                  style: TextStyle(color: Colors.white),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.blue,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 12),
                                  textStyle: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Center(child: VoiceWaveLoader()),
                              const SizedBox(height: 20),
                              Flexible(
                                child: Text(
                                  _msg,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            );
          },
        );
      },
    );
  }
*/

  void showVoiceDialog(BuildContext context, String filepath) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.2), // slight dim
      builder: (BuildContext context) {
        // File size string
        String fileSizeText = "";
        if (filepath.isNotEmpty) {
          try {
            final fileSize = File(filepath).lengthSync();
            final sizeInKB = fileSize / 1024;
            fileSizeText = sizeInKB > 1024
                ? "${(sizeInKB / 1024).toStringAsFixed(2)} MB"
                : "${sizeInKB.toStringAsFixed(2)} KB";
          } catch (e) {
            fileSizeText = "Unknown size";
          }
        }

        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            _dialogSetState = setState;

            return PopScope(
              canPop: false,
              child: Container(
                //filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6), // 🔥 BLUR ADDED
                child: Material(
                  color: Colors.white, // 🔥 FROSTED BACKGROUND
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: isError
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Center(
                                child: Icon(Icons.error_outline,
                                    color: Colors.red, size: 50),
                              ),
                              const SizedBox(height: 20),

                              Flexible(
                                child: Text(
                                  _msg,
                                  textAlign: TextAlign.left,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black,
                                    decoration: TextDecoration.none,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),

                              const Text(
                                "Summary",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 8),

                              Builder(
                                builder: (_) {
                                  try {
                                    DateTime apiCallTime =
                                        DateTime.parse(apiCallTimestampString);
                                    DateTime apiResponseTime = DateTime.parse(
                                        apiResponseTimestampString);

                                    final difference =
                                        apiResponseTime.difference(apiCallTime);

                                    final minutes = difference.inMinutes;
                                    final seconds = difference.inSeconds % 60;
                                    final milliseconds =
                                        difference.inMilliseconds % 1000;

                                    final formattedDifference =
                                        "$minutes min $seconds sec $milliseconds ms";

                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "API Call Time: ${apiCallTime.toLocal()}",
                                        ),
                                        Text(
                                          "API Response Time: ${apiResponseTime.toLocal()}",
                                        ),
                                        Text(
                                            "Difference: $formattedDifference"),
                                      ],
                                    );
                                  } catch (e) {
                                    return const Text(
                                      "Error getting API timestamps",
                                      style: TextStyle(color: Colors.red),
                                    );
                                  }
                                },
                              ),

                              const SizedBox(height: 30),

                              // Audio player
                              AudioPlayerWidget(filePath: filepath),

                              const SizedBox(height: 6),

                              // File Size
                              if (fileSizeText.isNotEmpty)
                                Text(
                                  "File Size: $fileSizeText",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),

                              const SizedBox(height: 20),

                              Center(
                                child: ElevatedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            VoiceConsultationScreen(
                                                appointment:
                                                    widget.appointment),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.refresh,
                                      color: Colors.white),
                                  label: const Text(
                                    "Retry",
                                    style: TextStyle(color: Colors.white),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 12),
                                    textStyle: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Center(child: VoiceWaveLoader()),
                                const SizedBox(height: 20),
                                Flexible(
                                  child: Text(
                                    _msg,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.black,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void updateVoiceDialogMsg(String newMsg) {
    _msg = newMsg;
    if (_dialogSetState != null) {
      _dialogSetState!(() {}); // Rebuild the dialog
    }
  }

  Future<void> saveChat(
      String appointment_id, String transcript_audio, String file_path) async {
    try {
      await VAMasterTable.initializeDatabase();

      final box = GetStorage();

      String userTypeId = box.read(Constant.userTypeId);

      Map<String, dynamic> data = {
        'appointment_id': appointment_id,
        'transcript_audio': transcript_audio,
        'file_path': file_path,
        'isactive': '1',
        'created_by': userTypeId,
        'created_dt': DateTime.now().toIso8601String(),
      };

      int result = await VAMasterTable.insert(data);
    } catch (e) {
      print(e);
    }
  }

  String logMultipartRequest(http.MultipartRequest request) {
    final requestMap = {
      "method": request.method,
      "url": request.url.toString(),
      "headers": request.headers,
      "fields": request.fields,
      "files": request.files.map((f) => f.filename).toList(),
    };

    String requestBodyString = jsonEncode(requestMap);
    return requestBodyString;
  }

  Future<VoiceAnalyserClass?> _analyzeAudio(
      Appointments appointment, String filePath) async {
    final localText = AppLocalizations.of(context)!;
    updateVoiceDialogMsg(localText.analysingData);
    if (await Utils.isConnected()) {
      String requestVoiceAnalysisBody = '';
      String responseVoiceAnalysisBody = '';
      String errorResponse = '';
      setState(() {
        isError = false;
        apiCallTimestampString = DateTime.now().toIso8601String();
      });
      showVoiceDialog(context, filePath);

      String getAudioDurationInMinute =
          (await Utils.getAudioDurationInMinute(_currentFilePathMp3) ?? 0)
              .toString();

      String fileSizeText = "";
      if (_currentFilePathMp3.isNotEmpty) {
        try {
          final fileSize = File(_currentFilePathMp3).lengthSync();
          final sizeInKB = fileSize / 1024;
          fileSizeText = sizeInKB > 1024
              ? "${(sizeInKB / 1024).toStringAsFixed(2)} MB"
              : "${sizeInKB.toStringAsFixed(2)} KB";
        } catch (e) {
          fileSizeText = "Unknown size";
        }
      }
      DateTime now = DateTime.now(); // Current date and time
      String dayWithSuffix = getDayWithSuffix(now.day);
      String formattedTime = DateFormat('MMMM yyyy h:mm a').format(now);

      String analysedTime = '$dayWithSuffix $formattedTime';
      print(analysedTime); // Output: 10th March 2025 2:46 PM

      String audioLength =
          (await Utils.getAudioDuration(_currentFilePathMp3) ?? 0).toString();
      print("Audio Length: $audioLength seconds");
      var clinicResponse = box.read(Constant.clinicTokenResponse);
      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      String token = selectClinicResponse.sData!.sAuthToken!;
      Utils.showToastMessage(
          "Starting voice analysis method and preparing the request body.");

      // ✅ Schedule background task
      final taskId = "voice-${DateTime.now().millisecondsSinceEpoch}";
      await Workmanager().registerOneOffTask(
        taskId,
        'voiceAnalyserTask',
        inputData: {
          'url': '${ApiEndpoints.baseUrl}/voice_analyser/fetch/data',
          'token': token,
          'filePath': filePath,
          'appointmentId': appointment.appointmentId ?? "",
          'audioLength': audioLength,
        },
        constraints: Constraints(
          networkType: NetworkType.connected,
        ),
      );

      try {
        final String url = '${ApiEndpoints.baseUrl}/voice_analyser/fetch/data';

        final request = http.MultipartRequest('POST', Uri.parse(url))
          ..headers['Authorization'] = 'Bearer $token'
          ..fields['translate'] = '1'
          ..fields['appointment_id'] =
              (appointment.appointmentId ?? "").toString()
          ..fields['audio_length'] = audioLength;

        request.files.add(await http.MultipartFile.fromPath(
          'audio',
          _currentFilePathMp3,
        ));

        await Future.delayed(Duration(seconds: 5));

        updateVoiceDialogMsg(localText.consultationDataGathered);
        setState(() {
          isError = false;
        });

        Utils.showToastMessage("Call Voice Analyser api");

        requestVoiceAnalysisBody = logMultipartRequest(request);

        var response = await request.send();

        if (response.statusCode == 200) {
          Utils.showToastMessage(
              "Received a 200 OK response from the Voice Analyser API and preparing Save consultation request body");
          final jsonResponse = await response.stream.bytesToString();
          var respo = jsonDecode(jsonResponse);

          var decoded = jsonDecode(jsonResponse); // Map or List
          responseVoiceAnalysisBody = jsonEncode(decoded);
          tokenResponse = VoiceAnalyserClass.fromJson(respo);
          setState(() {
            transcribedText = tokenResponse?.sData?.transcribedAudio;
            recordedAudioFilePath = _currentFilePathMp3;
            isExpanded = true;
          });

          saveChat((appointment.appointmentId ?? "").toString(),
              transcribedText ?? "", _currentFilePathMp3 ?? "");

          await Future.delayed(Duration(seconds: 5));

          updateVoiceDialogMsg(localText.consultationAboutToComplete);
          setState(() {
            isError = false;
          });

          await Future.delayed(Duration(seconds: 2));

          Navigator.pop(context);
          Utils.showToastMessage('Uploaded Successfully.');

          final prescriptionList =
              tokenResponse?.sData?.analyzedData?.prescription;
          /*final prescriptionItems = prescriptionList != null
              ? await Future.wait(prescriptionList.map((med) async {
                  final drugId = await getPrescription(med.medicine);
                  if(drugId.isNotEmpty){
                    return {
                      "drug_id": drugId,
                      "strength": med.strength ?? "",
                      "roa": "",
                      "dosage": "",
                      "frequency": med.frequency ?? "",
                      "no_of_days": med.days?.toString() ?? "",
                      "start_date": "",
                      "end_date": "",
                      "formulation": med.formulation ?? "",
                      "quantity": ""
                    };
                  }
                }))
              : [];*/

          ////merge Prescriptions
          final analyzedPrescriptions = prescriptionList != null
              ? await Future.wait(
                  prescriptionList.map((med) async {
                    final result =
                        await getPrescriptionDetails(med.medicine ?? '');
                    //if (drugId.isNotEmpty) {
                    return {
                      'drug_id': result['drug_id'],
                      'name': med.medicine ?? '',
                      "drug_name": med.medicine ?? '',
                      "drug_generic_name": med.medicine ?? '',
                      "drug_category": "A",
                      'strength': med.strength ?? '',
                      'roa': '',
                      'formulation': med.formulation ?? '',
                      'dosage': '',
                      'frequency': med.frequency ?? '',
                      'days': med.days?.toString() ?? '',
                      'instructions': '',
                      'quantity': '',
                      'start_date': '',
                      'end_date': '',
                    };
                    //}
                    //return null;
                  }),
                ).then(
                  (items) => items.whereType<Map<String, dynamic>>().toList())
              : [];
          var mergedPrescriptionList = [];
          if (widget.appointmentData?.helpers?.prescription?.items != null &&
              widget
                  .appointmentData!.helpers!.prescription!.items!.isNotEmpty) {
            // 2. Prepare list from getAppointmentData helpers
            final selectedMedicines = widget
                    .appointmentData?.helpers?.prescription?.items
                    ?.map((prescription) {
                  return {
                    'drug_id': prescription.drugId?.toString() ?? "",
                    'name': prescription.name ?? "",
                    "drug_name": prescription.drugName ?? '',
                    "drug_generic_name": prescription.genericName,
                    "drug_category": "A",
                    'strength': prescription.strength ?? "",
                    'roa': prescription.roa?.toString() ?? "",
                    'formulation': prescription.formulation?.toString() ?? "",
                    'dosage': prescription.dosage ?? "",
                    'frequency': prescription.frequency ?? "",
                    'days': prescription.noOfDays?.toString() ?? "",
                    'instructions': '',
                    'quantity': prescription.quality ?? "",
                    'start_date': prescription.startDate?.toString() ?? "",
                    'end_date': prescription.endDate?.toString() ?? "",
                  };
                }).toList() ??
                [];

            // Merge both lists and remove duplicates based on drug_id
            final mergedMap = <String, Map<String, dynamic>>{};

            /*// Add selectedMedicines first
            for (var med in selectedMedicines) {
              final drugId = med['drug_id'] ?? '';
              if (drugId.isNotEmpty) {
                mergedMap[drugId] = med;
              }
            }

            // Add analyzedPrescriptions, but skip if already present
            for (var med in analyzedPrescriptions) {
              final drugId = med['drug_id'] ?? '';
              if (drugId.isNotEmpty && !mergedMap.containsKey(drugId)) {
                mergedMap[drugId] = med;
              }
            }*/

            // Add analyzedPrescriptions, but skip if already present
            for (var med in analyzedPrescriptions) {
              final drugId = med['drug_id'] ?? '';
              if (drugId.isNotEmpty) {
                mergedMap[drugId] = med;
              }
            }

            for (var med in selectedMedicines) {
              final drugId = med['drug_id'] ?? '';
              if (drugId.isNotEmpty && !mergedMap.containsKey(drugId)) {
                mergedMap[drugId] = med;
              }
            }

            mergedPrescriptionList = mergedMap.values.toList();

            // 3. Merge both lists
            // mergedPrescriptionList = [...selectedMedicines, ...analyzedPrescriptions];
          } else {
            mergedPrescriptionList = analyzedPrescriptions;
          }

          //merge DoctorNotes
          final advice = tokenResponse?.sData?.analyzedData?.advice?.trim();
          final doctorNotes =
              widget.appointmentData?.helpers?.doctorNotes?.toString().trim();

          final mergedDoctorNotes = [
            if (advice != null && advice.isNotEmpty) advice,
            if (doctorNotes != null && doctorNotes.isNotEmpty) doctorNotes,
          ].join('\n');

          /*List<String> recommendations =
              tokenResponse?.sData?.analyzedData?.recommendations ?? [];*/
          /*List<Map<String, dynamic>> formattedRecommendations =
              recommendations.asMap().entries.map((entry) {
            int index = entry.key;
            String recommendation = entry.value;
            return {
              // "id":"",
              "service_name": recommendation,
              "service_id": recommendation,
              "reason": ""
            };
          }).toList();*/

          //Merge recommendations
          var mergedRecommendations = [];
          List<String> recommendations =
              tokenResponse?.sData?.analyzedData?.recommendations ?? [];
          // Extract recommendation strings from both sources
          final recFromAnalyzed = recommendations; // List<String>

          if (widget.appointmentData?.helpers?.recommendations != null) {
            final recFromHelper = widget
                    .appointmentData?.helpers?.recommendations
                    ?.map((r) => r.serviceName ?? '')
                    .where((name) => name.isNotEmpty)
                    .toList() ??
                [];

            // Merge and remove duplicates
            mergedRecommendations = [
              ...recFromAnalyzed,
              ...recFromHelper,
            ].toSet().toList(); // Unique entries
          } else {
            mergedRecommendations = recFromAnalyzed;
          }

          //Merge Complaints
          // Convert to desired map format
          final formattedRecommendations =
              mergedRecommendations.map((recommendation) {
            return {
              "service_name": recommendation,
              "service_id": recommendation,
              "reason": "",
            };
          }).toList();

          final analyzedComplaints = tokenResponse
                  ?.sData?.analyzedData?.chiefComplaints
                  ?.map((complaint) {
                final text = complaint.complaint ?? 'Unknown Complaint';
                final duration = complaint.duration?.toString().trim();
                final unit = complaint.unit?.trim();

                if ((duration == null || duration.isEmpty) &&
                    (unit == null || unit.isEmpty)) {
                  return text;
                } else {
                  return '$text (${duration ?? ''} ${unit ?? ''})';
                }
              }).toList() ??
              [];

          var mergedUniqueComplaints = [];
          if (widget.appointmentData?.helpers?.complaints != null) {
            final helperComplaints = widget.appointmentData?.helpers?.complaints
                    ?.map((c) => c.text ?? 'Unknown Complaint')
                    .toSet()
                    .toList() ??
                [];

            // Merge and remove duplicates
            mergedUniqueComplaints =
                {...analyzedComplaints, ...helperComplaints}.toList();
          } else {
            mergedUniqueComplaints = analyzedComplaints;
          }

          // Set to controller
          //  complaintsController.text = mergedUniqueComplaints.join(', ');

          List<Map<String, String>>? icd10Codes = [];
          if (widget.appointmentData?.helpers?.diagnosis?.icd10Codes != null &&
              widget.appointmentData!.helpers!.diagnosis!.icd10Codes!
                  .isNotEmpty) {
            icd10Codes = widget.appointmentData?.helpers?.diagnosis!.icd10Codes!
                .map((item) {
              return {
                'code': item.code ?? '',
                'description': item.text ?? '',
                'text': '${item.code}: ${item.text}',
              };
            }).toList();
          }

          //diagnosis
          final helperDiagnosis = widget
              .appointmentData?.helpers?.diagnosis?.provisionalDiagnosis
              ?.trim();
          final analyzedDiagnosis =
              tokenResponse?.sData?.analyzedData?.provisionalDiagnosis?.trim();

          // Combine, remove nulls/empties, remove duplicates
          final mergedDiagnosis = {
            if (helperDiagnosis != null && helperDiagnosis.isNotEmpty)
              helperDiagnosis,
            if (analyzedDiagnosis != null && analyzedDiagnosis.isNotEmpty)
              analyzedDiagnosis,
          }.toSet().toList().join(', ');

          //followup
          final instruction1 =
              widget.appointmentData?.helpers?.followup?.instruction?.trim();
          final instruction2 = tokenResponse
              ?.sData?.analyzedData?.followUp?.instructions
              ?.trim();

          final mergedFollowupInstructions = {
            if (instruction1 != null && instruction1.isNotEmpty) instruction1,
            if (instruction2 != null && instruction2.isNotEmpty) instruction2,
          }.toList().join(', ');

          var followUpDate = '';
          if (tokenResponse?.sData?.analyzedData?.followUp?.followUpDate ==
              null) {
            followUpDate =
                widget.appointmentData?.helpers?.followup?.date ?? '';
          } else {
            followUpDate =
                tokenResponse?.sData?.analyzedData?.followUp?.followUpDate ??
                    '';
          }

          final analyzedInstructions = tokenResponse
                  ?.sData?.analyzedData?.prescription
                  ?.map((prescription) => prescription.instruction?.trim())
                  .where((i) => i != null && i.isNotEmpty)
                  .cast<String>()
                  .toList() ??
              [];

          final helperInstruction = widget
              .appointmentData?.helpers?.prescription?.instruction
              ?.trim();

          final mergedInstructions = {
            ...analyzedInstructions,
            if (helperInstruction != null && helperInstruction.isNotEmpty)
              helperInstruction,
          }.toList().join(', ');

          final prescriptionInstruction =
              mergedInstructions.isNotEmpty ? mergedInstructions : '';

          List<Map<String, dynamic>> vitals = [];

          if (widget.appointmentData?.helpers?.vitals != null &&
              widget.appointmentData!.helpers!.vitals!.isNotEmpty) {
            var latestVitalSet = widget.appointmentData!.helpers!.vitals!.last;
            List<VitalsData> vitalList = latestVitalSet.vitals ?? [];

            try {
              for (var vital in vitalList) {
                String vitalShortCode = vital.vitalShortCode ?? '';
                String vitalName = vital.vitalName ?? '';
                String vitalId = vital.vitalId ?? '';
                List<FieldsAppt> fields = vital.fields ?? [];

                for (var field in fields) {
                  String fieldId = field.fieldId ?? '';
                  String value = field.value ?? '';

                  switch (vitalShortCode) {
                    case 'Temp':
                      if (tokenResponse
                                  ?.sData?.analyzedData?.vital?.temp?.unit !=
                              null &&
                          tokenResponse
                                  ?.sData?.analyzedData?.vital?.temp?.unit !=
                              '') {
                        field.fieldUnit = tokenResponse
                            ?.sData?.analyzedData?.vital?.temp?.unit;
                      }
                      if (tokenResponse
                                  ?.sData?.analyzedData?.vital?.temp?.value !=
                              null &&
                          tokenResponse
                                  ?.sData?.analyzedData?.vital?.temp?.value !=
                              '') {
                        field.value = tokenResponse
                            ?.sData?.analyzedData?.vital?.temp?.value
                            .toString();
                      }
                      break;
                    /*case 'HR':
                      hrController.text = value;
                      field.value = hrController.text;
                      break;*/
                    case 'BP':
                      if (fieldId == '14') {
                        if (tokenResponse
                                    ?.sData?.analyzedData?.vital?.bp?.unit !=
                                null &&
                            tokenResponse
                                    ?.sData?.analyzedData?.vital?.bp?.unit !=
                                '') {
                          field.fieldUnit = tokenResponse
                              ?.sData?.analyzedData?.vital?.bp?.unit;
                        }
                        if (tokenResponse?.sData?.analyzedData?.vital?.bp
                                    ?.systolic !=
                                null &&
                            tokenResponse?.sData?.analyzedData?.vital?.bp
                                    ?.systolic !=
                                '') {
                          field.value = tokenResponse
                              ?.sData?.analyzedData?.vital?.bp?.systolic
                              .toString();
                        }
                      } else if (fieldId == '15') {
                        if (tokenResponse
                                    ?.sData?.analyzedData?.vital?.bp?.unit !=
                                null &&
                            tokenResponse
                                    ?.sData?.analyzedData?.vital?.bp?.unit !=
                                '') {
                          field.fieldUnit = tokenResponse
                              ?.sData?.analyzedData?.vital?.bp?.unit;
                        }
                        if (tokenResponse?.sData?.analyzedData?.vital?.bp
                                    ?.diastolic !=
                                null &&
                            tokenResponse?.sData?.analyzedData?.vital?.bp
                                    ?.diastolic !=
                                '') {
                          field.value = tokenResponse
                              ?.sData?.analyzedData?.vital?.bp?.diastolic
                              .toString();
                        }
                      }

                      break;
                  }
                }

                vitals.add({
                  'vital_name': vitalName,
                  'vital_short_code': vitalShortCode,
                  'vital_id': vitalId,
                  'fields': fields,
                });
              }
            } catch (e) {
              print('Vitals error: $e');
            }

            // Debugging output
            print('Vitals set: ${json.encode(vitals)}');
          } else {
            vitals = [
              {
                "vital_name": "Temperature",
                "vital_short_code": "Temp",
                "vital_id": "1",
                "fields": [
                  {
                    "id": "",
                    "field_id": "1",
                    "field_unit":
                        tokenResponse?.sData?.analyzedData?.vital?.temp?.unit ??
                            "",
                    "separator": "No Separator",
                    "value": tokenResponse
                            ?.sData?.analyzedData?.vital?.temp?.value
                            .toString() ??
                        "",
                  }
                ]
              },
              {
                "vital_name": "Blood Pressure",
                "vital_short_code": "BP",
                "vital_id": "14",
                "fields": [
                  {
                    "id": "",
                    "field_id": "14",
                    "field_unit":
                        tokenResponse?.sData?.analyzedData?.vital?.bp?.unit ??
                            "",
                    "separator": "/",
                    "value": tokenResponse
                            ?.sData?.analyzedData?.vital?.bp?.systolic
                            .toString() ??
                        "",
                  },
                  {
                    "id": "",
                    "field_id": "15",
                    "field_unit":
                        tokenResponse?.sData?.analyzedData?.vital?.bp?.unit ??
                            "",
                    "separator": "No Separator",
                    "value": tokenResponse
                            ?.sData?.analyzedData?.vital?.bp?.diastolic
                            .toString() ??
                        "",
                  }
                ]
              },

              //         "type": "spo2",
              //         "value": tokenResponse?.sData?.analyzedData?.vital?.spo2?.value.toString() ?? "",
              //         "unit": tokenResponse?.sData?.analyzedData?.vital?.spo2?.unit ?? ""
              //       }
            ];
          }

          final Map<String, dynamic> requestData = {
            "diagnosis": {
              "provisional_diagnosis": mergedDiagnosis ?? "",
              "icd10_codes": icd10Codes,
            },
            "recommendations": formattedRecommendations,
            "followup": {
              "date": followUpDate ?? "",
              "instruction": mergedFollowupInstructions ?? ""
            },
            "symptoms": [
              {
                "selected": 'true',
                "disabled": "",
                "text": "",
                "id": "",
                "title": ""
              }
            ],
            "complaints": [
              {
                "text": mergedUniqueComplaints.join(', ') ?? '',
                "id": mergedUniqueComplaints.join(', ') ?? '',
                "days": ""
              }
            ],
            "vitals": [
              {"created_at": "", "set_id": "", "vitals": vitals},
              // important
//               {
              //         "type": "spo2",
              //         "value": tokenResponse?.sData?.analyzedData?.vital?.spo2?.value.toString() ?? "",
              //         "unit": tokenResponse?.sData?.analyzedData?.vital?.spo2?.unit ?? ""
              //       }
            ],
            /*"vitals": [
              {
                "created_at": "",
                "set_id": "",
                "vitals": [
                  {
                    "vital_name": "Temperature",
                    "vital_short_code": "Temp",
                    "vital_id": "1",
                    "fields": [
                      {
                        "id": "",
                        "field_id": "1",
                        "field_unit": tokenResponse
                                ?.sData?.analyzedData?.vital?.temp?.unit ??
                            "",
                        "separator": "No Separator",
                        "value": tokenResponse
                                ?.sData?.analyzedData?.vital?.temp?.value
                                .toString() ??
                            "",
                      }
                    ]
                  },
                  {
                    "vital_name": "Blood Pressure",
                    "vital_short_code": "BP",
                    "vital_id": "14",
                    "fields": [
                      {
                        "id": "",
                        "field_id": "14",
                        "field_unit": tokenResponse
                                ?.sData?.analyzedData?.vital?.bp?.unit ??
                            "",
                        "separator": "/",
                        "value": tokenResponse
                                ?.sData?.analyzedData?.vital?.bp?.systolic
                                .toString() ??
                            "",
                      },
                      {
                        "id": "",
                        "field_id": "15",
                        "field_unit": tokenResponse
                                ?.sData?.analyzedData?.vital?.bp?.unit ??
                            "",
                        "separator": "No Separator",
                        "value": tokenResponse
                                ?.sData?.analyzedData?.vital?.bp?.diastolic
                                .toString() ??
                            "",
                      }
                    ]
                  },
                ]
              },
              // important
//               {
              //         "type": "spo2",
              //         "value": tokenResponse?.sData?.analyzedData?.vital?.spo2?.value.toString() ?? "",
              //         "unit": tokenResponse?.sData?.analyzedData?.vital?.spo2?.unit ?? ""
              //       }
            ],*/
            // "vitals":
            //   [
            //     if (tokenResponse?.sData?.analyzedData?.vital?.temp?.value != null)
            //       {
            //         "type": "temp",
            //         "value": tokenResponse?.sData?.analyzedData?.vital?.temp?.value.toString() ?? "",
            //         "unit": tokenResponse?.sData?.analyzedData?.vital?.temp?.unit ?? ""
            //       },
            //     if (tokenResponse?.sData?.analyzedData?.vital?.bp?.systolic != null)
            //       {
            //         "type": "bp",
            //         "systolic": tokenResponse?.sData?.analyzedData?.vital?.bp?.systolic.toString() ?? "",
            //         "diastolic": tokenResponse?.sData?.analyzedData?.vital?.bp?.diastolic.toString() ?? "",
            //         "unit": tokenResponse?.sData?.analyzedData?.vital?.bp?.unit ?? ""
            //       },
            //     if (tokenResponse?.sData?.analyzedData?.vital?.spo2?.value != null &&
            //         tokenResponse?.sData?.analyzedData?.vital?.spo2?.value != 0)
            //       {
            //         "type": "spo2",
            //         "value": tokenResponse?.sData?.analyzedData?.vital?.spo2?.value.toString() ?? "",
            //         "unit": tokenResponse?.sData?.analyzedData?.vital?.spo2?.unit ?? ""
            //       }
            //   ],
            "prescription": {
              "instruction": prescriptionInstruction ?? "",
              "items": mergedPrescriptionList
            },
            "observations": [],
            "attachments": [],
            "covid19": [],
            "vaccination": {},
            "history": "",
            "doctor_notes": mergedDoctorNotes,
            "treatment": "",
            "is_data_generated_from_analyzed_notes": "true"
          };

          // Call saveConsultationDetails with the mapped data
          Utils.showToastMessage("Call Save Consultation API");
          await saveConsultationDetails(requestData);
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => DoctorNotesAnalyzerVC(
                  appointment: appointment,
                  voiceAnalyserClass: tokenResponse,
                  currentFilePath: _currentFilePath,
                  analysedTime: analysedTime,
                  audioLength: getAudioDurationInMinute),
            ),
          );

          print("===== Token Response =====");
          print("Parsed Object (JSON): ${jsonEncode(tokenResponse)}");
          print("==========================");
          return tokenResponse;
        } else {
          errorResponse = response.reasonPhrase ?? '';
          Utils.showToastMessage(
              "Received a Error response from the Voice Analyser API\nFile Size :$fileSizeText");
          updateVoiceDialogMsg(
              'Error ::: \nFile Size :$fileSizeText \n ${response.statusCode}, ${response.reasonPhrase}');

          setState(() {
            isError = true;
            apiResponseTimestampString = DateTime.now().toIso8601String();
          });

          //Utils.showToastMessage('Error ::: ${response.statusCode}, ${response.reasonPhrase}');
          print('Error ::: ${response.statusCode}, ${response.reasonPhrase}');
          // Navigator.pop(context); // Close loader on error
        }
      } catch (e) {
        errorResponse = e.toString() ?? '';
        Utils.showToastMessage(
            "An exception occurred in the Voice Analyser API\nFile Size :$fileSizeText");
        updateVoiceDialogMsg('Exception ::: \nFile Size :$fileSizeText\n $e');
        setState(() {
          isError = true;
          apiResponseTimestampString = DateTime.now().toIso8601String();
        });
        //Utils.showToastMessage(e.toString());
        print('Exception ::: $e');
        //Navigator.pop(context); // Close loader on exception
      } finally {
        syncConcierge(requestVoiceAnalysisBody, responseVoiceAnalysisBody,
            errorResponse, fileSizeText);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  SyncConciergeResponce? syncConciergeResponce;
  VerifyOtpResponse? verifyOtpResponse;
  Future<void> syncConcierge(var requestVoiceAnalysisBody,
      var responseVoiceAnalysisBody, var errorResponse, var fileSize) async {
    final loginController = LoginUserController();
    String currentDateTime =
        DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.now());
    final String? deviceUid = await Utils.getDeviceId();

    var userName = '';
    try {
      var loginresponse = box.read(Constant.loginResponse);
      if (loginresponse != null && loginresponse != '') {
        verifyOtpResponse =
            VerifyOtpResponse.fromJson(json.decode(loginresponse));
      }
      userName = box.read(Constant.userName);
    } catch (e) {}

    // {"iStaffType":"Doctor","iStaffTypeID":"3","iStaffName":"Rohit ","iStaffNo":"THA01-12538-Q"}
    final requestData = {
      "app_logs": [
        {
          //"local_id": user['user_id'].toString(),
          "username": userName ?? 'unknown',
          "appointment_id": appointment.appointmentId,
          "patient_id": appointment.patientId,
          "fullname": verifyOtpResponse?.sData?.iStaffDetails?.iStaffName ??
              'Unknown User',
          "iStaffType": verifyOtpResponse?.sData?.iStaffDetails?.iStaffType ??
              'Unknown User',
          "iStaffNo": verifyOtpResponse?.sData?.iStaffDetails?.iStaffNo ?? '',
          "requestVoiceAnalysisBody": requestVoiceAnalysisBody,
          "responseVoiceAnalysisBody": responseVoiceAnalysisBody,
          "fileSize": fileSize,
          "errorResponse": errorResponse,
          "created_dt": currentDateTime,
          "unique_id": deviceUid != null ? "${deviceUid}" : "unknown",
          "created_dt": currentDateTime,
        },
      ],
    };
    print("Request syncConcierge: $requestData");

    try {
      final response = await loginController.syncConcierge(requestData);
      print("Response syncConcierge: ${response?.data}");
      if (response != null &&
          response.statusCode == 200 &&
          response.data != null) {
        //  syncConciergeResponce = SyncConciergeResponce.fromJson(response.data);

        //  print("Sync Successful: $syncConciergeResponce");
      } else {
        print(" Unexpected response format: ${response?.data}");
        return null;
      }
    } catch (e) {
      print(" Error: $e");
      return null;
    }
  }

  void _filterAppointments() {
    String query = _searchPatientController.text.toLowerCase();
    setState(() {
      filteredPatientData = Constant.samplePatientData
          .where((appointment) =>
              appointment.name!.toLowerCase().contains(query) ||
              appointment.mobile!.contains(query) ||
              appointment.serviceType!.toLowerCase().contains(query))
          .toList();
    });
  }

  bool showABHA = false;
  AudioPlayer _audioPlayer = AudioPlayer();
  bool isPlaying = false;

  Future<void> _playAudio() async {
    if (recordedAudioFilePath != null &&
        File(recordedAudioFilePath!).existsSync()) {
      if (isPlaying) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.play(DeviceFileSource(recordedAudioFilePath!));
      }
      setState(() {
        isPlaying = !isPlaying;
      });
    } else {
      Utils.showToastMessage("No audio file found!");
    }
  }

  Future<String?> getTranscription() async {
    // Simulate a delay for loading effect (Replace this with your actual transcription logic)
    await Future.delayed(Duration(seconds: 3));
    return transcribedText; // Ensure transcribedText gets updated in setState()
  }

  @override
  void dispose() {
    _mPlayer!.closePlayer();
    _mPlayer = null;
    _mRecorder!.closeRecorder();
    _mRecorder = null;
    _searchPatientController.removeListener(_filterAppointments);
    _searchPatientController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    final appointment = widget.appointment;
    return Scaffold(
      key: _scaffoldKey,
      drawerEnableOpenDragGesture: false,
      drawer: ArgonDrawer(currentPage: ''),
      appBar: CustomAppBar(
        doctorName: Constant.doctorname,
        clinicName: Constant.clinicName,
        scaffoldKey: _scaffoldKey,
        isABDMEnabled: isABDMEnabled,
        onRefresh: (bool value) {
          setState(() {
            searchFlag = !searchFlag;
          });
        },
      ),
      body: Stack(children: [

        SingleChildScrollView(
          child: Column(
            children: [
              Container(
                color: Colors.white,
                child: Column(
                  children: [
                    if (searchFlag)
                      SearchAppointmentWidget(
                        searchController: _searchPatientController,
                        filteredAppointments: filteredPatientData,
                        selectedAppointment: selectedPatient,
                        onAppointmentSelected: (Appointments? appointment) {
                          setState(() {
                            selectedPatient = appointment;
                            _searchPatientController.text =
                                appointment?.name ?? '';
                          });
                        },
                        onCloseButtonClick: (bool? value) {
                          setState(() {
                            searchFlag = value!;
                          });
                        },
                      ),
                    // Patient Details Section
                    /*Padding(
                      padding: const EdgeInsets.only(left: 8, right: 30),
                      child: HeaderWidget(
                        appointment: widget.appointment,
                      ),
                    ),*/
                    Padding(
                      padding: const EdgeInsets.only(left: 10, right: 10),
                      child: HeaderWidget(
                          appointment: widget.appointment,
                          showConsultationOption: true,
                          consultationtype: 1,
                          appointmentData: widget.appointmentData
                      ),
                    ),
                    /*Container(
                    color: Colors.white30,
                    padding: const EdgeInsets.only(
                        left: 12.0, top: 12.0, bottom: 4.0, right: 12.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          PatientHistoryScreen(
                                              appointment: appointment)),
                                );
                              },
                              child: Row(
                                children: [
                                  Text(
                                    appointment.name ?? '',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(width: 5.0.sp),
                                  if ((appointment.gender != null &&
                                          appointment.gender!.isNotEmpty) ||
                                      (appointment.age != null &&
                                          appointment.age.toString() != "0"))
                                    Text(
                                      '(${(appointment.gender != null && appointment.gender!.isNotEmpty) ? '${appointment.gender!.substring(0, 1)}' : ''}${((appointment.gender != null && appointment.gender!.isNotEmpty) && ((appointment.age != null && appointment.age.toString() != '' && appointment.age.toString() != '0'))) ? '/' : ''}${(appointment.age != null && appointment.age.toString() != '' && appointment.age.toString() != '0') ? appointment.age : ''}${appointment.ageType == 'Years' ? '' : appointment.ageType ?? ''})',
                                      // '(${appointment.gender?[0]}/${appointment.age!}${appointment.ageType == 'Years' ? '' : appointment.ageType})',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                  SizedBox(width: 10),
                                ],
                              ),
                            ),
                            Spacer(),
                            Row(
                              children: [
                                if (appointment?.abha_address != null &&
                                    appointment.abha_address!.isNotEmpty)
                                  GestureDetector(
                                    onTap: () {
                                      print(showABHA);
                                      setState(() {
                                        showABHA = !showABHA;
                                      });
                                      print(showABHA);
                                    },
                                    child: Image.asset(
                                      'assets/img/abha_logo.jpg',
                                      height: 32,
                                      width: 32,
                                    ),
                                  ),
                                if (appointment.teleconsultationTypeId == 1)
                                  GestureDetector(
                                    onTap: () async {
                                      await _fetchGetAppointmentData(
                                          appointment.appointmentId.toString());

                                      if (getAppointmentData != null) {
                                        */ /*showDialog(
                                                                          context: context,
                                                                          builder: (_) => TeleConsultPage(appointmentData: getAppointmentData!,),
                                                                        );*/ /*
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => TeleConsultPage(
                                                appointmentData:
                                                    getAppointmentData!),
                                          ),
                                        );
                                      } else {
                                        Utils.showToastMessage(
                                            "No tele-consult details available");
                                      }
                                    },
                                    child: Icon(
                                      Icons.videocam,
                                      color: Color(0xFF333333),
                                      size: 24.sp,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        SizedBox(height: 4.0),
                        Column(
                          children: [
                            Row(
                              children: [
                                if (appointment.mobile != null &&
                                    appointment.mobile!.isNotEmpty)
                                  IconButton(
                                    icon: Icon(Icons.phone,
                                        color: Colors.black, size: 20),
                                    onPressed: () {
                                      Utils.dialNumber(appointment!.mobile!);
                                    },
                                  ),
                                Text(
                                  appointment.mobile ?? '',
                                  style: TextStyle(
                                    fontSize: 18.0,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 4.0),
                            if (showABHA)
                              Row(
                                children: [
                                  Text(
                                    '${appointment!.abha_address ?? ""}',
                                    style: TextStyle(
                                        fontSize: 14, color: ArgonColors.black),
                                  ),
                                ],
                              ),
                          ],
                        )
                      ],
                    ),
                  ),*/
                    // Medical Summary Section
                  /*  MedicalSummaryWidget(
                        appointment: widget.appointment,
                        showConsultationOption: true,
                        consultationtype: 1,
                        appointmentData: widget.appointmentData),*/
                    /* Container(
                    color: Colors.white70,
                    padding: const EdgeInsets.only(left: 12.0, right: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                setState(() {
                                  isSummaryExpanded = !isSummaryExpanded;
                                });
                              },
                              child: Text(
                                localText.medicalSummary,
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18.0,
                                  color: ArgonColors.primary,
                                ),
                              ),
                            ),
                            IconButton(
                              icon: Icon(
                                isSummaryExpanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: ArgonColors.primary,
                              ),
                              onPressed: () {
                                setState(() {
                                  isSummaryExpanded = !isSummaryExpanded;
                                });
                              },
                            ),
                          ],
                        ),
                        if (isSummaryExpanded)
                          Text(
                            localText.visitedSummaryText,
                            style: TextStyle(
                              fontSize: 16.0,
                              color: Colors.grey[800],
                            ),
                          ),
                      ],
                    ),
                  ),*/

                    //if (transcribedText == null)
                    //SizedBox(height: 76.sp),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        RecordingButton(
                          isRecording: _mRecorder!.isRecording,
                          onTap: () async {
                            var status = await Permission.microphone.status;
                            if (status.isDenied) {
                              openAppSettings();
                              return;
                            }

                            if (_mRecorder!.isRecording) {
                              stopRecorder(widget.appointment);
                            } else {
                              record();
                            }
                          },
                          /*onTap: () {

                          if (_mRecorder!.isRecording) {
                            stopRecorder(appointment);
                          } else {
                            record(); // Call record directly
                          }
                        },*/
                        ),
                        /* if (isExpanded)
                        Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            children: [
                              FutureBuilder<String?>(
                                future:
                                    getTranscription(), // Fetch transcription
                                builder: (context, snapshot) {
                                  if (snapshot.connectionState ==
                                      ConnectionState.waiting) {
                                    // Show loader while waiting
                                    return Container(
                                      height: 200,
                                      decoration: BoxDecoration(
                                        color: Colors.white70,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: CircularProgressIndicator(
                                          strokeWidth: 3,
                                          color: Colors.blue,
                                        ),
                                      ),
                                    );
                                  } else if (snapshot.hasError) {
                                    return Text("Error loading text",
                                        style: TextStyle(color: Colors.red));
                                  } else {
                                    return Container(
                                      height: 200,
                                      padding: const EdgeInsets.all(12.0),
                                      decoration: BoxDecoration(
                                        color: Colors.white70,
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: SingleChildScrollView(
                                        child: Text(
                                          snapshot.data ?? "No text available",
                                          style: TextStyle(
                                              fontSize: 14.0,
                                              color: Colors.black54),
                                        ),
                                      ),
                                    );
                                  }
                                },
                              ),
                              const SizedBox(height: 10),
                              ElevatedButton(
                                onPressed: () async {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          ManualConsultationScreen(
                                        appointment: appointment,
                                        tokenResponse: tokenResponse,
                                        currentFilePath: _currentFilePath,
                                      ),
                                    ),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ArgonColors.primary,
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 24, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: Text(
                                  "Proceed",
                                  style: TextStyle(
                                      fontSize: 16, color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),

                      */
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        /*Positioned(
          top: 10,
          right: 5,
          child: MedicalSummaryWidget(
              appointment: widget.appointment,
              showConsultationOption: true,
              consultationtype: 1,
              appointmentData: widget.appointmentData),
        ),*/
      ],),


      floatingActionButton: Container(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (hideWriteNotesButton)
              GestureDetector(
                onTap: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ConsultationManualPage(
                          appointment: appointment,
                          getAppointmentData: getAppointmentData,
                        ),
                      ));
                },
                child: Image.asset(
                  'assets/img/manual_consultation.png',
                  color: ArgonColors.primary,
                  width: 52.sp,
                  height: 52.sp,
                ),
              ),
            if (hideTakePhotoButton)
              GestureDetector(
                onTap: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ConsultationPhotoScreen(
                              appointment: appointment,
                              getAppointmentData: null,
                            )),
                  );
                },
                child: Image.asset(
                  'assets/img/photo_consultation2.png',
                  color: ArgonColors.primary,
                  width: 52.sp,
                  height: 52.sp,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class RecordingButton extends StatefulWidget {
  final bool isRecording;
  final VoidCallback onTap;

  const RecordingButton({
    required this.isRecording,
    required this.onTap,
    Key? key,
  }) : super(key: key);

  @override
  _RecordingButtonState createState() => _RecordingButtonState();
}

class _RecordingButtonState extends State<RecordingButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _rippleController;
  bool isRecordingStarted = false;
  Timer? _timer;
  int _seconds = 0;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    isRecordingStarted = widget.isRecording;
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _rippleController.dispose();
    _timer?.cancel();
    super.dispose();
  }

  String formatTime(int seconds) {
    int minutes = seconds ~/ 60;
    int secs = seconds % 60;

    return "${minutes.toString().padLeft(2, '0')}:"
        "${secs.toString().padLeft(2, '0')}";
  }

  /// ✅ Checks and requests permissions before starting recording
  /*Future<bool> _ensurePermissionsGranted() async {
    var micStatus = await Permission.microphone.status;
    var storageStatus = await Permission.storage.status;

    // If not granted, request permissions
    if (!micStatus.isGranted || !storageStatus.isGranted) {
      Map<Permission, PermissionStatus> statuses = await [
        Permission.microphone,
        Permission.storage,
      ].request();

      micStatus = statuses[Permission.microphone] ?? micStatus;
      storageStatus = statuses[Permission.storage] ?? storageStatus;
    }

    // If still not granted
    if (!micStatus.isGranted || !storageStatus.isGranted) {
      if (!micStatus.isGranted && !storageStatus.isGranted) {
        Utils.showToastMessage(
          "Please grant microphone and storage permissions to start recording.",
        );
      } else {
        if (!micStatus.isGranted) {
          Utils.showToastMessage(
            "Please grant microphone permissions to start recording.",
          );
        } else {
          Utils.showToastMessage(
            "Please grant storage permissions to start recording.",
          );
        }
      }

      openAppSettings(); // 🔹 Optionally take user to app settings
      return false;
    }

    return true;
  }*/
  Future<bool> ensureMicAndStoragePermissions(BuildContext context) async {
    Permission micPermission = Permission.microphone;
    Permission storageOrAudioPermission;

    // For Android 13 and above, use audio permission
    if (Platform.isAndroid && (await _isAndroid13OrAbove())) {
      storageOrAudioPermission = Permission.audio;
    } else {
      storageOrAudioPermission = Permission.storage;
    }

    // Check current statuses
    var micStatus = await micPermission.status;
    var audioStatus = await storageOrAudioPermission.status;

    // Request if not granted
    if (!micStatus.isGranted || !audioStatus.isGranted) {
      Map<Permission, PermissionStatus> statuses = await [
        micPermission,
        storageOrAudioPermission,
      ].request();

      micStatus = statuses[micPermission] ?? micStatus;
      audioStatus = statuses[storageOrAudioPermission] ?? audioStatus;
    }

    // If still not granted
    if (!micStatus.isGranted || !audioStatus.isGranted) {
      if (micStatus.isPermanentlyDenied || audioStatus.isPermanentlyDenied) {
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text("Permission Required"),
              content: const Text(
                "Microphone or media permission is permanently denied. "
                "Please open settings and grant permission to record and save audio.",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await openAppSettings();
                  },
                  child: const Text("Open Settings"),
                ),
              ],
            ),
          );
        }
        return false;
      } else {
        // Temporarily denied
        if (!micStatus.isGranted && !audioStatus.isGranted) {
          Utils.showToastMessage(
              "Please grant microphone and media permissions to start recording.");
        } else if (!micStatus.isGranted) {
          Utils.showToastMessage(
              "Please grant microphone permission to start recording.");
        } else {
          Utils.showToastMessage(
              "Please grant media permission to save recordings.");
        }
        return false;
      }
    }

    return true;
  }

/*
  Future<bool> ensureMicAndStoragePermissions(BuildContext context) async {
    Permission micPermission = Permission.microphone;
    Permission storageOrPhotosPermission;

    // For Android 13 and above, use "photos"
    if (Platform.isAndroid && (await _isAndroid13OrAbove())) {
      storageOrPhotosPermission = Permission.photos;
    } else {
      storageOrPhotosPermission = Permission.storage;
    }

    // Check current statuses
    var micStatus = await micPermission.status;
    var storageStatus = await storageOrPhotosPermission.status;

    // Request if not granted
    if (!micStatus.isGranted || !storageStatus.isGranted) {
      Map<Permission, PermissionStatus> statuses = await [
        micPermission,
        storageOrPhotosPermission,
      ].request();

      micStatus = statuses[micPermission] ?? micStatus;
      storageStatus = statuses[storageOrPhotosPermission] ?? storageStatus;
    }

    // If still not granted
    if (!micStatus.isGranted || !storageStatus.isGranted) {
      // Permanently denied case → show dialog
      if (micStatus.isPermanentlyDenied || storageStatus.isPermanentlyDenied) {
        if (context.mounted) {
          showDialog(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text("Permission Required"),
              content: const Text(
                "Microphone or storage/media permission is permanently denied. "
                    "Please open settings and grant permission to record and save audio.",
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text("Cancel"),
                ),
                TextButton(
                  onPressed: () async {
                    Navigator.pop(ctx);
                    await openAppSettings();
                  },
                  child: const Text("Open Settings"),
                ),
              ],
            ),
          );
        }
        return false;
      } else {
        // Temporarily denied
        if (!micStatus.isGranted && !storageStatus.isGranted) {
          Utils.showToastMessage("Please grant microphone and storage/media permissions to start recording.");
        } else if (!micStatus.isGranted) {
          Utils.showToastMessage("Please grant microphone permission to start recording.");
        } else {
          Utils.showToastMessage("Please grant storage/media permission to save recordings.");
        }
        return false;
      }
    }

    return true;
  }
*/

// Helper to check Android version
  Future<bool> _isAndroid13OrAbove() async {
    try {
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      return androidInfo.version.sdkInt >= 33; // Android 13+
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: () async {
        final hasPermission = await ensureMicAndStoragePermissions(context);
        if (!hasPermission) return; // ❌ Stop if permissions not granted

        // ✅ Continue existing recording toggle logic
        setState(() {
          isRecordingStarted = !isRecordingStarted;
        });
        widget.onTap();

        if (_isRunning) {
          _timer?.cancel();
          setState(() {
            _seconds = 0;
          });
        } else {
          _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
            setState(() {
              _seconds++;
            });
          });
        }

        setState(() {
          _isRunning = !_isRunning;
        });
      },
      child: Column(
        children: [
          if (isRecordingStarted)
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "On going consultation : ",
                    style: const TextStyle(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w600,
                        color: ArgonColors.black),
                  ),
                  Text(
                    formatTime(_seconds),
                    style: const TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w600,
                      color: Colors.teal,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 80),
          Stack(
            alignment: Alignment.center,
            children: [
              if (isRecordingStarted)
                AnimatedBuilder(
                  animation: _rippleController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: RipplePainter(_rippleController.value),
                      size: const Size(150, 150),
                    );
                  },
                ),
              if (!isRecordingStarted)
                Image.asset(
                  'assets/img/voice_consultation.png',
                  color: ArgonColors.primary,
                  width: 252.sp,
                  height: 252.sp,
                ),
              if (isRecordingStarted)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      decoration: const BoxDecoration(
                        color: ArgonColors.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const Icon(
                      Icons.stop_circle_outlined,
                      size: 62,
                      color: Colors.white,
                    ),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 8.0),
          Text(
            isRecordingStarted ? localText.tapToStop : "",
            style: const TextStyle(
              fontSize: 18.0,
              fontWeight: FontWeight.w600,
              color: ArgonColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

/*
class RecordingButton extends StatefulWidget {
  final bool isRecording;
  final VoidCallback onTap;

  const RecordingButton({
    required this.isRecording,
    required this.onTap,
    Key? key,
  }) : super(key: key);

  @override
  _RecordingButtonState createState() => _RecordingButtonState();
}

class _RecordingButtonState extends State<RecordingButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _rippleController;
  bool isRecordingStarted = false; // Changed to default to false

  Timer? _timer;
  int _seconds = 0;
  bool _isRunning = false;

  @override
  void initState() {
    super.initState();
    isRecordingStarted = widget.isRecording; // Set initial state from widget
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat();
  }

  @override
  void dispose() {
    _rippleController.dispose();
    super.dispose();

    _timer?.cancel(); // Cleanup timer when widget is disposed
  }

  String formatTime(int seconds) {
    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;
    int secs = seconds % 60;

    return "${hours.toString().padLeft(2, '0')}:"
        "${minutes.toString().padLeft(2, '0')}:"
        "${secs.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return GestureDetector(
      onTap: () {
        setState(() {
          isRecordingStarted = !isRecordingStarted; // Toggle recording state
        });
        widget.onTap(); // Call the onTap method passed by parent

        if (_isRunning) {
          _timer?.cancel(); // Stop the timer
          setState(() {
            _seconds = 0;
          });
        } else {
          _timer = Timer.periodic(Duration(seconds: 1), (timer) {
            setState(() {
              _seconds++;
            });
          });
        }

        setState(() {
          _isRunning = !_isRunning;
        });
      },
      child: Column(
        children: [
          if (isRecordingStarted)
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    "${localText.doctorNotesAnalyser} : ",
                    style: TextStyle(
                        fontSize: 18.0,
                        fontWeight: FontWeight.w600,
                        color: ArgonColors.black),
                  ),
                  Text(
                    formatTime(_seconds),
                    style: TextStyle(
                      fontSize: 18.0,
                      fontWeight: FontWeight.w600,
                      color: Colors.white, // Set text color to white
                      backgroundColor:
                          Colors.black, // Set background color to black
                    ),
                  ),
                ],
              ),
            ),
          SizedBox(
            height: 80,
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              // Show the ripple effect when recording is true
              if (isRecordingStarted)
                AnimatedBuilder(
                  animation: _rippleController,
                  builder: (context, child) {
                    return CustomPaint(
                      painter: RipplePainter(_rippleController.value),
                      size: const Size(150, 150), // Adjust ripple size
                    );
                  },
                ),

              // Show the mic icon when not recording
              if (!isRecordingStarted)
                Image.asset(
                  'assets/img/voice_consultation.png',
                  color: ArgonColors.primary,
                  width: 252.sp,
                  height: 252.sp,
                ),

              // Show the stop icon when recording
              if (isRecordingStarted)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 92,
                      height: 92,
                      decoration: BoxDecoration(
                        color: ArgonColors.primary,
                        // color: Colors.tealAccent.shade700, // Green background
                        shape: BoxShape.circle, // Makes it circular
                      ),
                    ),
                    Icon(
                      Icons.stop_circle_outlined,
                      size: 62,
                      color: Colors.white,
                    ),
                  ],
                )
            ],
          ),
          */
/*
          if (isRecordingStarted)
            Text(
              formatTime(_seconds),
              style: TextStyle(fontSize: 16.0,
                  fontWeight: FontWeight.w600,
                  color: ArgonColors.black),
            ),

           */ /*

          const SizedBox(height: 8.0),
          Text(
            isRecordingStarted ? localText.tapToStop : "",
            style: const TextStyle(
                fontSize: 18.0,
                fontWeight: FontWeight.w600,
                color: ArgonColors.primary),
          ),
        ],
      ),
    );
  }
}
*/

class RipplePainter extends CustomPainter {
  final double progress;

  RipplePainter(this.progress);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = ArgonColors.blueApp.withOpacity(0.2)
      ..style = PaintingStyle.fill
      ..strokeWidth = 0.2;

    // Draw concentric ripples
    for (int i = 1; i <= 3; i++) {
      final radius = (size.width / 2) * progress * i / 3;
      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        radius,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
