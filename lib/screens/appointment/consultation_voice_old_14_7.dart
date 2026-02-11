import 'dart:convert';
import 'dart:io';
import 'package:audioplayers/audioplayers.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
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
import '../../Controller/consultation_manual_controller.dart';
import '../../Model/Appointment/VoiceAnalyserClass.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../constants/utils.dart';
import '../../widgets/AnalyzerLoader.dart';
import '../../widgets/LoaderToUploadVoice.dart';
import '../../widgets/searchbar.dart';
import 'consultation_manual.dart';
import 'dart:async';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_sound_platform_interface/flutter_sound_recorder_platform_interface.dart'
    show AudioSource;

const theSource = AudioSource.microphone;

class VoiceConsultationScreen extends StatefulWidget {
  final Appointments appointment;
  const VoiceConsultationScreen({super.key, required this.appointment});

  @override
  State<VoiceConsultationScreen> createState() =>
      _VoiceConsultationScreenState();
}

class _VoiceConsultationScreenState extends State<VoiceConsultationScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  bool isSummaryExpanded = false;
  List<File> _uploadedFiles = []; // To store uploaded files
  final ImagePicker _picker = ImagePicker();
  final box = GetStorage();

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

  Codec _codec = Codec.pcm16WAV;
  String _directoryPath = '';
  String _currentFilePath = ''; // Path for the current recording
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

  @override
  void initState() {
    appointment = widget.appointment;

    //uploadFile(appointment);
    super.initState();
    _mPlayer!.openPlayer().then((value) {
      setState(() {
        _mPlayerIsInited = true;
      });
    });

    openTheRecorder().then((value) {
      setState(() {
        _mRecorderIsInited = true;
      });
    });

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

  Future<void> openTheRecorder() async {
    if (await Permission.microphone.request() != PermissionStatus.granted) {
      throw RecordingPermissionException('Microphone permission not granted');
    }
    Directory? externalDir;
    if (Platform.isAndroid){
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;

      if(androidInfo.version.sdkInt>=30){
        if (Platform.isAndroid &&
            await Permission.manageExternalStorage.request() !=
                PermissionStatus.granted) {
          throw Exception('Storage permission not granted');
        }
        externalDir = Directory('/storage/emulated/0/Download');
      }
      else {
        if (Platform.isAndroid &&
            await Permission.storage.request() !=
                PermissionStatus.granted) {
          throw Exception('Storage permission not granted');
        }
        externalDir = await getExternalStorageDirectory();
      }

    }



    //Directory? externalDir = Directory('/storage/emulated/0/Download');
    String customPath = '${externalDir?.path}/MyRecordings';
    Directory customDir = Directory(customPath);

    if (!customDir.existsSync()) {
      customDir.createSync(recursive: true);
    }

    _directoryPath = customDir.path;
    _currentFilePath = _generateFilePath(); // Set file path with the unique ID

    await _mRecorder!.openRecorder();
    if (!await _mRecorder!.isEncoderSupported(_codec)) {
      throw Exception('WAV format is not supported on this platform');
    }

    _mRecorderIsInited = true;
  }

  /*Future<void> openTheRecorder() async {
    if (await Permission.microphone.request() != PermissionStatus.granted) {
      throw RecordingPermissionException('Microphone permission not granted');
    }

    if (Platform.isAndroid &&
        await Permission.manageExternalStorage.request() !=
            PermissionStatus.granted) {
      throw Exception('Storage permission not granted');
    }

    Directory? externalDir = Directory('/storage/emulated/0/Download');
    String customPath = '${externalDir.path}/MyRecordings';
    Directory customDir = Directory(customPath);

    if (!customDir.existsSync()) {
      customDir.createSync(recursive: true);
    }

    _directoryPath = customDir.path;
    _currentFilePath = _generateFilePath(); // Set file path with the unique ID

    await _mRecorder!.openRecorder();
    if (!await _mRecorder!.isEncoderSupported(_codec)) {
      throw Exception('WAV format is not supported on this platform');
    }

    _mRecorderIsInited = true;
  }*/

  String _generateFilePath() {
    return '$_directoryPath/Voice_${widget!.appointment!.appointmentId.toString()}.wav';
  }

  void record() async {
    // Delete the previous recording if it exists
    final file = File(_currentFilePath);
    if (file.existsSync()) {
      file.deleteSync();
    }

    // Start new recording
    _mRecorder!
        .startRecorder(
      toFile: _currentFilePath,
      codec: _codec,
      audioSource: theSource,
    )
        .then((value) {
      setState(() {});
    });
  }

  void stopRecorder(Appointments appointment) async {
    await _mRecorder!.stopRecorder().then((value) {
      setState(() {});
    });

    uploadFile(appointment);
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

  void uploadFile(Appointments appointment) {
    // _generateTokenToUploadFile(appointment);
    //_analyzeAudio();
    _analyzeAudio(appointment);
  }
/*
  Future<void> _generateTokenToUploadFile(Appointments appointment) async {
    if (await Utils.isConnected()) {
      showDialog(

        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Center(child: const VoiceWaveLoader());
        },
      );

      try {
        final String url = 'https://dna-api.medixcel.in/token';

        String clinicId = "DGiZ0EezPICjXS0P0kjGhfSMTjv5FTFu";
        String clinicSecret = "=MRYXyV-fx(?CMKxEY5wFMNXydAE-t";

        Map<String, dynamic> jsonData = {
          "client_id": clinicId, //"{{client_id}}",
          "client_secret": clinicSecret, //"{{client_secret}}"
        };

        final response = await http.post(
          Uri.parse(url),
          headers: {
            'Content-Type':'application/json', // Ensure the server knows it's JSON
          },
          body: json.encode(jsonData), // Encode JSON data
        );

        if (response.statusCode == 200) {
          final jsonResponse = jsonDecode(response.body);

          AuthTokenVa tokenResponse = AuthTokenVa.fromJson(jsonResponse);

          String token = tokenResponse.accessToken ?? "";

          _analyzeAudio(appointment);
        } else {
          Utils.showToastMessage('Something went wrong!');
          print('Error: ${response.statusCode}, ${response.reasonPhrase}');
          //Navigator.pop(context); // Close loader on error
        }
      } catch (e) {
        Utils.showToastMessage('Something went wrong!');
        print('Exception: $e');
        // Close loader on exception
      } finally {
        Navigator.pop(context);
        /*if (_isLoading) {
          Navigator.pop(context);
        }

         */
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }


 */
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


  Future<VoiceAnalyserClass?> _analyzeAudio(Appointments appointment) async {
    if (await Utils.isConnected()) {
      showDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.white,
        builder: (BuildContext context) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const VoiceWaveLoader(),
                const Text(
                  "Analyzing Data",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          );
        },
      );



      String getAudioDurationInMinute = (await Utils.getAudioDurationInMinute(_currentFilePath) ?? 0).toString();

      DateTime now = DateTime.now(); // Current date and time
      String dayWithSuffix = getDayWithSuffix(now.day);
      String formattedTime = DateFormat('MMMM yyyy h:mm a').format(now);

      String analysedTime = '$dayWithSuffix $formattedTime';
      print(analysedTime); // Output: 10th March 2025 2:46 PM

      String audioLength = (await Utils.getAudioDuration(_currentFilePath) ?? 0).toString();
      print("Audio Length: $audioLength seconds");
      var clinicResponse = box.read(Constant.clinicTokenResponse);
      SelectClinicResponse selectClinicResponse =
      SelectClinicResponse.fromJson(json.decode(clinicResponse));
      String token = selectClinicResponse.sData!.sAuthToken!;
      try {
        final String url ='https://connectstaging.medixcel.in/api/v8/voice_analyser/fetch/data';

        final request = http.MultipartRequest('POST', Uri.parse(url))
          ..headers['Authorization'] = 'Bearer $token'
          ..fields['translate'] = '0'
          ..fields['appointment_id'] = (appointment.appointmentId ?? "").toString()
          ..fields['audio_length'] = audioLength;

        request.files.add(await http.MultipartFile.fromPath(
          'audio',
          _currentFilePath,
        ));

        var response = await request.send();

        if (response.statusCode == 200) {
          final jsonResponse = await response.stream.bytesToString();
          var respo = jsonDecode(jsonResponse);
          tokenResponse = VoiceAnalyserClass.fromJson(respo);

          setState(() {
            transcribedText = tokenResponse?.sData?.transcribedAudio;
            recordedAudioFilePath = _currentFilePath;
            isExpanded = true;
          });
          Utils.showToastMessage('Uploaded Sucessfully.');
          Navigator.pop(context);

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  DoctorNotesAnalyzerVC(
                      appointment: appointment,
                      voiceAnalyserClass: tokenResponse,
                      currentFilePath: _currentFilePath,
                      analysedTime:analysedTime,
                      audioLength:getAudioDurationInMinute

                  ),
            ),
          );

          print("===== Token Response =====");
          print("Parsed Object (JSON): ${jsonEncode(tokenResponse)}");
          print("==========================");
          return tokenResponse;
        } else {
          //Utils.showToastMessage('Something went wrong!');
          print('Error ::: ${response.statusCode}, ${response.reasonPhrase}');
          Navigator.pop(context); // Close loader on error
        }
      } catch (e) {
       // Utils.showToastMessage('Something went wrong!');
        print('Exception ::: $e');
        Navigator.pop(context); // Close loader on exception
      } finally {}
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
      body: SingleChildScrollView(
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
                  Container(
                    color: Colors.white30,
                    padding: const EdgeInsets.only(
                        left: 12.0, top: 12.0, bottom: 4.0, right: 12.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {

                                /*Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          PatientHistoryScreen(
                                              appointment: appointment,
                                              getAppointmentData: ,
                                          )),
                                );*/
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
                                  Text(
                                    '(${(appointment?.gender != null && appointment!.gender!.isNotEmpty) ? '${appointment?.gender?.substring(0, 1)}' : ''}${((appointment?.gender != null && appointment!.gender!.isNotEmpty) && ((appointment?.age != null && appointment!.age.toString() != '' && appointment.age.toString() != '0'))) ? '/' : ''}${(appointment?.age != null && appointment!.age.toString() != '' && appointment.age.toString() != '0') ? appointment?.age : ''}${appointment?.ageType == 'Years' ? '' : appointment?.ageType ?? ''})',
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
                                  Icon(
                                    Icons.videocam,
                                    color: Color(0xFF333333),
                                    size: 24.sp,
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
                  ),
                  // Medical Summary Section
                  Container(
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
                                "Medical Summary",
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
                            "Visited 15 days ago for hypertension and high cholesterol. Often complains of headaches and dizziness (6 visits this year). "
                                "Takes Amlodipine 5 mg and Atorvastatin 20 mg. Allergic to penicillin and peanuts. Has Type 2 Diabetes for 10 years.\n"
                                "Smokes 5 cigs/day, drinks alcohol occasionally. Family history of heart disease and diabetes. BP: 150/90, BMI: 28. "
                                "Needs diet changes and to quit smoking for better health.",
                            style: TextStyle(
                              fontSize: 16.0,
                              color: Colors.grey[800],
                            ),
                          ),
                      ],
                    ),
                  ),

                  //if (transcribedText == null)
                  //SizedBox(height: 76.sp),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RecordingButton(
                        isRecording: _mRecorder!.isRecording,
                        onTap: () {
                          if (_mRecorder!.isRecording) {
                            stopRecorder(appointment);

                          } else {
                            record(); // Call record directly
                          }
                        },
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
      floatingActionButton: Container(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (hideWriteNotesButton)
              GestureDetector(
                onTap: () {
                 /* Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ManualConsultationScreen(
                        appointment: appointment,
                        tokenResponse: null,
                        analysedTime: "",
                        audioLength: "",
                      ),
                    ),
                  );*/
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
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) =>
                            ConsultationPhotoScreen(appointment: appointment,getAppointmentData: null,)),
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
                    "Doctor Notes Analyzer : ",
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
                        color:ArgonColors.primary,
                        // color: Colors.tealAccent.shade700, // Green background
                        shape: BoxShape.circle, // Makes it circular
                      ),
                    ),
                    Icon(
                      Icons.stop_circle_outlined,
                      size: 62,
                      color: Colors
                          .white,
                    ),
                  ],
                )
            ],
          ),
          /*
          if (isRecordingStarted)
            Text(
              formatTime(_seconds),
              style: TextStyle(fontSize: 16.0,
                  fontWeight: FontWeight.w600,
                  color: ArgonColors.black),
            ),

           */
          const SizedBox(height: 8.0),
          Text(
            isRecordingStarted ? "Tap to stop" : "",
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
