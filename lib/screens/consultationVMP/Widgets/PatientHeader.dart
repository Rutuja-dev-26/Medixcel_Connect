import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../../Controller/AppointmentController.dart';
import '../../../Controller/get_patient_appoinment_controller.dart';
import '../../../Controller/search_patient_controller.dart';
import '../../../Model/Appointment/AppointmentVAResponse.dart';
import '../../../Model/Appointment/GetAppointmentData.dart';
import '../../../Model/Appointment/GetAppointments.dart';
import '../../../Model/clinic/select_clinic_response.dart';
import '../../../Model/patient/get_profile_image_resposne.dart';
import '../../../constants/Constant.dart';
import '../../../constants/Theme.dart';
import '../../../constants/utils.dart';
import '../../../widgets/TeleConsultPopup.dart';
import '../../appointment/consultation_photo.dart';
import '../../appointment/consultation_voice.dart';
import '../../appointment/view_analyser_summary.dart';
import '../../patient/patient_history_screen.dart';
import 'VitalsDashboardPage.dart';

class PatientHeader extends StatefulWidget {
  Appointments appointment;
  bool? showConsultationOption;
  AppointmentData? appointmentData;
  int? consultationtype;
  List<dynamic> vitalData;
  bool isVitalsFilled;
  final Function(List<dynamic>) onVitalChanged;

  PatientHeader(
      {super.key,
      required this.appointment,
      this.showConsultationOption,
      this.consultationtype,
      this.appointmentData,
      required this.vitalData,
      required this.isVitalsFilled,
      required this.onVitalChanged});

  @override
  State<PatientHeader> createState() => _PatientHeaderState();
}

class _PatientHeaderState extends State<PatientHeader> {
  String selectedProfileImage = "";
  var name, mrn, ageGender, age, gender;
  final box = GetStorage();
  bool isPlaying = false;
  bool showABHA = false;

  @override
  void initState() {
    super.initState();

    if (widget.appointment.teleconsultationTypeId == 1) {
      _fetchGetAppointmentData();
    }

    _getDataVoicePlayRecord();

    name = widget.appointment.name ?? "";
    // PATIENT NO -> last 4 digits only
    mrn = widget.appointment.patientNo != null &&
            widget.appointment.patientNo!.length >= 4
        ? widget.appointment.patientNo!.substring(
            widget.appointment.patientNo!.length - 4,
          )
        : (widget.appointment.patientNo ?? "");

    // GENDER FIRST LETTER CAPITAL + AGE
    ageGender =
        "${(widget.appointment.gender != null && widget.appointment.gender!.isNotEmpty) ? widget.appointment.gender![0].toUpperCase() : ''}"
        "${(widget.appointment.age != null) ? '/${widget.appointment.age}' : ''}";

    age = (widget.appointment.age ?? 0).toString();
    gender = widget.appointment.gender ?? "";

    setState(() {
      name;
      mrn;
      ageGender;
      age;
      gender;
    });
    // ⬇️ You can add your initState logic here later if needed.
    _getPatientPhoto();
  }

  List<SDataList> listRecording = [];

