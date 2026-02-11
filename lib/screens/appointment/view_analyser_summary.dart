import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:get_storage/get_storage.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:outpatient_department/Database/VAMaster.dart';
import '../../Controller/AppointmentController.dart';
import '../../Model/Appointment/AppointmentDetailsVAResponse.dart';
import '../../Model/Appointment/AppointmentVAResponse.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/StaticAudioPlayer.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';

class ViewAnalyzedNotesSummary extends StatefulWidget {
  final String appointmentId;
  final List<SDataList> listRecording;

  const ViewAnalyzedNotesSummary({
    super.key,
    required this.appointmentId,
    required this.listRecording,
  });

  @override
  State<ViewAnalyzedNotesSummary> createState() =>
      _ViewAnalyzedNotesSummaryState();
}

class _ViewAnalyzedNotesSummaryState extends State<ViewAnalyzedNotesSummary> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  bool searchFlag = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawerEnableOpenDragGesture: false,
      key: _scaffoldKey,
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
      body: (widget.listRecording.isNotEmpty)
          ? ListView.builder(
              padding: EdgeInsets.all(8.0),
              itemCount: (widget.listRecording.isNotEmpty)
                  ? widget.listRecording.length
                  : 0,
              itemBuilder: (context, index) {
                final recording = widget.listRecording[index];
                return _RecordingExpansionTile(
                  recording: recording,
                  appointmentId: widget.appointmentId,
                );
              },
            )
          : Container(),
    );
  }
}

class _RecordingExpansionTile extends StatefulWidget {
  final SDataList recording;
  final String appointmentId;

  const _RecordingExpansionTile({
    required this.recording,
    required this.appointmentId,
  });

  @override
  State<_RecordingExpansionTile> createState() =>
      _RecordingExpansionTileState();
}

class _RecordingExpansionTileState extends State<_RecordingExpansionTile> {
  final box = GetStorage();

  bool showAnalysedNoteSummary = true;
  bool isExpand = false;
  bool showPlayer = false;

  String? analysedTime;
  String? advice;
  Vitals? vitals;
  FollowUp? followUp;
  List<Prescription>? prescription;
  String? finalDiagnosis;
  List<String>? recommendations;
  //List<ChiefComplaints>? chiefComplaints;
  List<String>? chiefComplaintsName;
  List<RecommendationsLab>? recommendationsLab;
  String? provisionalDiagnosis;
  String? totalUsageTimeInSeconds;
  List<Map<String, dynamic>> vital = [];
  String? filePath = "";
  String? transcribedAudio = "";

  @override
  void initState() {
    super.initState();
    try {
      _getData();

      _fetchData();
    } catch (e) {
      print(e);
    }
  }

  void _fetchData() async {
    try {
      filePath = await getPath();

      if (filePath != null && filePath != "") {
        final box = GetStorage();

        String userTypeId = box.read(Constant.userTypeId);

        List<Map<String, dynamic>> results = await VAMasterTable.rawSelect(
          '''SELECT * FROM va_master 
         WHERE appointment_id = ? 
         AND file_path = ? 
         AND isactive = 1 
         AND created_by = ?''',
          [widget.appointmentId, filePath, userTypeId],
        );

        setState(() {
          for (var row in results) {
            transcribedAudio = row['transcript_audio'] ?? "";
          }
        });
      }
    } catch (e) {
      print(e);
    }
  }

