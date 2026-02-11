import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:outpatient_department/Controller/get_patient_appoinment_controller.dart';
import 'package:outpatient_department/Model/Appointment/GetAppointments.dart';
import 'package:outpatient_department/Model/Appointment/getPatientAppointments.dart';
import 'package:outpatient_department/constants/Constant.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/screens/patient/PatientHistoryDetails.dart';
import 'package:outpatient_department/widgets/app_bar.dart';
import 'package:outpatient_department/widgets/drawer.dart';

import '../../Model/Appointment/GetAppointmentData.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/NoDataWidget.dart';
import '../../widgets/TeleConsultPopup.dart';
import '../../widgets/searchbar.dart';
import '../consultation/widgets/header.dart';
import '../consultation/widgets/medical_summary_widget.dart';

class PatientHistoryScreen extends StatefulWidget {
  final Appointments? appointment;

  const PatientHistoryScreen({super.key,required this.appointment});

  @override
  State<PatientHistoryScreen> createState() => _PatientHistoryScreenState();
}

class _PatientHistoryScreenState extends State<PatientHistoryScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  bool isSummaryExpanded = false;
  bool showABHA =false;
  final box = GetStorage();

  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  List<GetAppointment> getPatientAppointments = [];
  bool searchFlag = false;
  bool _isLoading = false;
  @override
  void initState() {
    filteredPatientData = Constant.samplePatientData;
    _searchPatientController.addListener(_filterAppointments);
    _fetchGetPatientAppointments();
    super.initState();
  }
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
  Future<void> _fetchGetPatientAppointments() async {

    if (await Utils.isConnected()) {
    try {
      setState(() {
        _isLoading = true;
      });
      final controller = GetPatientAppointmentsController();
      var clinicResponse = box.read(Constant.clinicTokenResponse);
      SelectClinicResponse selectClinicResponse =
      SelectClinicResponse.fromJson(json.decode(clinicResponse));
      String token = selectClinicResponse.sData!.sAuthToken!;

      final response = await controller.getPatientAppointments(widget.appointment?.patientId?.toString() ?? ''
          , token);
      print('GetPatientAppointments: ${response?.data}');

      if (response != null && response.statusCode == 200) {
        final result = GetPatientAppointments.fromJson(response.data);
        setState(() {
          print("history:$response");
          setState(() {
            getPatientAppointments = result.sData?.appointments ?? [];
          });

        });
      }

    }
    catch(e){}
    finally{
      setState(() {
        _isLoading = false;
      });
    }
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

  @override
  void dispose() {
    _searchPatientController.removeListener(_filterAppointments);
    _searchPatientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    final appointment = widget.appointment;
    return Scaffold(
      backgroundColor: ArgonColors.white,
      key: _scaffoldKey,
      drawerEnableOpenDragGesture: false,
      drawer: ArgonDrawer(currentPage: ''),
      appBar: CustomAppBar(
        doctorName: Constant.doctorname,
        clinicName: Constant.clinicName,
        scaffoldKey: _scaffoldKey,
        isABDMEnabled: isABDMEnabled,
        onRefresh: (bool value){
          setState(() {
            searchFlag = !searchFlag;
          });
        },
      ),
      body: Column(
        children: [
          if (searchFlag)
            SearchAppointmentWidget(
              searchController: _searchPatientController,
              filteredAppointments: filteredPatientData,
              selectedAppointment: selectedPatient,
              onAppointmentSelected: (Appointments? appointment) {
                setState(() {
                  selectedPatient = appointment;
                  _searchPatientController.text = appointment?.name ?? '';
                });
              },
              onCloseButtonClick:  (bool? value) {
                setState(() {
                  searchFlag = value!;
                });
              },
            ),
          // Patient Details Section

          /*Container(
            color: Colors.white30,
            padding: const EdgeInsets.only(
                left: 12.0, top: 12.0, bottom: 4.0, right: 12.0),
            child: Column(
              children: [
                *//*Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  PatientHistoryScreen(
                                      appointment: appointment,
                                  )),
                        );
                      },
                      child: Row(
                        children: [
                          Text(
                            appointment?.name ?? '',
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,

                            ),
                            overflow: TextOverflow.ellipsis,

                          ),
                          SizedBox(width: 5.0.sp),
                          if((appointment?.gender != null && appointment!.gender!.isNotEmpty) || (appointment?.age != null  && appointment?.age.toString() !="0" ))

                            Text(
                            '(${(appointment?.gender != null && appointment!.gender!.isNotEmpty) ? appointment.gender!.substring(0, 1) : ''}${((appointment?.gender != null && appointment!.gender!.isNotEmpty) && ((appointment.age != null && appointment.age.toString() != '' && appointment.age.toString() != '0'))) ? '/' : ''}${(appointment?.age != null && appointment?.age.toString() != '' && appointment?.age.toString() != '0') ? appointment?.age : ''}${appointment?.ageType == 'Years' ? '' : appointment?.ageType ?? ''})',
                            // '(${appointment.gender?[0]}/${appointment.age!}${appointment.ageType == 'Years' ? '' : appointment.ageType})',
                            style: TextStyle(
                              fontSize: 12.sp,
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
                        if (appointment?.abha_address?.isNotEmpty ?? false)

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
                              height: 30,
                              width: 30,
                            ),
                          ),
                        if (appointment?.teleconsultationTypeId == 1)
                          GestureDetector(
                            onTap: () async {
                              await _fetchGetAppointmentData(
                                  appointment!.appointmentId.toString());

                              if (getAppointmentData != null) {
                                *//**//*showDialog(
                                                                          context: context,
                                                                          builder: (_) => TeleConsultPage(appointmentData: getAppointmentData!,),
                                                                        );*//**//*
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
                              size: 20.sp,
                            ),
                          ),
                      ],
                    ),
                  ],
                ),*//*
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: HeaderWidget(
                    appointment: widget.appointment,
                  ),
                ),
                SizedBox(height: 4.0),
                Column(
                  children: [
                    Row(
                      children: [
                        if (appointment?.mobile?.isNotEmpty ?? false)

                          IconButton(
                            icon: Icon(Icons.phone,
                                color: Colors.black, size: 18),
                            onPressed: () {
                              Utils.dialNumber(appointment!.mobile!);
                            },
                          ),
                        Text(
                          appointment?.mobile ?? '',
                          style: TextStyle(
                            fontSize: 16.0.sp,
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
                                fontSize: 14.sp, color: ArgonColors.black),
                          ),
                        ],
                      ),
                  ],
                )
              ],
            ),
          ),*/
          Padding(
            padding: const EdgeInsets.only(left: 10, right: 10),
            child: HeaderWidget(
              appointment: widget.appointment!,
            ),
          ),
          // Medical Summary Section
          //MedicalSummaryWidget(appointment: widget.appointment,),
          /*Container(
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
                          fontSize: 18.0.sp,
                          color: ArgonColors.primary,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        isSummaryExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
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
                      fontSize: 16.0.sp,
                      color: Colors.grey[800],
                    ),
                  ),
              ],
            ),
          ),*/
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12.0, vertical: 15.0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                localText.visitHistory,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: ArgonColors.black)
              ),
            ),
          ),
          // Now wrap the ListView.builder with an Expanded widget to make it scrollable
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                /*borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(40.0),
                        topRight: Radius.circular(40.0),
                      ),*/
              ),
              child: _isLoading
              // If data is loading, show the buffering indicator
                  ? Center(
                child: CircularProgressIndicator(),
              )
                  : (getPatientAppointments == null || getPatientAppointments!.isEmpty)
              // If no appointments, show "no visit today" message
                  ? Container(
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [

                      SizedBox(height: 80,),
                      NoDataWidget(image: Constant.appointmentNoDataImage,title: localText.noVisitHistoryFound,subtitle: "", ),
                     /* SizedBox(height: 50),
                      Container(
                          width: 250,
                          child: Image.asset(
                              'assets/img/nodata.jpg')),
                      SizedBox(height: 20),
                      Text(
                        localText.noVisitHistoryFound,
                        style: TextStyle(
                            fontSize: 18.sp,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey),
                      ),*/
                    ],
                  ),
                ),
              )
              // If there are appointments, show the list
                  : ListView.builder(
                itemCount: getPatientAppointments.length,
                itemBuilder: (context, index) {
                  final appointment = getPatientAppointments[index];
                  final scheduleDate = appointment.scheduleDate?.trim() ?? '';
                  final consultationType = appointment.consultationType?.trim() ?? '';
                  final icd10Codes = appointment.icd10Codes?.trim() ?? '';
                  final provisionalDiagnosis = appointment.provisionalDiagnosis?.trim() ?? '';
                  final complaintsList = appointment.complaints ?? [];
                  final complaints = complaintsList.isNotEmpty
                      ? complaintsList.map((c) => c.chiefComplaint?.trim() ?? '').where((c) => c.isNotEmpty).join(", ")
                      : '';

                  String displayText = '';

                  // Debugging output
                  print("Appointment $index - Date: $scheduleDate, ICD10: '$icd10Codes', Provisional Diagnosis: '$provisionalDiagnosis', Complaints: '$complaints', Consultation Type: $consultationType");

                  // Corrected condition order
                  if (icd10Codes.isNotEmpty) {
                    displayText = icd10Codes;
                    print("Displaying ICD10: $displayText");
                  } else if (provisionalDiagnosis.isNotEmpty) {
                    displayText = provisionalDiagnosis;
                    print("Displaying Provisional Diagnosis: $displayText");
                  } else if (complaints.isNotEmpty) {
                    displayText = complaints;
                    print("Displaying Complaints: $displayText");
                  } else if (consultationType == 'Data added through EMR' && icd10Codes.isEmpty) {
                    displayText = 'EMR not available';
                    print("Displaying: $displayText");
                  } else if (consultationType == 'Data added through uploading attachments') {
                    displayText = '';
                    print("Displaying Attachment Info: $displayText");
                  } else {
                    displayText = "No details available";
                    print("Displaying Fallback: $displayText");
                  }

                  return GestureDetector(
                    onTap: () {
                      /*if (consultationType == 'Data added through EMR' && icd10Codes.isEmpty) {
                      print("EMR is not available for this appointment.");
                      return;
                    }*/
                      if (displayText == 'EMR not available') {
                        print("Navigation blocked: EMR not available.");
                        return; // Prevent navigation
                      }
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => PatientHistoryDetails(appointment: appointment)),
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
                      padding: const EdgeInsets.all(12.0),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8.0),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 4.0,
                            spreadRadius: 1.0,
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Displaying the schedule date
                          Text(
                            scheduleDate.isNotEmpty ? scheduleDate : "No Date",
                            style:  TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12.0,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(width: 10.0),

                          if (consultationType == 'Data added through uploading attachments')
                            Image.asset(
                              'assets/img/photo_consultationRX.png',
                              width: 40,
                              height: 40,
                            ),

                          Expanded(
                            child: Text(
                              displayText,
                              style: TextStyle(fontSize: 12.0, color: Colors.grey[800]),
                            ),
                          ),

                          if (selectedPatient?.abha_address != null && selectedPatient!.abha_address!.isNotEmpty)
                            Image.asset(
                              'assets/img/abha_logo.jpg',
                              height: 35,
                              width: 35,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),


          )




        ],
      ),

    );
  }
}