  Future<void> _getDataVoicePlayRecord() async {
    if (await Utils.isConnected()) {
      // Utils.onLoading(context);

      Appointmentcontroller appointmentcontroller = Appointmentcontroller();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response = await appointmentcontroller.getAppointmentVC(
            widget.appointment.appointmentId.toString(), token);

        if (response != null) {
          AppointmentVaResponse appointments =
              AppointmentVaResponse.fromJson(response.data);

          if (appointments.sCode == 200) {
            setState(() {
              if (appointments.sData != null &&
                  appointments.sData!.isNotEmpty) {
                listRecording = appointments.sData!;
              }
            });
          } else {
            // Utils.showToastMessage('${appointments.sMessage}');
          }
        } else {
          //Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        //Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        //Navigator.pop(context);
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  AppointmentData? getAppointmentData;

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
            widget.appointment.appointmentId?.toString() ?? "";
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
        print(e);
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

  Widget base64ToImage(String base64String) {
    try {
      if (base64String.isNotEmpty) {
        return Container(
          alignment: Alignment.centerLeft,
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            image: DecorationImage(
              image: MemoryImage(base64Decode(base64String)),
              fit: BoxFit.cover,
            ),
          ),
        );
      } else {
        // Return a default widget if base64String is empty
        return (gender != null && gender!.isNotEmpty)
            ? Image.asset(
                fit: BoxFit.cover,
                width: 50,
                height: 50,
                (int.parse(age ?? '0') < 5)
                    ? 'assets/img/profile_children.png'
                    : ((gender == 'Female' || gender == 'F')
                        ? 'assets/img/female_icon.png'
                        : 'assets/img/male_icon.png'),
              )
            : Container(
                height: 26,
              ) /*CircleAvatar(
          radius: 26,
          backgroundImage:
          NetworkImage('https://i.pravatar.cc/150?img=3'),
        )*/
                as Widget;
      }
    } catch (e) {
      print('error in view UPI QR Code : $e');
      // Return an empty Container as fallback widget
      return CircleAvatar(
        radius: 26,
        backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=3'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) =>
                  PatientHistoryScreen(appointment: widget.appointment)),
        );
      },
      child: Container(
        color: ArgonColors.white,
        padding: EdgeInsets.only(top: 8, bottom: 0),
        child: Row(
          children: [
            base64ToImage(selectedProfileImage),
            /*CircleAvatar(
              radius: 26,
              backgroundImage: NetworkImage('https://i.pravatar.cc/150?img=3'),
            ),*/
            SizedBox(width: 12),
            Expanded(
                child: Stack(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// ---------------- LEFT SIDE: NAME ----------------
                        Expanded(
                          child: Text(
                            name,
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: ArgonColors.black),
                            softWrap: true,
                            overflow: TextOverflow.visible,
                          ),
                        ),

                        /// ---------------- RIGHT SIDE: ICONS ----------------
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            /// ABHA ICON
                            if (widget.appointment.abha_address?.isNotEmpty ??
                                false)
                              GestureDetector(
                                onTap: () =>
                                    setState(() => showABHA = !showABHA),
                                child: Image.asset(
                                  'assets/img/abha_logo.jpg',
                                  height: 32,
                                  width: 32,
                                ),
                              ),
                            SizedBox(width: 8),

                            /// PLAY ICON
                            /*if (listRecording.isNotEmpty)
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          ViewAnalyzedNotesSummary(
                                        appointmentId: widget
                                                .appointment.appointmentId
                                                ?.toString() ??
                                            '',
                                        listRecording: listRecording,
                                      ),
                                    ),
                                  );
                                },
                                child: Icon(
                                  isPlaying
                                      ? Icons.pause
                                      : Icons.play_arrow_rounded,
                                  color: ArgonColors.primary,
                                  size: 26,
                                ),
                              ),*/
                            SizedBox(width: 8),

                            /// VIDEO CALL ICON
                            if (widget.appointment.teleconsultationTypeId == 1)
                              GestureDetector(
                                onTap: () async {
                                  if (getAppointmentData != null) {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => TeleConsultPage(
                                          appointmentData: getAppointmentData!,
                                        ),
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
                                  size: 22,
                                ),
                              ),
                            SizedBox(width: 2),
                          ],
                        ),
                      ],
                    ),

                    SizedBox(height: 4),

                    /// ------------------ PATIENT NO ROW ------------------
                    /*  Text(
                    'Patient No : $mrn • $ageGender',
                    style: TextStyle(color: Colors.black, fontSize: 12),
                  ),*/

                    Text(
                      'Patient No : $mrn'
                      '${(gender?.trim().isEmpty ?? true) && (age == null || age == "0") ? "" : " • "}'
                      '${[
                        // Gender 1st letter
                        (gender?.trim().isNotEmpty ?? false)
                            ? gender!.trim()[0].toUpperCase()
                            : "",

                        // Age (not null, not empty, not zero)
                        (age != null && age != "0") ? age.toString() : "",
                      ].where((e) => e.isNotEmpty).join("/")}',
                      style: TextStyle(color: Colors.black, fontSize: 12),
                    ),

                    /// ------------------ MOBILE NO ROW ------------------
                    if (widget.appointment.mobile?.isNotEmpty ?? false) ...[
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.phone, color: Colors.black, size: 16),
                          SizedBox(width: 4),
                          Text(
                            widget.appointment.mobile ?? '',
                            style: TextStyle(color: Colors.black, fontSize: 12),
                          ),
                        ],
                      ),
                    ],

                    /// ------------------ ABHA ADDRESS ROW ------------------
                    if (showABHA &&
                        (widget.appointment.abha_address?.isNotEmpty ??
                            false)) ...[
                      SizedBox(height: 4),
                      Text(
                        widget.appointment.abha_address ?? "",
                        softWrap: true,
                        overflow: TextOverflow.visible,
                        style: TextStyle(color: Colors.black, fontSize: 12),
                      ),
                    ],
                    SizedBox(height: 20),
                  ],
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: _viewVitalsButton(context),
                ),

                /*if(widget.showConsultationOption??false)
                    Positioned(
                      top: (widget.appointment.teleconsultationTypeId == 1 ||
                          listRecording.isNotEmpty ||
                          (widget.appointment.abha_address?.isNotEmpty ?? false))?20:0,
                      right: 0,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: WhatsappBubbleMenuHorizontalRTL(
                          mainButtonColor: ArgonColors.primary,
                          mainIconColor: Colors.white,
                          items: [
                            if (widget.consultationtype!=1)
                              WhatsappBubbleItem(
                                icon: Icons.mic,
                                color: Colors.green,
                                onTap: () => consultationScreenOpen(1),
                              ),
                            if (widget.consultationtype!=2)
                              WhatsappBubbleItem(
                                icon: Icons.camera_alt,
                                color: Colors.orange,
                                onTap: () => consultationScreenOpen(2),
                              ),
                            if (widget.consultationtype!=3)
                              WhatsappBubbleItem(
                                icon: Icons.note_add_sharp,
                                color: Colors.purple,
                                onTap: () => consultationScreenOpen(3),
                              ),
                          ],
                        ),
                      ),
                    ),*/
              ],
            ))

            /*Wrap(
              spacing: 6,
              children: badges
                  .map((b) => Chip(
                        label: Text(b,
                            style: TextStyle(fontSize: 12, color: Colors.white)),
                        backgroundColor:
                            b == 'ALLERGIES' ? Colors.redAccent : Colors.amber,
                      ))
                  .toList(),
            ),*/
          ],
        ),
      ),
    );
  }

  // void consultationScreenOpen(int itemID){
  //
  //   if(itemID==1){
  //     Navigator.pushReplacement(
  //       context,
  //       MaterialPageRoute(
  //           builder: (context) => VoiceConsultationScreen(
  //             appointment: widget.appointment!,
  //             appointmentData: widget.appointmentData,
  //           )),
  //     );
  //   }
  //   else if (itemID==2){
  //     Navigator.pushReplacement(
  //       context,
  //       MaterialPageRoute(
  //           builder: (context) => ConsultationPhotoScreen(
  //             appointment: widget.appointment!,
  //             getAppointmentData: widget.appointmentData,
  //           )),
  //     );
  //   }
  //   else if(itemID==3){
  //     Navigator.pushReplacement(
  //         context,
  //         MaterialPageRoute(
  //           builder: (context) =>
  //               ConsultationManualPage(
  //                 appointment: widget.appointment!,
  //                 getAppointmentData: widget.appointmentData,
  //               ),
  //         ));
  //   }
  //
  //
  //
  // }
  Widget _viewVitalsButton(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: ArgonColors.greentick,
        minimumSize: const Size(0, 32), // perfect compact height
        padding: const EdgeInsets.symmetric(horizontal: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 0,
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PatientVitalsDashboardPage(
              appointmentId: widget.appointment.appointmentId.toString(),
              apiVitals: widget.vitalData,
              onVitalChanged: (flag) {
                setState(() => widget.isVitalsFilled = flag);
              },
              onSaveVitals: (value) {
                setState(() {
                  widget.vitalData = [];
                  widget.vitalData = List<Map<String, dynamic>>.from(value);
                });
                widget.onVitalChanged(List<dynamic>.from(value));
              },
            ),
          ),
        );
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/img/cardiogram.png',
            width: 14,
            height: 14,
            color: Colors.white,
          ),
          const SizedBox(width: 6),
          const Text(
            "View Vitals",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _getPatientPhoto() async {
    final box = GetStorage();
    try {
      var clinicResponse = box.read(Constant.clinicTokenResponse);

      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));

      String token = selectClinicResponse.sData!.sAuthToken!;

      SearchPatientController searchPatientController =
          SearchPatientController();
      Response? response = await searchPatientController.getProfileImage(
          token, widget.appointment.patientId ?? '');

      if (response != null && response.statusCode == 200) {
        GetProfileImageResposne getProfileImageResposne =
            GetProfileImageResposne.fromJson(response.data);

        setState(() {
          selectedProfileImage =
              getProfileImageResposne.sData?.profileImage ?? '';
          print('aaa');
        });
      } else {
        print("Failed to fetch patients: ${response?.statusCode}");
      }
    } catch (e) {
      print("Error: $e");
    } finally {
      /* setState(() {
        _isLoading = false;
      });*/
    }
  }
}
