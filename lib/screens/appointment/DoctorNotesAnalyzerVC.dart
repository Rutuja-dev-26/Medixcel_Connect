import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:outpatient_department/constants/Constant.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/screens/appointment/voice_recording_screen.dart';
import 'package:outpatient_department/widgets/app_bar.dart';
import 'package:outpatient_department/widgets/drawer.dart';

import '../../Controller/get_patient_appoinment_controller.dart';
import '../../Model/Appointment/GetAppointmentData.dart'
    show GetAppointmentData, AppointmentData;
import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/Appointment/VoiceAnalyserClass.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/AudioPlayer.dart';
import '../../widgets/StaticAudioPlayer.dart';
import '../../widgets/TeleConsultPopup.dart';
import '../consultation/consultation_manual.dart';
import '../consultationVMP/ConsultationMainScreen.dart';
import 'consultation_manual.dart';
import 'consultation_view_manual.dart';

class DoctorNotesAnalyzerVC extends StatefulWidget {
  final VoiceAnalyserClass? voiceAnalyserClass;
  final Appointments appointment;
  final String? currentFilePath;
  final String? analysedTime;
  final String? audioLength;
  final bool? isNewScreen;

  const DoctorNotesAnalyzerVC(
      {super.key,
      required this.appointment,
      required this.voiceAnalyserClass,
      required this.currentFilePath,
      required this.analysedTime,
      required this.audioLength,
      this.isNewScreen=false});

  @override
  State<DoctorNotesAnalyzerVC> createState() => _DoctorNotesAnalyzerVCState();
}