  Future<void> _getData() async {
    if (await Utils.isConnected()) {
      // Utils.onLoading(context);
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response = await Appointmentcontroller().getAppointmentDetailsVC(
          widget.recording.id ?? "",
          token,
        );

        if (response != null) {
          final appointmentRes =
              AppointmentDetailsVaResponse.fromJson(response.data);
          if (appointmentRes.sCode == 200) {
            setState(() {
              analysedTime = formatAnalysedTime(widget.recording.addedOn ?? "");
              advice = appointmentRes.sData?.advice ?? "";
              vitals = appointmentRes.sData?.vitals;
              followUp = appointmentRes.sData?.followUp;
              prescription = appointmentRes.sData?.prescription ?? [];
              finalDiagnosis = appointmentRes.sData?.finalDiagnosis ?? "";
              recommendations = appointmentRes.sData?.recommendations ?? [];

              final analyzedComplaints = appointmentRes.sData?.chiefComplaints
                      ?.map((complaint) {
                        final text = complaint.complaint ?? 'Unknown Complaint';
                        final duration = complaint.duration?.trim();
                        final unit = complaint.unit?.trim();

                        if ((duration == null || duration.isEmpty) &&
                            (unit == null || unit.isEmpty)) {
                          return text;
                        } else {
                          return '$text (${duration ?? ''} ${unit ?? ''})';
                        }
                      })
                      .toSet()
                      .toList() ??
                  [];

              chiefComplaintsName = analyzedComplaints;

              // chiefComplaints = appointmentRes.sData?.chiefComplaints ?? [];
              recommendationsLab =
                  appointmentRes.sData?.recommendationsLab ?? [];
              provisionalDiagnosis =
                  appointmentRes.sData?.provisionalDiagnosis ?? "";
              totalUsageTimeInSeconds =
                  appointmentRes.sData?.totalUsageTimeInSeconds ?? "";

              vital = [
                {
                  "created_at": widget.recording.addedOn ?? "",
                  "set_id": "29744",
                  "vitals": [
                    {
                      "vital_name": "Temperature",
                      "value": "${vitals?.temp?.value} ${vitals?.temp?.unit}"
                    },
                    {
                      "vital_name": "Blood Pressure",
                      "value":
                          "${vitals?.bp?.systolic}/${vitals?.bp?.diastolic} ${vitals?.bp?.unit}"
                    },
                    {
                      "vital_name": "Spo2",
                      "value": "${vitals?.spo2?.value} ${vitals?.spo2?.unit}"
                    },
                  ]
                }
              ];
            });
          } else {
            Utils.showToastMessage('${appointmentRes.sMessage}');
          }
        } else {
          // Utils.showToastMessage('Something went wrong!');
        }
      } catch (e) {
        //Utils.showToastMessage('Something went wrong!');
      } finally {
        //  Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  String formatAnalysedTime(String analysedTime) {
    try {
      DateTime dateTime = DateTime.parse(analysedTime);
      String dayWithSuffix(int day) {
        if (day >= 11 && day <= 13) return '${day}th';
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

      String day = dayWithSuffix(dateTime.day);
      String month = DateFormat('MMMM').format(dateTime);
      String year = DateFormat('y').format(dateTime);
      String time = DateFormat('h:mm a').format(dateTime);

      return '$day $month $year $time';
    } catch (e) {
      return analysedTime;
    }
  }

  String formatSecondsToMMSS(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  Future<String?> getPath() async {
    try {
      //Directory? externalDir;

      /*   if (Platform.isAndroid) {
        DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
        AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;

        if (androidInfo.version.sdkInt >= 30) {
          if (await Permission.manageExternalStorage.request() !=
              PermissionStatus.granted) {
            throw Exception('Manage external storage permission not granted');
          }
          externalDir = Directory('/storage/emulated/0/Download');
        } else {
          if (await Permission.storage.request() != PermissionStatus.granted) {
            throw Exception('Storage permission not granted');
          }
          externalDir = await getExternalStorageDirectory();
        }
      }*/

      //externalDir=await Utils.getDownloadDirectory();

      //  if (externalDir == null) throw Exception("External directory not found");

      final recordingsDir =
          Directory('/storage/emulated/0/Download/MyRecordings');

      if (!await recordingsDir.exists()) {
        throw Exception("MyRecordings folder not found");
      }

      final DateTime addedOnTime =
          DateTime.parse(widget.recording.addedOn.toString());
      final String id = widget.appointmentId.toString();

      final files = recordingsDir
          .listSync()
          .where((file) =>
              file is File &&
              file.path.endsWith('.mp3') &&
              file.path.contains('Voice_$id'))
          .cast<File>()
          .toList();

      if (files.isEmpty) {
        throw Exception('No audio files found for appointment ID: $id');
      }

      File? closestFile;
      Duration? smallestDifference;

      for (var file in files) {
        final filename = file.path.split('/').last;
        final parts = filename.split('_');

        if (parts.length >= 8) {
          final dateTimeString =
              '${parts[2]}-${parts[3]}-${parts[4]} ${parts[5]}:${parts[6]}:${parts[7].replaceAll('.wav', '')}';

          try {
            final fileTime = DateTime.parse(dateTimeString);

            if (fileTime.isAfter(addedOnTime)) continue;

            final diff = addedOnTime.difference(fileTime);

            if (smallestDifference == null || diff < smallestDifference) {
              closestFile = file;
              smallestDifference = diff;
            }
          } catch (e) {
            print('Error parsing date from filename: $e');
          }
        }
      }

      if (closestFile == null) {
        throw Exception(
            'No audio file found before or at ${widget.recording.addedOn}');
      }

      return closestFile.path;
    } catch (e) {
      print('getPath error: $e');
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return Card(
      margin: EdgeInsets.symmetric(vertical: 4.sp, horizontal: 0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.sp),
        side: BorderSide(color: Colors.grey.shade300, width: 1),
      ),
      elevation: 3,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8.sp, vertical: 0.sp),
        child: ExpansionTile(
          title: Text(
            analysedTime ?? "...",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: ArgonColors.black,
            ),
          ),
          initiallyExpanded: false,
          childrenPadding:
              EdgeInsets.symmetric(horizontal: 16.sp, vertical: 0.sp),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle(localText.analysedOn),
                Text(
                  analysedTime ?? '',
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      backgroundColor: Colors.black),
                ),
                SizedBox(height: 10.sp),
                SectionTitle(localText.hearRecording),
                if (!showPlayer)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        showPlayer = true;
                      });
                    },
                    child: Icon(
                      Icons.volume_up_outlined,
                      color: ArgonColors.black,
                      size: 42.sp,
                    ),
                  ),
                if (showPlayer)
                  StaticAudioPlayerWidget(
                    addedOn: widget.recording.addedOn!,
                    id: widget.appointmentId,
                  ),
                SizedBox(height: 10.sp),
                if (showAnalysedNoteSummary) ...[
                  SectionTitle(localText.transcribedNote),
                  Text(
                    (transcribedAudio != null && transcribedAudio != "")
                        ? transcribedAudio!
                        : "N/A",
                    style: TextStyle(fontSize: 12),
                  ),
                  SectionTitle(localText.totalUsageTime),
                  Text(
                    (totalUsageTimeInSeconds != null &&
                            totalUsageTimeInSeconds != "")
                        ? formatSecondsToMMSS(
                            int.parse(totalUsageTimeInSeconds ?? "0"))
                        : "00:00",
                    style: TextStyle(
                      fontSize: 12.0,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      backgroundColor: Colors.black,
                    ),
                  ),
                ],
                //SizedBox(height: 5.sp),
                Row(
                  children: [
                    SectionTitle(localText.analysedNotedSummary),
                    if (isExpand) SizedBox(width: 8.sp),
                    if (isExpand)
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            showAnalysedNoteSummary = !showAnalysedNoteSummary;
                          });
                        },
                        child: Icon(
                          Icons.info,
                          color: ArgonColors.black,
                          size: 20.sp,
                        ),
                      ),
                  ],
                ),
                if (!isExpand)
                  TextButton(
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.orangeAccent,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      setState(() {
                        isExpand = true;
                      });
                    },
                    child: Text(localText.view,
                        style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                if (isExpand) ...[
                  SectionTitle(localText.chiefComplaints),
                  BulletList(
                    chiefComplaintsName?.map((c) => "${c}").toList() ?? [],
                  ),
                  SectionTitle(localText.vitals),
                  VitalsTable(vitals: vital),
                  SectionTitle(localText.provisionalDiagnosis),
                  InfoCard(
                      provisionalDiagnosis ?? localText.noDiagnosisAvailable),
                  SectionTitle(localText.recommendations),
                  BulletList(recommendations ?? []),
                  SectionTitle(localText.advice),
                  InfoCard(advice ?? localText.noAdvice),
                  SectionTitle(localText.followUp),
                  InfoCard(
                      "${localText.dateLabel}: ${(followUp?.followUpDate != null && followUp?.followUpDate != 'null' && followUp?.followUpDate != '01-01-0001') /*followUp?.followUpDate != '01-01-0001'*/ ? followUp?.followUpDate : localText.na}\n${localText.instruction}: ${(followUp?.instructions != null && followUp?.instructions != '') ? followUp?.instructions : localText.na}"),
                  SectionTitle(localText.drugList),
                  DrugTable(prescriptions: prescription ?? []),
                ],
              ],
            )
          ],
        ),
      ),
    );
  }
}
/*

class AnalyzedTile extends StatefulWidget {
  final String appointmentId;
  final String recordingId;
  final String addedOn;

  const AnalyzedTile({
    super.key,
    required this.appointmentId,
    required this.recordingId,
    required this.addedOn,
  });

  @override
  State<AnalyzedTile> createState() => _AnalyzedTileState();
}

class _AnalyzedTileState extends State<AnalyzedTile> {
  AudioPlayer _audioPlayer = AudioPlayer();
  bool isExpanded = false;
  bool showPlayer = false;
  bool showAnalysedNoteSummary = false;

  String? advice;
  Vitals? vitals;
  FollowUp? followUp;
  List<Prescription>? prescription;
  String? finalDiagnosis;
  List<String>? recommendations;
  List<ChiefComplaints>? chiefComplaints;
  List<RecommendationsLab>? recommendationsLab;
  String? provisionalDiagnosis;
  String? totalUsageTimeInSeconds;
  List<Map<String, dynamic>> vital = [];

  String? analysedTime;
  final box = GetStorage();

  Future<void> _fetchData() async {
    if (await Utils.isConnected()) {
      Utils.onLoading(context);

      Appointmentcontroller appointmentcontroller = Appointmentcontroller();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final responseVA = await appointmentcontroller.getAppointmentDetailsVC(
            widget.recordingId, token);
        if (responseVA != null) {
          AppointmentDetailsVaResponse appointmentRes =
              AppointmentDetailsVaResponse.fromJson(responseVA.data);

          if (appointmentRes.sCode == 200) {
            setState(() {
              analysedTime = _formatAnalysedTime(widget.addedOn);
              advice = appointmentRes.sData?.advice ?? "";
              vitals = appointmentRes.sData?.vitals;
              followUp = appointmentRes.sData?.followUp;
              prescription = appointmentRes.sData?.prescription ?? [];
              finalDiagnosis = appointmentRes.sData?.finalDiagnosis ?? "";
              recommendations = appointmentRes.sData?.recommendations ?? [];
              chiefComplaints = appointmentRes.sData?.chiefComplaints ?? [];
              recommendationsLab =
                  appointmentRes.sData?.recommendationsLab ?? [];
              provisionalDiagnosis =
                  appointmentRes.sData?.provisionalDiagnosis ?? "";
              totalUsageTimeInSeconds =
                  appointmentRes.sData?.totalUsageTimeInSeconds ?? "";

              vital = [
                {
                  "created_at": "06-01-2025 18:03:50",
                  "set_id": "29744",
                  "vitals": [
                    {
                      "vital_name": "Temperature",
                      "value": "${vitals?.temp?.value} ${vitals?.temp?.unit}"
                    },
                    {
                      "vital_name": "Blood Pressure",
                      "value":
                          "${vitals?.bp?.systolic}/${vitals?.bp?.diastolic} ${vitals?.bp?.unit}"
                    },
                    {
                      "vital_name": "Spo2",
                      "value": "${vitals?.spo2?.value} ${vitals?.spo2?.unit}"
                    },
                  ]
                }
              ];
            });
          } else {
            Utils.showToastMessage('${appointmentRes.sMessage}');
          }
        } else {
          //Utils.showToastMessage('Something went wrong!');
        }
      } catch (e) {
       // Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  String _formatAnalysedTime(String inputTime) {
    DateTime dateTime = DateTime.parse(inputTime);

    String dayWithSuffix(int day) {
      if (day >= 11 && day <= 13) return '${day}th';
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

    String day = dayWithSuffix(dateTime.day);
    String month = DateFormat('MMMM').format(dateTime);
    String year = DateFormat('y').format(dateTime);
    String time = DateFormat('h:mm a').format(dateTime);

    return '$day $month $year $time';
  }

  String formatSecondsToMMSS(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;

    final minutesStr = minutes.toString().padLeft(2, '0');
    final secondsStr = seconds.toString().padLeft(2, '0');

    return '$minutesStr:$secondsStr';
  }

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      onExpansionChanged: (expanded) {
        if (expanded && !isExpanded) {
          _fetchData();
        }
        setState(() {
          isExpanded = expanded;
        });
      },
      title: Text(
        'Recording on: ${_formatAnalysedTime(widget.addedOn)}',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14.sp),
      ),
      children: [
        if (analysedTime != null)
          Padding(
            padding: EdgeInsets.all(12.sp),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("Analysed on : $analysedTime",
                    style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                        backgroundColor: Colors.black,
                        color: Colors.white)),
                SizedBox(height: 10.sp),
                SectionTitle("Hear Recording"),
                if (!showPlayer)
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        showPlayer = true;
                      });
                    },
                    child: Icon(Icons.volume_up_outlined,
                        size: 42.sp, color: ArgonColors.black),
                  ),
                if (showPlayer)
                  StaticAudioPlayerWidget(
                    addedOn: widget.addedOn,
                    id: widget.appointmentId,
                  ),
                SizedBox(height: 10.sp),
                SectionTitle("Chief Complaints"),
                BulletList(chiefComplaints
                        ?.map((c) => "${c.complaint} (${c.duration} ${c.unit})")
                        .toList() ??
                    []),
                SectionTitle("Vitals"),
                VitalsTable(vitals: vital),
                SectionTitle("Provisional Diagnosis"),
                InfoCard(provisionalDiagnosis ?? "No diagnosis available"),
                SectionTitle("Recommendations"),
                BulletList(recommendations ?? []),
                SectionTitle("Advice"),
                InfoCard(advice ?? ""),
                SectionTitle("Follow-Up"),
                InfoCard(
                    "Date: ${followUp?.followUpDate}\nInstructions: ${followUp?.instructions}"),
                SectionTitle("Drug List"),
                DrugTable(prescriptions: prescription ?? []),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
*/

