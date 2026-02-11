import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:outpatient_department/screens/appointment/view_analyser_summary.dart';

import '../../Controller/get_patient_appoinment_controller.dart';
import '../../Model/Appointment/GetAppointmentData.dart';
import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/Appointment/getPatientAppointments.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/searchbar.dart';
import '../patient/patient_history_screen.dart';

class ViewConsultation extends StatefulWidget {
  final dynamic appointment;
  const ViewConsultation({super.key,required this.appointment});

  @override
  State<ViewConsultation> createState() => _ViewConsultationState();
}

class _ViewConsultationState extends State<ViewConsultation> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  bool isSummaryExpanded = false;
  bool searchFlag = false;
  final box = GetStorage();
  var index = -1;

  List<String> prescriptionNameList =['(Pandeparazole) [40mg]',
    '(ibuprofen) [40mg]','(acetaminophen) [40mg]', '(Pandeparazole) [30mg]', '(ibuprofen) [40mg]','(acetaminophen) [20mg]',];
  static const Map<String, dynamic> prescription = {
    "instruction": "Paracetamol, Pandeparazole",
    "items": [
      {
        "name": "(Pandeparazole)[ Pandeparazole-40mg ]",
        "no_of_days": "18",
        "frequency": "1",
        "frequency_name": "BDS"
      },
      {
        "name": "(Pandeparazole)[ Pandeparazole-40mg ]",
        "no_of_days": "18",
        "frequency": "2",
        "frequency_name": "BID"
      },
      {
        "name": "(ibuprofen )[ ibuprofen-40mg ]",
        "no_of_days": "18",
        "frequency": "1",
        "frequency_name": "BDS"
      },
      {
        "name": "(acetaminophen )[ acetaminophen -40mg ]",
        "no_of_days": "18",
        "frequency": "1",
        "frequency_name": "BDS"
      },
    ]
  };
  late List<String> recommendationsList = [];
  TextEditingController doctorNotesController = TextEditingController();
  TextEditingController complaintsController = TextEditingController();
  TextEditingController diagnosisController = TextEditingController();
  TextEditingController prescriptionController = TextEditingController();
  TextEditingController adviceController = TextEditingController();
  TextEditingController followupDateController = TextEditingController();
  TextEditingController followupInstructionController = TextEditingController();
  Widget RecommendationsWidget(List<String?> recommendationsList) {
    final TextEditingController _controller = TextEditingController();
    final FocusNode _focusNode = FocusNode();
    void _addRecommendation(String value) {
      if (value.isNotEmpty && !recommendationsList.contains(value)) {
        setState(() {
          recommendationsList.add(value);
          _controller.clear();
        });

      }
    }
    return TextField(
      controller: _controller,
      focusNode: _focusNode,
      decoration: InputDecoration(
        hintText: 'Add or search recommendations',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        suffixIcon: IconButton(
          icon: Icon(Icons.add),
          onPressed: () => _addRecommendation(_controller.text),
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 10.0, horizontal: 12.0), // Add padding here

      ),
      onChanged: (value) {
        _focusNode.requestFocus();
      },
      onTap: () {
        _focusNode.requestFocus();
      },
      onSubmitted: (value) => _addRecommendation(value),
      enableSuggestions: true,
      autocorrect: false,
    );
  }

  bool showABHA =false;
  bool isLoading=true;

  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  List<GetAppointment> getPatientAppointments = [];

  void _showVitalsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final vitalSets = getAppointmentData?.helpers?.vitals;

        // Define a static vitals list
        final List<Map<String, String>> staticVitals = [
          {'shortCode': 'BP', 'name': 'Blood Pressure', 'value': '120/80 mmHg'},
          {'shortCode': 'HR', 'name': 'Heart Rate', 'value': '72 bpm'},
          {'shortCode': 'TEMP', 'name': 'Temperature', 'value': '98.6°F'},
          {'shortCode': 'SPO2', 'name': 'Oxygen Saturation', 'value': '98%'},
        ];

        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text('Vitals'),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: vitalSets != null && vitalSets.isNotEmpty
                  ? vitalSets.map((vitalSet) {
                final createdAt = vitalSet.createdAt ?? 'Unknown Date';
                final vitals = vitalSet.vitals ?? [];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                      child: Text(
                        'Recorded At: $createdAt',
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                    ...vitals.map((vital) {
                      final name = vital.vitalName ?? 'Unknown Vital';
                      final shortCode = vital.vitalShortCode ?? '';
                      final fields = vital.fields ?? [];

                      final valueString = fields.map((field) {
                        final value = field.value ?? 'No Value';
                        final unit = field.fieldUnit?.isNotEmpty == true
                            ? ' ${field.fieldUnit}'
                            : '';
                        final separator = field.separator != null &&
                            field.separator != 'No Separator'
                            ? ' ${field.separator} '
                            : '';
                        return '$value$unit$separator';
                      }).join().trim();

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 1,
                              child: Text(
                                '$shortCode :',
                                style: const TextStyle(
                                    fontSize: 14, color: Colors.black87),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                valueString,
                                style: const TextStyle(
                                    fontSize: 14, color: Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                );
              }).toList()
                  : staticVitals.map((vital) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 1,
                        child: Text(
                          '${vital['shortCode']} :',
                          style: const TextStyle(
                              fontSize: 14, color: Colors.black87),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          vital['value']!,
                          style: const TextStyle(
                              fontSize: 14, color: Colors.black87),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Close',
                style: TextStyle(
                  color: ArgonColors.primary,
                  fontSize: 15.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _fetchGetAppointmentData();
  }

  AppointmentData? getAppointmentData;

  Future<void> _fetchGetAppointmentData() async {
    isLoading=true;
    if (await Utils.isConnected()) {
      Utils.onLoading(context);
      try{
        final controller = GetPatientAppointmentsController();
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
        SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;
        String appointmentId = widget.appointment?.appointmentId?.toString() ?? "";

        final response = await controller.getAppointmentData(appointmentId, token);
        print('  ➤ Appointment ID: $appointmentId');
        print('GetAppointmentData: ${response?.data}');

        if (response != null && response.statusCode == 200) {
          print('  ➤ Response Data: ${response?.data}');
          final result = GetAppointmentData.fromJson(response.data);
          setState(() {
            getAppointmentData = result.sData?.appointmentData;
          });
        }
      }
      catch(e){}
      finally{
        Navigator.pop(context);

        setState(() {
          isLoading = false;
        });
      }

    }
    else {
      Utils.showToastMessage(Constant.internetConMsg);
    }

  }


  @override
  Widget build(BuildContext context) {
    num appointmentId = widget.appointment.appointmentId ?? 0;
    final appointment = widget.appointment;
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
          padding: const EdgeInsets.all(0.0),
          child:
              Column(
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
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // Patient Details Section
                        Container(
                          color: Colors.white30,
                          padding: const EdgeInsets.only(
                              left: 0.0, top: 12.0, bottom: 4.0, right: 12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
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
                                            fontSize: 14.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        SizedBox(width: 5.0.sp),
                                        Text(
                                          '(${(appointment?.gender != null && appointment!.gender!.isNotEmpty) ? '${appointment?.gender?.substring(0, 1)}' : ''}${((appointment?.gender != null && appointment!.gender!.isNotEmpty) && ((appointment?.age != null && appointment!.age.toString() != '' && appointment.age.toString() != '0'))) ? '/' : ''}${(appointment?.age != null && appointment!.age.toString() != '' && appointment.age.toString() != '0') ? appointment?.age : ''}${appointment?.ageType == 'Years' ? '' : appointment?.ageType ?? ''})',
                                          // '(${appointment.gender?[0]}/${appointment.age!}${appointment.ageType == 'Years' ? '' : appointment.ageType})',
                                          style: TextStyle(
                                            fontSize: 10,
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
                                      if(appointment?.abha_address!=null &&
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
                                            height: 30,
                                            width: 30,
                                          ),
                                        ),
                                      if (appointment.teleconsultationTypeId == 1)
                                        Icon(
                                          Icons.videocam,
                                          color: Color(0xFF333333),
                                          size: 20.sp,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 4.0),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Row(
                                    // crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      if (appointment.mobile != null &&
                                          appointment.mobile!.isNotEmpty)
                                        IconButton(
                                          icon: Icon(Icons.phone,
                                              color: Colors.black, size: 18),
                                          onPressed: () {
                                            Utils.dialNumber(appointment!.mobile!);
                                          },
                                        ),
                                      Text(
                                        appointment.mobile ?? '',
                                        style: TextStyle(
                                          fontSize: 14.0,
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
                                              fontSize: 12, color: ArgonColors.black),
                                        ),
                                      ],
                                    ),
                                ],
                              )
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              'Analyzed Notes Summary',
                              style: TextStyle(
                                color: ArgonColors.primary,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            GestureDetector(
                              onTap: (){
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ViewAnalyzedNotesSummary(
                                          appointmentId: widget.appointment?.appointmentId?.toString()??'',listRecording: [],
                                        ),
                                  ),
                                );
                              },
                              child:
                              Icon(
                                Icons.play_arrow_rounded,
                                color: ArgonColors.primary,
                                size: 25.sp,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Complaints',
                              style: TextStyle(
                                color: ArgonColors.primary,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Spacer(),
                            ElevatedButton(
                              onPressed: () {
                                _showVitalsDialog(context);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor:  ArgonColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                minimumSize:
                                Size(30, 30), // Width: 100, Height: 50
                              ),
                              child: const Text(
                                'Vitals',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 13),
                              ),
                            ),
                          ],
                        ),
                        Container(
                          width: double.infinity,
                          height: 120.sp,
                          child: Card(
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: getAppointmentData?.helpers?.complaints != null &&
                                  getAppointmentData!.helpers!.complaints!.isNotEmpty
                                  ? Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: getAppointmentData!.helpers!.complaints!
                                    .map((complaint) => Padding(
                                  padding: const EdgeInsets.only(bottom: 4.0),
                                  child: Text(
                                    complaint.text ?? (isLoading?'':"Cold,fever"),
                                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                                  ),
                                ))
                                    .toList(),
                              )
                                  :  Text(
                                (isLoading?'':"Cold,fever"),
                                style: TextStyle(fontSize: 14, color: Colors.black54),
                              ),
                            ),
                          ),
                        ),

                        SizedBox(
                          height: 8,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              'Diagnosis',
                              style: TextStyle(
                                color: ArgonColors.primary,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          width: double.infinity,
                          child: Card(
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    getAppointmentData?.helpers?.diagnosis?.provisionalDiagnosis ?? (isLoading?'':"Blood test,x ray"),
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: Colors.black87,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ...(getAppointmentData?.helpers?.diagnosis?.icd10Codes != null &&
                                      getAppointmentData!.helpers!.diagnosis!.icd10Codes!.isNotEmpty
                                      ? getAppointmentData!.helpers!.diagnosis!.icd10Codes!.map((item) {
                                    final code = item.code ?? 'Unknown Code';
                                    final description = item.text ?? 'No Description';
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 4.0),
                                      child: Text.rich(
                                        TextSpan(
                                          children: [
                                            TextSpan(
                                              text: '$code',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold, // Bold for the code
                                                fontSize: 12,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            const TextSpan(
                                              text: ': ',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.black87,
                                              ),
                                            ),
                                            TextSpan(
                                              text: description,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),

                                    );
                                  }).toList()
                                      : [
                                    Text((isLoading?'':'''KD11 : Fever of newborn
                    R50.- : Fever of other and unknown origin
                    R50.9 : Fever, unspecified''')
                                      ,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    )

                                  ]),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 8,
                        ),
                        Text(
                          'Prescription',
                          style: TextStyle(
                            color: ArgonColors.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          child: Card(
                            color: Colors.white,
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child:  SingleChildScrollView(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [

                                    ...?getAppointmentData?.helpers?.prescription?.items?.map((item) {
                                      index = index+1;
                                      final details = [
                                        /*item.name*/prescriptionNameList[index],
                                        item.frequency != null && item.frequency!.isNotEmpty
                                            ? 'Frequency: ${item.frequency}'
                                            : null,
                                        item.noOfDays != null && item.noOfDays!.isNotEmpty
                                            ? 'Days: ${item.noOfDays}'
                                            : null,
                                        item.dosage != null && item.dosage!.isNotEmpty
                                            ? 'Dosage: ${item.dosage}'
                                            : null,
                                        item.strength != null && item.strength!.isNotEmpty
                                            ? 'Strength: ${item.strength}'
                                            : null,
                                        item.formulationName != null && item.formulationName!.isNotEmpty
                                            ? 'Formulation: ${item.formulationName}'
                                            : null,
                                      ].where((text) => text != null && text.trim().isNotEmpty).join(', ');

                                      return details.isNotEmpty
                                          ? Padding(
                                        padding: const EdgeInsets.only(top: 8.0),
                                        child: Text(
                                          details,
                                          style: const TextStyle(fontSize: 12, color: Colors.black),
                                        ),
                                      )
                                          : Container(); // Skip empty entries
                                    }).toList(),

                                    // Display prescription instruction if available
                                    if (getAppointmentData?.helpers?.prescription?.instruction != null &&
                                        getAppointmentData!.helpers!.prescription!.instruction!.isNotEmpty)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 8.0),
                                        child: Text(
                                          'Instructions: ${getAppointmentData!.helpers!.prescription!.instruction}',
                                          style: const TextStyle(fontSize: 12, color: Colors.black),
                                        ),
                                      ),

                                    // Show message if no prescriptions are available
                                    if (getAppointmentData?.helpers?.prescription?.items == null ||
                                        getAppointmentData!.helpers!.prescription!.items!.isEmpty)
                                      const Text(
                                        "No prescriptions available",
                                        style: TextStyle(fontSize: 12, color: Colors.black54),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 12),
                        const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Doctor\'s Pad',
                              style: TextStyle(
                                color: ArgonColors.primary,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            /*SizedBox(width: 16),*/
                          ],
                        ),
                        Container(
                          width: double.infinity,
                          child: Card(
                            color: Colors.white,
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Recommendations',
                                    style: TextStyle(
                                      color: ArgonColors.primary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 10),

                                  // Display only recommendations with non-empty reasons
                                  (getAppointmentData?.helpers?.recommendations != null &&
                                      getAppointmentData!.helpers!.recommendations!
                                          .where((recommendation) =>
                                      recommendation.reason != null && recommendation.reason!.isNotEmpty)
                                          .isNotEmpty)
                                      ? Column(
                                    children: getAppointmentData!.helpers!.recommendations!
                                        .where((recommendation) =>
                                    recommendation.reason != null && recommendation.reason!.isNotEmpty)
                                        .map((recommendation) {
                                      return Container(
                                        margin: EdgeInsets.only(bottom: 8.0),
                                        padding: EdgeInsets.all(8.0),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[200],
                                          border: Border.all(color: Colors.grey),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          recommendation.reason!,
                                          style: TextStyle(fontSize: 12.sp, color: Colors.black87),
                                        ),
                                      );
                                    }).toList(),
                                  )
                                      : Text(
                                    'No recommendations available.',
                                    style: TextStyle(fontSize: 12.sp, color: Colors.black),
                                  ),

                                  SizedBox(height: 10),

                                  Text(
                                    'Follow-Up',
                                    style: TextStyle(
                                      color: ArgonColors.primary,
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 10),

                                  // Safe handling of follow-up data
                                  (getAppointmentData?.helpers?.followup != null &&
                                      getAppointmentData!.helpers!.followup!.date != null)
                                      ? Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${getAppointmentData!.helpers!.followup!.date}',
                                        style: TextStyle(fontSize: 12.sp, color: Colors.black),
                                      ),
                                      SizedBox(height: 5),
                                      Text(
                                        'Instruction: ${getAppointmentData!.helpers!.followup!.instruction?? "No instruction available."}',
                                        style: TextStyle(fontSize: 12.sp, color: Colors.black),
                                      ),
                                    ],
                                  )
                                      : Text(
                                    'No follow-up details available.',
                                    style: TextStyle(fontSize: 12.sp, color: Colors.black),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),




                        SizedBox(
                          height: 8,
                        ),
                        Text(
                          'Doctor Note',
                          style: TextStyle(
                            color: ArgonColors.primary,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          width: double.infinity,
                          child: Card(
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                getAppointmentData?.helpers?.doctorNotes?.isNotEmpty == true
                                    ? getAppointmentData!.helpers!.doctorNotes!
                                    : 'No advice available',
                                style:  TextStyle(fontSize: 12.sp, color: Colors.black87),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )



        ),
      ),

    );
  }
}