class _DoctorNotesAnalyzerVCState extends State<DoctorNotesAnalyzerVC> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  bool isSummaryExpanded = false;
  bool searchFlag = false;
  String? transcribedNotes;
  bool isExpanded = false;
  //List<ChiefComplaint>? chiefComplaints;
  List<String>? chiefComplaintsName;
  Vital? vital;
  String? provisionalDiagnosis;
  String? finalDiagnosis;
  List<String>? recommendations;
  List<Prescription>? prescription;
  String? advice;
  FollowUp? followUp;
  AppointmentData? getAppointmentData;
  final box = GetStorage();
  bool showPlayer = false;

  String safeValue(String? value) {
    if (value == null ||
        value.trim().isEmpty ||
        value == "null" ||
        value == "01-01-0001") {
      return Constant.nA;
    }
    return value;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    if (widget.voiceAnalyserClass?.sData != null) {
      setState(() {
        transcribedNotes =
            widget.voiceAnalyserClass?.sData?.transcribedAudio ?? "";
        //chiefComplaints=widget.voiceAnalyserClass?.sData?.analyzedData?.chiefComplaints ?? [];
        vital = widget.voiceAnalyserClass?.sData?.analyzedData?.vital ?? null;
        provisionalDiagnosis = widget.voiceAnalyserClass?.sData?.analyzedData
                ?.provisionalDiagnosis ??
            "";
        finalDiagnosis =
            widget.voiceAnalyserClass?.sData?.analyzedData?.finalDiagnosis ??
                "";
        recommendations =
            widget.voiceAnalyserClass?.sData?.analyzedData?.recommendations ??
                [];
        prescription =
            widget.voiceAnalyserClass?.sData?.analyzedData?.prescription ?? [];
        advice = widget.voiceAnalyserClass?.sData?.analyzedData?.advice ?? "";
        followUp =
            widget.voiceAnalyserClass?.sData?.analyzedData?.followUp ?? null;

        final analyzedComplaints = widget
                .voiceAnalyserClass?.sData?.analyzedData?.chiefComplaints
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

        chiefComplaintsName = analyzedComplaints;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return Scaffold(
      drawerEnableOpenDragGesture: false,
      backgroundColor: ArgonColors.white,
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
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    localText.doctorNotesAnalyser,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Spacer(),
                  IconButton(
                    icon: Icon(Icons.play_arrow_rounded,
                        color: ArgonColors.primary, size: 24),
                    onPressed: () {
                      setState(() {
                        showPlayer = !showPlayer;
                      });
                      /* showDialog(
                        context: context,
                        barrierDismissible: true,
                        builder: (context) {
                          return Dialog(
                            insetPadding: EdgeInsets.zero,
                            backgroundColor:
                                Colors.transparent, // allows full width content
                            child: Center(
                              child: Container(
                                width: MediaQuery.of(context).size.width *
                                    0.95, // 95% full width
                                padding: EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Title row
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "Play Audio",
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        IconButton(
                                          icon: Icon(Icons.close),
                                          onPressed: () =>
                                              Navigator.pop(context),
                                        ),
                                      ],
                                    ),

                                    SizedBox(height: 20),

                                    // Audio player
                                    AudioPlayerWidget(
                                      filePath: widget.currentFilePath ?? "",
                                    ),

                                    SizedBox(height: 10),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      );*/
                    },
                  )
                ],
              ),
              Divider(),
              if (showPlayer) ...[
                SizedBox(
                  height: 10,
                ),
                SectionTitle(localText.hearRecording),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: AudioPlayerWidget(
                    filePath: widget.currentFilePath ?? "",
                  ),
                ),
              ],

              Theme(
                data: Theme.of(context).copyWith(
                  dividerColor: Colors.transparent,
                ),
                child: ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  childrenPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 8),

                  /// Remove default arrow
                  trailing: SizedBox.shrink(),

                  /// Listen to expand/collapse
                  onExpansionChanged: (expanded) {
                    setState(() => isExpanded = expanded);
                  },

                  title: Row(
                    children: [
                      SectionTitle(localText.transcribedNotes),
                      SizedBox(width: 8),

                      /// Custom rotating icon
                      AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0, // 0.5 = 180° rotation
                        duration: Duration(milliseconds: 200),
                        child: Icon(
                          Icons.keyboard_arrow_down_rounded,
                          size: 22,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),

                  children: [
                    if (transcribedNotes != null &&
                        transcribedNotes!.trim().isNotEmpty)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          transcribedNotes!,
                          style: TextStyle(fontSize: 12),
                        ),
                      )
                    else
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          Constant.nA,
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                  ],
                ),
              ),

              SectionTitle(localText.chiefComplaints),
              SizedBox(height: 3),
              (chiefComplaintsName == null || chiefComplaintsName!.isEmpty)
                  ? Text(
                      Constant.nA,
                      style: TextStyle(fontSize: 12),
                    )
                  : BulletList(chiefComplaintsName!),
              SizedBox(height: 5),
              SectionTitle(localText.vitals),
              VitalsTable(
                vital: vital ?? null,
              ),
              SizedBox(height: 5),
              SectionTitle(localText.provisionalDiagnosis),
              SizedBox(height: 3),
              InfoCard(provisionalDiagnosis ?? ""),
              SizedBox(height: 5),
              SectionTitle(localText.recommendations),
              SizedBox(height: 3),
              (recommendations == null || recommendations!.isEmpty)
                  ? Text(Constant.nA)
                  : BulletList(recommendations!),

              SizedBox(height: 5),
              SectionTitle(localText.advice),
              InfoCard(advice ?? ""),
              SizedBox(height: 5),
              SectionTitle(localText.followUp),
              SizedBox(height: 3),
              InfoCard(
                  "${localText.dateLabel} : ${safeValue(followUp?.followUpDate)}\n"
                  "${localText.instructions} : ${safeValue(followUp?.instructions)}"),
              SizedBox(height: 5),
              SectionTitle(localText.drugListSelectOne),
              SizedBox(height: 3),
              DrugTable(
                prescriptions: prescription ?? [],
              ),
              SizedBox(
                height: 20.sp,
              ),
              // Center(
              //   child: ElevatedButton(
              //     onPressed: () {
              //       Navigator.pushReplacement(
              //         context,
              //         MaterialPageRoute(
              //           builder: (context) =>
              //               // ManualConsultationScreen(
              //               //   appointment: widget.appointment,
              //               //   tokenResponse: widget.voiceAnalyserClass,
              //               //   currentFilePath: widget.currentFilePath,
              //               //   analysedTime: widget.analysedTime,
              //               //   audioLength: widget.audioLength,
              //               // ),
              //               ManualViewConsultationScreen(
              //             appointment: widget.appointment,
              //             // tokenResponse: widget.voiceAnalyserClass,
              //             // currentFilePath: widget.currentFilePath,
              //             // analysedTime: widget.analysedTime,
              //             // audioLength: widget.audioLength,
              //           ),
              //         ),
              //       );
              //     },
              //     style: ElevatedButton.styleFrom(
              //       backgroundColor: ArgonColors.primary,
              //       padding:
              //           EdgeInsets.symmetric(vertical: 6.0, horizontal: 20.0),
              //       shape: RoundedRectangleBorder(
              //           borderRadius: BorderRadius.circular(10)),
              //     ),
              //     child: Text(
              //       "View Consultation",
              //       style: TextStyle(
              //           color: Colors.white,
              //           fontSize: 15.0,
              //           fontWeight: FontWeight.bold),
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                /*Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ManualViewConsultationScreen(
                      appointment: widget.appointment,
                    ),
                  ),
                );*/

                await _fetchGetAppointmentData();
                if (widget.isNewScreen!) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ConsultationMainScreen(
                        appointmentData: getAppointmentData,
                        appointment: widget.appointment,
                      ),
                    ),
                  );
                } else {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ConsultationManualPage(
                        getAppointmentData: getAppointmentData,
                        appointment: widget.appointment,
                      ),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: ArgonColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                "View Consultation",
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 15.0,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _fetchGetAppointmentData() async {
    //  isLoading=true;
    if (await Utils.isConnected()) {
      Utils.onLoading(context);
      try {
        final controller = GetPatientAppointmentsController();
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;
        String appointmentId =
            widget.appointment?.appointmentId?.toString() ?? "";
        print('token: $token');

        final response =
            await controller.getAppointmentData(appointmentId, token);
        print('  ➤ Appointment ID: $appointmentId');
        print('GetAppointmentData: ${response?.data}');

        if (response != null && response.statusCode == 200) {
          print('  ➤ Response Data: ${response?.data}');
          final result = GetAppointmentData.fromJson(response.data);
          setState(() {
            getAppointmentData = result.sData?.appointmentData;
          });
        }
      } catch (e) {
      } finally {
        Navigator.pop(context);

        setState(() {
          //   isLoading = false;
        });
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }
}

// Widget for Section Titles
class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 15,
        color: ArgonColors.black,
      ),
    );
  }
}