/*
class ViewAnalyzedNotesSummary extends StatefulWidget {
  final String appointmentId;
  final List<SDataList> listRecording;
  const ViewAnalyzedNotesSummary(
      {super.key, required this.appointmentId, required this.listRecording});

  @override
  State<ViewAnalyzedNotesSummary> createState() =>
      _ViewAnalyzedNotesSummaryState();
}

class _ViewAnalyzedNotesSummaryState extends State<ViewAnalyzedNotesSummary> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Map<String, dynamic>> vital = [];
  bool isABDMEnabled = true;
  bool searchFlag = false;
  bool isPlaying = false;
  bool showAnalysedNoteSummary = false;
  bool isExpand = false;
  bool showPlayer = false;
  AudioPlayer _audioPlayer = AudioPlayer();
  final box = GetStorage();
  String? advice;
  Vitals? vitals;
  FollowUp? followUp;
  List<Prescription>? prescription;
  String? finalDiagnosis;
  List<String>? recommendations;
  List<ChiefComplaints>? chiefComplaints;
  List<RecommendationsLab>? recommendationsLab;
  String? provisionalDiagnosis;
  String? totalUsageTimeInSeconds;
  String? analysedTime;

  String formatAnalysedTime(String analysedTime) {
    DateTime dateTime = DateTime.parse(analysedTime);

    // Format day with suffix (e.g., 1st, 2nd, 3rd)
    String dayWithSuffix(int day) {
      if (day >= 11 && day <= 13) return '${day}th';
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

    String day = dayWithSuffix(dateTime.day);
    String month = DateFormat('MMMM').format(dateTime); // e.g., July
    String year = DateFormat('y').format(dateTime); // e.g., 2025
    String time = DateFormat('h:mm a').format(dateTime); // e.g., 4:25 PM

    return '$day $month $year $time';
  }

  Future<void> _getData() async {
    if (await Utils.isConnected()) {
      Utils.onLoading(context);

      Appointmentcontroller appointmentcontroller = Appointmentcontroller();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final responseVA = await appointmentcontroller.getAppointmentDetailsVC(
            widget.recordingId ?? "", token);
        if (responseVA != null) {
          AppointmentDetailsVaResponse appointmentRes =
              AppointmentDetailsVaResponse.fromJson(responseVA.data);

          if (appointmentRes.sCode == 200) {
            setState(() {
              analysedTime = widget.addedOn ?? "";
              if (analysedTime != null && analysedTime != "") {
                analysedTime = formatAnalysedTime(analysedTime!);
              }
              advice = appointmentRes.sData?.advice ?? "";
              vitals = appointmentRes.sData?.vitals;
              followUp = appointmentRes.sData?.followUp;
              prescription = appointmentRes.sData?.prescription ?? [];
              finalDiagnosis = appointmentRes.sData?.finalDiagnosis ?? "";
              recommendations = appointmentRes.sData?.recommendations ?? [];
              chiefComplaints = appointmentRes.sData?.chiefComplaints ?? [];
              recommendationsLab =
                  appointmentRes.sData?.recommendationsLab ?? [];
              provisionalDiagnosis =
                  appointmentRes.sData?.provisionalDiagnosis ?? "";
              totalUsageTimeInSeconds =
                  appointmentRes.sData?.totalUsageTimeInSeconds ?? "";

              vital = [
                {
                  "created_at": "06-01-2025 18:03:50",
                  "set_id": "29744",
                  "vitals": [
                    {
                      "vital_name": "Temperature",
                      "value": "${vitals?.temp?.value} ${vitals?.temp?.unit}"
                    },
                    {
                      "vital_name": "Blood Pressure",
                      "value":
                          "${vitals?.bp?.systolic}/${vitals?.bp?.diastolic} ${vitals?.bp?.unit}"
                    },
                    {
                      "vital_name": "Spo2",
                      "value": "${vitals?.spo2?.value} ${vitals?.spo2?.unit}"
                    },
                  ]
                }
              ];
            });
          } else {
            Utils.showToastMessage('${appointmentRes.sMessage}');
          }
        } else {
          Utils.showToastMessage('Something went wrong!');
          print(responseVA);
        }
      } catch (e) {
        Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    var a = widget.recordingId;
    print('a');
    _getData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawerEnableOpenDragGesture: false,
      key: _scaffoldKey,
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
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionTitle(
                "Analysed Notes Summary ",
              ),
              SizedBox(height: 10.sp),
              Text(
                "Analysed on : "
                "${analysedTime}",
                style: TextStyle(
                  fontSize: 12.0.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white, // Set text color to white
                  backgroundColor:
                      Colors.black, // Set background color to black
                ),
              ),

              SizedBox(height: 10.sp),
              SectionTitle(
                'Hear Recording',
              ),
              SizedBox(height: 10.sp),
              if (!showPlayer)
                GestureDetector(
                  onTap: () {
                    setState(() {
                      showPlayer = true;
                    });
                  },
                  //onTap: _toggleAudio,
                  child: Icon(
                    Icons.volume_up_outlined,
                    // isPlaying ? Icons.pause_circle_outline : Icons.volume_up_outlined,
                    color: ArgonColors.black,
                    size: 42.sp,
                  ),
                ),
              if (showPlayer)
                StaticAudioPlayerWidget(
                    addedOn: widget.addedOn, id: widget.appointmentId),
              SizedBox(height: 10.sp),
              if (showAnalysedNoteSummary)
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(
                      'Transcribed Notes',
                    ),
                    SizedBox(
                      height: 5.h,
                    ),
                    Text(
                      'N/A',
                      style: TextStyle(
                        fontSize: 12.sp,
                      ),
                    ),
                    SectionTitle(
                      "Total Usage Time",
                    ),
                    SizedBox(height: 5.sp),
                    Text(
                      formatSecondsToMMSS(
                              int.parse(totalUsageTimeInSeconds!)) ??
                          "",
                      style: TextStyle(
                        fontSize: 12.0.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white, // Set text color to white
                        backgroundColor:
                            Colors.black, // Set background color to black
                      ),
                    ),
                  ],
                ),

              Row(
                children: [
                  SectionTitle(
                    'Analysed Noted Summary',
                  ),
                  if (isExpand) SizedBox(width: 8.sp),
                  if (isExpand)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          showAnalysedNoteSummary = !showAnalysedNoteSummary;
                        });
                      },
                      child: Icon(
                        Icons.info,
                        color: ArgonColors.black,
                        size: 22.sp,
                      ),
                    ),
                ],
              ),

// Expand Button
              if (!isExpand)
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.orangeAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero, // No border radius
                    ),
                  ),
                  onPressed: () {
                    setState(() {
                      isExpand = true;
                    });
                  },
                  child: Text('View',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              if (isExpand) ...[
                SectionTitle("Chief Complaints"),
                BulletList(chiefComplaints
                        ?.map((c) => "${c.complaint} (${c.duration} ${c.unit})")
                        .toList() ??
                    []),
                SectionTitle("Vitals"),
                VitalsTable(vitals: vital!),
                SectionTitle("Provisional Diagnosis"),
                InfoCard(provisionalDiagnosis ?? "No diagnosis available"),
                SectionTitle("Recommendations"),
                BulletList(recommendations!.map((r) => r.toString()).toList()),
                SectionTitle("Advice"),
                InfoCard(advice!),
                SectionTitle("Follow-Up"),
                InfoCard(
                    "Date: ${followUp?.followUpDate}\nInstructions: ${followUp?.instructions}"),
                SectionTitle("Drug List"),
                DrugTable(prescriptions: prescription ?? []),
                SizedBox(
                  height: 20.sp,
                ),
              ]
            ],
          ),
        ),
      ),
    );
  }

  String formatSecondsToMMSS(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;

    final minutesStr = minutes.toString().padLeft(2, '0');
    final secondsStr = seconds.toString().padLeft(2, '0');

    return '$minutesStr:$secondsStr';
  }
}
*/