class InfoCard extends StatelessWidget {
  final String? text;
  const InfoCard(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final displayText =
        (text == null || text!.trim().isEmpty) ? Constant.nA : text!;

    return Container(
      width: double.infinity,
      child: Text(
        displayText,
        style: TextStyle(fontSize: 12),
      ),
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
        return Row(
          children: [
            const Icon(Icons.circle, size: 8),
            const SizedBox(width: 8),
            Expanded(child: Text(item, style: TextStyle(fontSize: 12))),
          ],
        );
      }).toList(),
    );
  }
}

// Widget for Vitals Table
class VitalsTable extends StatelessWidget {
  final Vital? vital;

  VitalsTable({this.vital});
  String formatVital(dynamic value, String unit) {
    if (value == null || value == 0 || value.toString().trim().isEmpty) {
      return "--";
    }
    return "$value $unit";
  }

  String formatBP(int? sys, int? dia, String? unit) {
    if ((sys == null || sys == 0) && (dia == null || dia == 0)) {
      return "--";
    }
    return "$sys/$dia ${unit ?? ""}";
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      shadowColor: Color(0xFFD3D3D3),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10.0), // Rounded edges
      ),
      child: Padding(
        padding: EdgeInsets.all(0.0),
        child: Table(
          columnWidths: {
            0: FixedColumnWidth(95.w),
            1: FixedColumnWidth(80.w),
            2: FixedColumnWidth(80.w),
            3: FixedColumnWidth(75.w),
          },
          children: [
            _buildVitalsRow([
              localText.temperature,
              localText.bloodPressure,
              localText.heartRate,
              "SpO2"
            ], isHeader: true),
            _buildVitalsRow([
              formatVital(vital?.temp?.value, vital?.temp?.unit ?? ""),
              formatBP(
                  vital?.bp?.systolic, vital?.bp?.diastolic, vital?.bp?.unit),
              "--",
              formatVital(vital?.spo2?.value, vital?.spo2?.unit ?? ""),
            ]),
          ],
        ),
      ),
    );
  }

  TableRow _buildVitalsRow(List<String> cells, {bool isHeader = false}) {
    return TableRow(
      decoration: BoxDecoration(
        color: isHeader
            ? Colors.blueAccent.withOpacity(0.2)
            : Colors.white, // Header background
      ),
      children: cells.map((cell) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
              /* border: Border(
              bottom: BorderSide(color: Colors.grey.shade300, width: 1), // Bottom border only
            ),
            */
              ),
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
                      drug.medicine ?? "Unknown",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    GridView.count(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      childAspectRatio: 4,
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
        children: [
          Text(
            "$label : ",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Colors.black87,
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