class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 15,
          color: ArgonColors.black,
        ),
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  final String text;
  const InfoCard(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      child: Text(text, style: TextStyle(fontSize: 12)),
    );
  }
}

// Widget for Bullet Lists
class BulletList extends StatelessWidget {
  final List<String> items;
  const BulletList(this.items, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: items.map((item) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2.0),
          child: Row(
            children: [
              const Icon(Icons.circle, size: 6),
              const SizedBox(width: 8),
              Expanded(child: Text(item, style: TextStyle(fontSize: 12))),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class VitalsTable extends StatelessWidget {
  final List<Map<String, dynamic>> vitals;

  VitalsTable({required this.vitals});

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    if (vitals.isEmpty) {
      return Center(child: Text(localText.noVitalsAvailable));
    }

    final latestVitals = vitals.first["vitals"] as List<Map<String, dynamic>>;

    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      shadowColor: Color(0xFFD3D3D3),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Padding(
        padding: EdgeInsets.all(0.0),
        child: Table(
          columnWidths: {
            0: FixedColumnWidth(120.w),
            1: FixedColumnWidth(120.w),
          },
          children: [
            _buildVitalsRow([localText.vitalName, localText.value],
                isHeader: true),
            ...latestVitals.map((vital) => _buildVitalsRow([
                  vital["vital_name"].toString(),
                  vital["value"].toString(),
                ]))
          ],
        ),
      ),
    );
  }

  TableRow _buildVitalsRow(List<String> cells, {bool isHeader = false}) {
    return TableRow(
      decoration: BoxDecoration(
        color: isHeader ? ArgonColors.blueApp.withOpacity(0.2) : Colors.white,
      ),
      children: cells.map((cell) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          child: Text(
            cell,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
              color: isHeader ? Colors.black : Colors.grey[800],
            ),
            textAlign: TextAlign.center,
          ),
        );
      }).toList(),
    );
  }
}

class DrugTable extends StatelessWidget {
  final List<Prescription>? prescriptions;

  DrugTable({this.prescriptions});

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (prescriptions != null && prescriptions!.isNotEmpty)
          ListView.builder(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: prescriptions!.length,
            itemBuilder: (context, index) {
              final drug = prescriptions![index];
              return Container(
                margin: EdgeInsets.only(bottom: 12),
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.15),
                      blurRadius: 6.0,
                      spreadRadius: 2.0,
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      drug.medicine ?? localText.unknown,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    GridView.count(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      childAspectRatio: 3,
                      children: [
                        _buildRow(localText.strength, drug.strength ?? ""),
                        _buildRow(
                            localText.formulation, drug.formulation ?? ""),
                        _buildRow(localText.frequency, drug.frequency ?? ""),
                        _buildRow(
                            localText.noOfDays, drug.days?.toString() ?? ""),
                        _buildRow(
                            localText.instruction, drug.instruction ?? ""),
                        _buildRow(localText.matchingDrugs,
                            drug.matchingDrugs?.toString() ?? ""),
                      ],
                    ),
                  ],
                ),
              );
            },
          )
        else
          Center(
              child: Text(
            localText.noPrescriptionsAvailable,
            style: TextStyle(fontSize: 12),
          )),
      ],
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            "$label : ",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: ArgonColors.black,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 12, color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }
}
