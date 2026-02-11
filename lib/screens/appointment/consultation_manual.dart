/*
import 'dart:convert';
import 'dart:io';
import 'dart:ui';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:outpatient_department/Controller/consultation_manual_controller.dart';
import 'package:outpatient_department/Model/Appointment/GetAppointments.dart';
import 'package:outpatient_department/Model/ConsultationManual/GetIcdCode.dart';
import 'package:outpatient_department/Model/ConsultationManual/GetVitals.dart';
import 'package:outpatient_department/constants/Constant.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/screens/appointment/consultation_photo.dart';
import 'package:outpatient_department/screens/appointment/consultation_voice.dart';
import 'package:outpatient_department/screens/home/home.dart';
import 'package:outpatient_department/screens/patient/patient_history_screen.dart';
import 'package:outpatient_department/widgets/app_bar.dart';
import 'package:outpatient_department/widgets/drawer.dart';
import '../../Controller/get_patient_appoinment_controller.dart';
import '../../Model/Appointment/GetAppointmentData.dart';
import '../../Model/Appointment/VoiceAnalyserClass.dart';
import '../../Model/ConsultationManual/GetPrescriptionsMedicine.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/TeleConsultPopup.dart';
import '../../widgets/searchbar.dart';
import 'AnalyzedNotesSummary.dart';

class ManualConsultationScreen extends StatefulWidget {
  final Appointments appointment;
  final VoiceAnalyserClass? tokenResponse;
  final String? currentFilePath;
  final String? analysedTime;
  final String? audioLength;

  const ManualConsultationScreen(
      {super.key,
        required this.appointment,
        this.tokenResponse,
        this.currentFilePath,
        required this.analysedTime,
        required this.audioLength});

  @override
  State<ManualConsultationScreen> createState() =>
      _ManualConsultationScreenState();
}

class _ManualConsultationScreenState extends State<ManualConsultationScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  String _userInputText = '';
  bool isSummaryExpanded = false;
  final box = GetStorage();
  bool isSelected = false;
  List<Map<String, String>> filteredData = [];
  List<Map<String, String>> _selectedMedicines = [];
  TextEditingController doctorNotesController = TextEditingController();
  TextEditingController complaintsController = TextEditingController();
  TextEditingController diagnosisController = TextEditingController();
  TextEditingController followupDateController = TextEditingController();
  TextEditingController followupInstructionController = TextEditingController();
  late List<String?> recommendationsList = [];
  AppointmentData? getAppointmentData;
  Future<void> _selectDate(BuildContext context) async {
    DateTime currentDate = DateTime.now();
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: currentDate,
      lastDate: DateTime(2101),
    );

    if (pickedDate != null) {
      setState(() {
        followupDateController.text = _formatDate(pickedDate);
      });
    }
  }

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

  String _formatDate(DateTime date) {
    return "${date.day}-${date.month}-${date.year}";
  }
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

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black12.withOpacity(0.04),
            blurRadius: 6,
            offset: Offset(0, 2),
          )
        ],
      ),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focusNode,
              decoration: InputDecoration(

                hintText: 'Add or search recommendations',
                hintStyle: TextStyle(fontSize: 14,color: Colors.grey),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
              onSubmitted: (value) => _addRecommendation(value),
              enableSuggestions: true,
              autocorrect: false,
            ),
          ),

          // ADD Button
          IconButton(
            icon: Icon(Icons.add, color: Color(0xFF4A90E2)),
            onPressed: () => _addRecommendation(_controller.text),
          ),
        ],
      ),
    );
  }

  */
/* Widget RecommendationsWidget(List<String?> recommendationsList) {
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

    void _removeRecommendation(int index) {
      recommendationsList.removeAt(index);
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
        contentPadding: EdgeInsets.symmetric(
            vertical: 10.0, horizontal: 12.0), // Add padding here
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
*//*

  String _searchQuery = '';
  SDatas? _vitalsData;
  bool showABHA = false;
  Map<String, dynamic> vitalsData = {};

  Future<void> _fetchVitals() async {
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
    SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;
    final String appointmentId =
        widget.appointment.appointmentId?.toString() ?? '';

    if (appointmentId.isEmpty) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      final response = await _controller.getVitals(appointmentId, token);
      if (response != null) {
        print("Response Data: ${response.data}");
        if (response.statusCode == 200) {
          final jsonResponse = response.data;
          if (jsonResponse != null && jsonResponse['sData'] != null) {
            var sData = jsonResponse['sData'];
            if (sData['vital_data'] != null) {
              List<dynamic> vitalData = sData['vital_data'];
              _showVitalsDialog(
                context,
                vitalData,
                    (updatedVitals) {
                  setState(() {
                    vitals = List<Map<String, dynamic>>.from(updatedVitals);
                  });
                },
                tempController: tempController,
                hrController: hrController,
                bpController1: bpController1,
                bpController2: bpController2,
                bmiController: bmiController,
                rrController: rrController,
                htController: htController,
                wtController: wtController,
                rbsController: rbsController,
              );
            }
            setState(() {
              _isLoading = false;
            });

            print("Vitals successfully fetched.");
          } else {
            setState(() {
              _isLoading = false;
            });
          }
        } else {
          setState(() {
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print("Error during API call: $e");
    }
  }

  List<Map<String, dynamic>> vitals = [];
  // void _showVitalsDialog(BuildContext context, List<dynamic> vitalData) {
  //   TextEditingController tempController = TextEditingController();
  //   TextEditingController hrController = TextEditingController();
  //   TextEditingController bmiController = TextEditingController();
  //   TextEditingController rrController = TextEditingController();
  //   TextEditingController bpController1 = TextEditingController();
  //   TextEditingController bpController2 = TextEditingController();
  //   TextEditingController htController = TextEditingController();
  //   TextEditingController wtController = TextEditingController();
  //   TextEditingController rbsController = TextEditingController();
  //
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return Dialog(
  //         shape: RoundedRectangleBorder(
  //           borderRadius: BorderRadius.circular(8),
  //         ),
  //         backgroundColor: Colors.white,
  //         child: Padding(
  //           padding: const EdgeInsets.all(16.0),
  //           child: Column(
  //             mainAxisSize: MainAxisSize.min,
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 'Vitals',
  //                 style: TextStyle(
  //                   fontSize: 18,
  //                   fontWeight: FontWeight.bold,
  //                 ),
  //               ),
  //               SizedBox(height: 8),
  //               Divider(),
  //               SizedBox(height: 8),
  //               Expanded(
  //                 child: GridView.builder(
  //                   shrinkWrap: true,
  //                   gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
  //                     crossAxisCount: 2, // Adjust the number of columns
  //                     crossAxisSpacing: 0, // Reduce horizontal spacing
  //                     mainAxisSpacing: 0, // Reduce vertical spacing
  //                   ),
  //                   itemCount: vitalData.length,
  //                   itemBuilder: (context, index) {
  //                     var vital = vitalData[index];
  //                     String vitalShortCode = vital['vital_short_code'];
  //                     List<dynamic> fields = vital['fields'] ?? [];
  //
  //                     // For BP, keep the same design
  //                     if (vitalShortCode == 'BP') {
  //                       return Row(
  //                         children: [
  //                           Text(
  //                             '$vitalShortCode:',
  //                             style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
  //                           ),
  //                           SizedBox(width: 8),
  //                           Container(
  //                             width: 50,
  //                             child: TextField(
  //                               controller: bpController1,
  //                               decoration: InputDecoration(
  //                                 enabledBorder: UnderlineInputBorder(
  //                                   borderSide: BorderSide(color: Colors.black),
  //                                 ),
  //                                 focusedBorder: UnderlineInputBorder(
  //                                   borderSide: BorderSide(color: Colors.black),
  //                                 ),
  //                               ),
  //                               keyboardType: TextInputType.number,
  //                               style: TextStyle(fontSize: 14),
  //                             ),
  //                           ),
  //                           if (fields.isNotEmpty)
  //                             Text(
  //                               '${fields[0]['field_unit'] ?? ''}',
  //                               style: TextStyle(fontSize: 14),
  //                             ),
  //                           // Separator from API response
  //                           Text(
  //                             ' ${fields[0]['separator']} ',
  //                             style: TextStyle(fontSize: 14),
  //                           ),
  //                           Container(
  //                             width: 50,
  //                             child: TextField(
  //                               controller: bpController2,
  //                               decoration: InputDecoration(
  //                                 enabledBorder: UnderlineInputBorder(
  //                                   borderSide: BorderSide(color: Colors.black),
  //                                 ),
  //                                 focusedBorder: UnderlineInputBorder(
  //                                   borderSide: BorderSide(color: Colors.black),
  //                                 ),
  //                               ),
  //                               keyboardType: TextInputType.number,
  //                               style: TextStyle(fontSize: 14),
  //                             ),
  //                           ),
  //                           SizedBox(width: 8),
  //                           if (fields.isNotEmpty)
  //                             Text(
  //                               '${fields[0]['field_unit'] ?? ''}',
  //                               style: TextStyle(fontSize: 14),
  //                             ),
  //                         ],
  //                       );
  //                     }
  //
  //                     // For other vitals, use a simpler design
  //                     return Row(
  //                       children: [
  //                         Text(
  //                           '$vitalShortCode:',
  //                           style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
  //                         ),
  //                         SizedBox(width: 8),
  //                         Container(
  //                           width: 50,
  //                           child: TextField(
  //                             controller: vitalShortCode == 'Temp' ? tempController
  //                                 : vitalShortCode == 'HR' ? hrController
  //                                 : vitalShortCode == 'BMI' ? bmiController
  //                                 : vitalShortCode == 'RR' ? rrController
  //                                 : vitalShortCode == 'Ht' ? htController
  //                                 : vitalShortCode == 'Wt' ? wtController
  //                                 : vitalShortCode == 'RBS' ? rbsController
  //                                 : TextEditingController(),
  //                             decoration: InputDecoration(
  //                               enabledBorder: UnderlineInputBorder(
  //                                 borderSide: BorderSide(color: Colors.black),
  //                               ),
  //                               focusedBorder: UnderlineInputBorder(
  //                                 borderSide: BorderSide(color: Colors.black),
  //                               ),
  //                             ),
  //                             keyboardType: TextInputType.number,
  //                             style: TextStyle(fontSize: 14),
  //                           ),
  //                         ),
  //                         SizedBox(width: 8),
  //                         if (fields.isNotEmpty)
  //                           Text(
  //                             '${fields[0]['field_unit'] ?? ''}',
  //                             style: TextStyle(fontSize: 14),
  //                           ),
  //                         if (fields.isEmpty)
  //                           SizedBox(width: 40),
  //                       ],
  //                     );
  //                   },
  //                 ),
  //               ),
  //               SizedBox(height: 20),
  //               Align(
  //                 alignment: Alignment.center,
  //                 child: ElevatedButton(
  //                   onPressed: () {
  //                     List vitals = [];
  //                     for (var vital in vitalData) {
  //                       String vitalShortCode = vital['vital_short_code'] ?? '';
  //                       String vitalName = vital['sVitalName'] ?? '';
  //                       String vitalId = vital['iVitalID'] ?? '';
  //                       List<dynamic> fields = [];
  //                       if (vital['fields'] != null) {
  //                         for (var field in vital['fields']) {
  //                           String fieldId = field['field_id'] ?? '';
  //                           String fieldUnit = field['field_unit'] ?? '';
  //                           String separator = field['separator'] ?? '';
  //                           String value = '';
  //                           switch (vitalShortCode) {
  //                             case 'Temp':
  //                               value = tempController.text;
  //                               break;
  //                             case 'HR':
  //                               value = hrController.text;
  //                               break;
  //                             case 'BMI':
  //                               value = bmiController.text;
  //                               break;
  //                             case 'RR':
  //                               value = rrController.text;
  //                               break;
  //                             case 'BP':
  //                               if (fieldId == "14") {
  //                                 value = bpController1.text; // Systolic BP
  //                               } else if (fieldId == "15") {
  //                                 value = bpController2.text; // Diastolic BP
  //                               }
  //                               break;
  //                             case 'Ht':
  //                               value = htController.text;
  //                               break;
  //                             case 'Wt':
  //                               value = wtController.text;
  //                               break;
  //                             case 'RBS':
  //                               value = rbsController.text;
  //                               break;
  //                             default:
  //                               value = '';
  //                           }
  //                           fields.add({
  //                             "id": '',
  //                             "field_id": fieldId,
  //                             "field_unit": fieldUnit,
  //                             "separator": separator,
  //                             "value": value,
  //                           });
  //                         }
  //                       }
  //                       if (fields.isNotEmpty) {
  //                         vitals.add({
  //                           "vital_name": vitalName,
  //                           "vital_short_code": vitalShortCode,
  //                           "vital_id": vitalId,
  //                           "fields": fields,
  //                         });
  //                       }
  //                     }
  //                     Navigator.pop(context);
  //                   },
  //                   style: ElevatedButton.styleFrom(
  //                     backgroundColor: Colors.blue,
  //                     shape: RoundedRectangleBorder(
  //                       borderRadius: BorderRadius.circular(8),
  //                     ),
  //                   ),
  //                   child: Text(
  //                     'Save',
  //                     style: TextStyle(color: Colors.white, fontSize: 14),
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  void _calculateBMI(TextEditingController ht, TextEditingController wt,
      TextEditingController bmi) {
    final heightText = ht.text.trim();
    final weightText = wt.text.trim();

    double? heightCm = double.tryParse(heightText);
    double? weightKg = double.tryParse(weightText);

    if (heightCm != null && weightKg != null && heightCm > 0) {
      double heightM = heightCm / 100;
      double bmiValue = weightKg / (heightM * heightM);
      bmi.text = bmiValue.toStringAsFixed(1); // ✅ Set to controller
    } else {
      bmi.text = '';
    }
  }

  void _showVitalsDialog(
      BuildContext context,
      List<dynamic> vitalData,
      Function(List<dynamic>) onVitalsSaved, {
        required TextEditingController tempController,
        required TextEditingController bpController1,
        required TextEditingController bpController2,
        required TextEditingController hrController,
        required TextEditingController bmiController,
        required TextEditingController rrController,
        required TextEditingController htController,
        required TextEditingController wtController,
        required TextEditingController rbsController,
      }) {
    showDialog(
      context: context,
      builder: (context) {
        final localText = AppLocalizations.of(context)!;

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            padding: EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localText.vitals,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Divider(height: 1),
                  SizedBox(height: 12),
                  ...vitalData.map((vital) {
                    String code = vital['vital_short_code'];
                    List fields = vital['fields'] ?? [];

                    if (code == 'BP') {
                      return _bpSection(fields, bpController1, bpController2);
                    }

                    return _singleVitalSection(
                      code: code,
                      fields: fields,
                      tempController: tempController,
                      hrController: hrController,
                      bmiController: bmiController,
                      rrController: rrController,
                      htController: htController,
                      wtController: wtController,
                      rbsController: rbsController,
                    );
                  }).toList(),
                  SizedBox(height: 20),
                  Center(
                    child: ElevatedButton(
                      onPressed: () {
                        List vitals = [];

                        for (var vital in vitalData) {
                          String code = vital['vital_short_code'] ?? '';
                          String name = vital['sVitalName'] ?? '';
                          String id = vital['iVitalID'] ?? '';
                          List<dynamic> fields = [];

                          for (var f in vital['fields']) {
                            String fieldId = f['field_id'] ?? '';
                            String value = _getVitalValue(
                                code,
                                fieldId,
                                tempController,
                                hrController,
                                bmiController,
                                rrController,
                                htController,
                                wtController,
                                rbsController,
                                bpController1,
                                bpController2);

                            fields.add({
                              "field_id": fieldId,
                              "value": value,
                              "field_unit": f['field_unit'] ?? "",
                              "separator": f['separator'] ?? "",
                            });
                          }

                          vitals.add({
                            "vital_name": name,
                            "vital_short_code": code,
                            "vital_id": id,
                            "fields": fields,
                          });
                        }

                        onVitalsSaved(vitals);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ArgonColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding:
                        EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                      ),
                      child:
                      Text("Save", style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  String _getVitalValue(
      String code,
      String fieldId,
      TextEditingController tempController,
      TextEditingController hrController,
      TextEditingController bmiController,
      TextEditingController rrController,
      TextEditingController htController,
      TextEditingController wtController,
      TextEditingController rbsController,
      TextEditingController bpController1,
      TextEditingController bpController2,
      ) {
    switch (code) {
      case "TEMPERATURE":
        return tempController.text.trim().isEmpty
            ? "--"
            : tempController.text.trim();

      case "HEART_RATE":
        return hrController.text.trim().isEmpty
            ? "--"
            : hrController.text.trim();

      case "BMI":
        return bmiController.text.trim().isEmpty
            ? "--"
            : bmiController.text.trim();

      case "RR":
        return rrController.text.trim().isEmpty
            ? "--"
            : rrController.text.trim();

      case "HEIGHT":
        return htController.text.trim().isEmpty
            ? "--"
            : htController.text.trim();

      case "WEIGHT":
        return wtController.text.trim().isEmpty
            ? "--"
            : wtController.text.trim();

      case "RBS":
        return rbsController.text.trim().isEmpty
            ? "--"
            : rbsController.text.trim();

      case "BP":
        final systolic = bpController1.text.trim();
        final diastolic = bpController2.text.trim();

        if (systolic.isEmpty || diastolic.isEmpty) return "--";
        return "$systolic/$diastolic";

      default:
        return "--";
    }
  }

  Widget _bpSection(
      List fields, TextEditingController c1, TextEditingController c2) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text("BP:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          SizedBox(width: 12),
          _vitalBox(c1),
          SizedBox(width: 8),
          Text("${fields[0]['field_unit']}"),
          Text("  ${fields[0]['separator']}  "),
          _vitalBox(c2),
          SizedBox(width: 8),
          Text("${fields[0]['field_unit']}"),
        ],
      ),
    );
  }

  Widget _singleVitalSection({
    required String code,
    required List fields,
    required TextEditingController tempController,
    required TextEditingController hrController,
    required TextEditingController bmiController,
    required TextEditingController rrController,
    required TextEditingController htController,
    required TextEditingController wtController,
    required TextEditingController rbsController,
  }) {
    TextEditingController controller = {
      'Temp': tempController,
      'HR': hrController,
      'BMI': bmiController,
      'RR': rrController,
      'Ht': htController,
      'Wt': wtController,
      'RBS': rbsController,
    }[code] ??
        TextEditingController();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          /// LABEL
          SizedBox(
            width: 70, // fixed width keeps layout aligned
            child: Text(
              "$code:",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),

          SizedBox(width: 8),

          /// INPUT BOX
          SizedBox(
            width: 85,
            child: _vitalBox(controller),
          ),

          SizedBox(width: 12),

          /// UNIT LABEL
          Text(
            fields[0]['field_unit'] ?? "",
            style: TextStyle(fontSize: 15, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _vitalBox(TextEditingController controller) {
    return Container(
      width: 50,
      height: 40,
      padding: EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        border: Border.all(color: ArgonColors.primary),
        borderRadius: BorderRadius.circular(10),
      ),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(border: InputBorder.none),
      ),
    );
  }

  Widget _vitalField(TextEditingController controller) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.black12),
        ),
        child: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            border: InputBorder.none,
          ),
        ),
      ),
    );
  }

  Future<void> saveConsultationDetails(
      String appointmentId,
      String token,
      String userInputText,
      List<Map<String, dynamic>> vitals,
      List<Map<String, String>> icd10Codes,
      List<Map<String, String>> selectedMedicines,
      BuildContext context,
      ) async {
    bool isLoding = false;
    try {
      Utils.onLoading(context);
      List<Map<String, dynamic>> formattedRecommendations = [];
      if (recommendationsList != null) {
        formattedRecommendations =
            recommendationsList.asMap().entries.map((entry) {
              int index = entry.key;
              String recommendation = entry.value!;
              return {
                // "id":"",
                "service_name": recommendation,
                "service_id": recommendation,
                "reason": ""
              };
            }).toList();
      }
      final Map<String, dynamic> requestData = {
        "diagnosis": {
          "provisional_diagnosis": diagnosisController.text,
          "icd10_codes": icd10Codes,
        },
        "recommendations": formattedRecommendations,
        "followup": {
          "date": followupDateController.text,
          "instruction": followupInstructionController.text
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
            "text": complaintsController.text,
            "id": complaintsController.text,
            "days": ""
          }
        ],
        "vitals": [
          {
            "created_at": "",
            "set_id": "",
            "vitals": vitals,
          }
        ],
        "prescription": {
          "instruction": _userInputText, // User input text
          "items": _selectedMedicines.map((medicine) {
            return {
              "drug_id":
              medicine['drug_id']?.toString() ?? "", // Ensure it's not null
              "strength": medicine['strength'] ?? "",
              "roa": medicine['roa'] ?? "",
              "dosage": medicine['dosage'] ?? "",
              "frequency": medicine['frequency'] ?? "",
              "no_of_days": medicine['days'] ?? "",
              "start_date": medicine['start_date'] ?? "",
              "end_date": medicine['end_date'] ?? "",
              "formulation": medicine['formulation'] ?? "",
              "quantity": medicine['quantity'] ?? ""
            };
          }).toList()
        },
        "observations": [],
        "attachments": [],
        "covid19": [],
        "vaccination": {},
        "history": "",
        "doctor_notes": doctorNotesController.text,
        "treatment": '',
        "is_data_generated_from_analyzed_notes": ""
      };

      requestData.forEach((key, value) {
        print("$key: $value");
      });

      print("Selected Medicines: $selectedMedicines");
      print("Request Data save: ${jsonEncode(requestData)}");
      var voice = jsonEncode(requestData);
      final response = await _controller.saveManualConsultationDetails(
          appointmentId, requestData, token);

      if (response != null && response.statusCode == 200) {
        print("Consultation details saved successfully");
        String successMessage = response.data['sMessage'] ?? "";
        isLoding = true;
        Navigator.pop(context);
        _showSuccessDialog(context, successMessage);
        _resetFormData();
      } else {
        print("Failed to save consultation details");
      }
    } catch (e) {
      print("Error while saving consultation details: $e");
    } finally {
      if (isLoding = false) {
        Navigator.pop(context);
      }
    }
  }

  void _resetFormData() {
    setState(() {
      _userInputText = "";
      vitals = [];
      selectedItems.clear();
      _selectedMedicines.clear();
      diagnosisController.clear();
      complaintsController.clear();
      doctorNotesController.clear();
      recommendationsList = [];
      followupDateController.clear();
      followupInstructionController.clear();
    });
  }

  void _showSuccessDialog(BuildContext context, String message) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check_circle_rounded, color: ArgonColors.primary, size: 50),
                SizedBox(height: 12),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (_) => HomeScreen()),
                          (route) => false,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ArgonColors.primary,
                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text("OK", style: TextStyle(color: Colors.white)),
                )
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleSaveDetails() async {
    final String appointmentId =
        widget.appointment.appointmentId?.toString() ?? '';
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
    SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;
    List<Map<String, String>> icd10Codes = selectedItems.map((item) {
      return {
        "code": item['code'] ?? '',
        "description": item['description'] ?? '',
        "text": "${item['code']}: ${item['description']}",
      };
    }).toList();

    try {
      await saveConsultationDetails(
        appointmentId,
        token,
        _userInputText,
        vitals,
        icd10Codes,
        _selectedMedicines,
        context,
      );

      setState(() {
        _isLoading = false; // Stop loader before showing dialog
      });
    } catch (e) {
      print("Error: $e");
      setState(() {
        _isLoading = false; // Stop loader on error
      });
    }
  }

  List<Prescriptions> _prescriptions = [];
  Future<void> fetchPrescriptions(String? keyword) async {
    final input = {"keyword": keyword};
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
    SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;

    try {
      final response = await _controller.getPrescriptionsMedicine(input, token);

      if (response != null && response.statusCode == 200) {
        final data = GetPrescriptionsMedicine.fromJson(response.data);
        print("Response data: ${response.data}");

        setState(() {
          _prescriptions = data.sData?.prescriptions ?? [];
          _isLoading = false;
          for (var prescription in _prescriptions) {
            print("Prescription: ${prescription.toJson()}");
          }
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      print("Error: $e");
    }
  }

  void _showMedicineDialog(Prescriptions medicine) {
    final TextEditingController frequencyController = TextEditingController();
    final TextEditingController daysController = TextEditingController();
    final TextEditingController doseController = TextEditingController();
    final TextEditingController instructionsController =
    TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          child: Container(
            padding: EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 12,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // -------- TITLE --------
                  Row(
                    children: [
                      Icon(Icons.medication_rounded,
                          size: 26, color: ArgonColors.primary),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Add Details for ${medicine.genericName}',
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 18),

                  // --------- INPUT CARDS ---------
                  _inputBlock(
                    label: "Frequency",
                    controller: frequencyController,
                    icon: Icons.schedule_rounded,
                  ),
                  SizedBox(height: 12),

                  _inputBlock(
                    label: "Days",
                    controller: daysController,
                    icon: Icons.calendar_today_rounded,
                  ),
                  SizedBox(height: 12),

                  _inputBlock(
                    label: "Dose",
                    controller: doseController,
                    icon: Icons.medical_information_rounded,
                  ),
                  SizedBox(height: 12),

                  _inputBlock(
                    label: "Instructions",
                    controller: instructionsController,
                    icon: Icons.notes_rounded,
                    maxLines: 3,
                  ),

                  SizedBox(height: 20),

                  // --------- BUTTONS ---------
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(
                          "Cancel",
                          style: TextStyle(
                            color: ArgonColors.primary,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          final newMedicine = {
                            'drug_id': medicine.drugId?.toString() ?? "",
                            'name': medicine.genericName ?? "",
                            'strength': medicine.strength ?? "",
                            'roa': medicine.rOA ?? "",
                            'formulation': medicine.formulation ?? "",
                            'dosage': doseController.text.trim(),
                            'frequency': frequencyController.text.trim(),
                            'days': daysController.text.trim(),
                            'instructions': instructionsController.text.trim(),
                            'quantity': "",
                            "start_date": medicine.creationDate ?? "",
                            "end_date": medicine.drugExpiryDate ?? "",
                            "formulation": medicine.formulation ?? "",
                          };

                          if (newMedicine.values.any((v) => v.isNotEmpty)) {
                            setState(() {
                              _selectedMedicines
                                  .add(Map<String, String>.from(newMedicine));
                            });
                          }
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ArgonColors.primary,
                          padding: EdgeInsets.symmetric(
                              horizontal: 22, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          "Save",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _inputBlock({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
        SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            children: [
              Icon(icon, size: 20, color: ArgonColors.primary.withOpacity(0.8)),
              SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  maxLines: maxLines,
                  decoration: InputDecoration(
                    hintText: "Enter $label",
                    border: InputBorder.none,
                  ),
                  style: TextStyle(fontSize: 13.sp),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _medicineField(String label, TextEditingController controller) {
    return Padding(
      padding: EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
          SizedBox(height: 6),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade400),
            ),
            child: TextField(
              controller: controller,
              decoration: InputDecoration(border: InputBorder.none),
            ),
          ),
        ],
      ),
    );
  }

  final ConsultationManualController _controller =
  ConsultationManualController();
  List<IcdCodes> _icdCodes = [];
  bool _isLoading = true;
  List<Map<String, String>> selectedItems = [];

  Future<void> _fetchIcdCodes(String keyword) async {
    final input = {"keyword": keyword};
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
    SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;

    try {
      final response = await _controller.getICDCodes(input, token);

      if (response != null && response.statusCode == 200) {
        final data = GetIcdCode.fromJson(response.data);
        setState(() {
          _icdCodes = data.sData?.icdCodes ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  bool isICDSelected = false;
  void showICD10Dialog() async {
    List<Map<String, String>> filteredData = [];
    List<Map<String, String>> icd10Data = [];
    bool isLoading = true;

    await _fetchIcdCodes("").then((_) {
      icd10Data = _icdCodes.map((icdCode) {
        return {
          "code": icdCode.value ?? "",
          "description": icdCode.description ?? "",
        };
      }).toList();
      isLoading = false;
    });

    final result = await showDialog<List<Map<String, String>>>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              insetPadding: EdgeInsets.zero,
              child: WillPopScope(
                onWillPop: () async {
                  Navigator.of(context).pop(selectedItems);
                  return false;
                },
                child: Scaffold(
                  backgroundColor: Colors.white,
                  appBar: AppBar(
                    automaticallyImplyLeading: false,
                    backgroundColor: Colors.white,
                    title: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Select ICD-10 Codes',
                          style: TextStyle(fontSize: 20),
                        ),
                        IconButton(
                          icon: Icon(Icons.close),
                          onPressed: () {
                            Navigator.of(context).pop(selectedItems);
                          },
                        ),
                      ],
                    ),
                  ),
                  body: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(18.0),
                        child: TextField(
                          decoration: InputDecoration(
                            labelText: 'Search',
                            labelStyle: TextStyle(fontSize: 18),
                            suffixIcon: Icon(Icons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            floatingLabelBehavior: FloatingLabelBehavior.never,
                          ),
                          onChanged: (value) async {
                            setState(() {
                              isLoading = true;
                            });
                            if (value.length >= 3) {
                              await _fetchIcdCodes(value).then((_) {
                                filteredData = _icdCodes.map((icdCode) {
                                  return {
                                    "code": icdCode.value ?? "",
                                    "description": icdCode.description ?? "",
                                  };
                                }).toList();
                              });

                              // ✅ FIX: keep previously selected items visible in result
                              for (var selected in selectedItems) {
                                if (!filteredData.any(
                                        (e) => e["code"] == selected["code"])) {
                                  filteredData.insert(0, selected);
                                }
                              }
                            } else {
                              filteredData = [];
                            }
                            setState(() {
                              isLoading = false;
                            });
                          },
                        ),
                      ),
                      Expanded(
                        child: isLoading
                            ? Center(child: CircularProgressIndicator())
                            : filteredData.isEmpty
                            ? Center(
                          child: Text(
                            'No ICD-10 Code found',
                            style: TextStyle(
                              fontSize: 18,
                              color: Colors.grey,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                            : SingleChildScrollView(
                          child: DataTable(
                            columnSpacing: 12,
                            headingRowHeight: 40,
                            dataRowMinHeight: 50,
                            dataRowMaxHeight: double.infinity,
                            columns: [
                              DataColumn(
                                label: Text(
                                  'S.No',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Code',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Description',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                              DataColumn(
                                label: Text(
                                  'Action',
                                  style: TextStyle(fontSize: 16),
                                ),
                              ),
                            ],
                            rows: (() {
                              // ✅ Move selected to top
                              List<Map<String, String>> sortedData = [
                                ...filteredData
                              ];

                              sortedData.sort((a, b) {
                                bool aSelected = selectedItems.any(
                                        (e) => e["code"] == a["code"]);
                                bool bSelected = selectedItems.any(
                                        (e) => e["code"] == b["code"]);

                                if (aSelected && !bSelected)
                                  return -1;
                                if (!aSelected && bSelected) return 1;
                                return 0;
                              });

                              return sortedData
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                int index = entry.key;
                                var item = entry.value;

                                // ✅ FIX: identify selected by code
                                bool isSelected = selectedItems.any(
                                        (e) => e["code"] == item["code"]);

                                return DataRow(
                                  cells: [
                                    DataCell(
                                      Text(
                                        '${index + 1}',
                                        style:
                                        TextStyle(fontSize: 16),
                                      ),
                                    ),
                                    DataCell(
                                      Text(
                                        item['code']!,
                                        style:
                                        TextStyle(fontSize: 16),
                                      ),
                                    ),
                                    DataCell(
                                      Container(
                                        width: double.infinity,
                                        child: Text(
                                          item['description']!,
                                          style:
                                          TextStyle(fontSize: 16),
                                          softWrap: true,
                                          overflow:
                                          TextOverflow.visible,
                                        ),
                                      ),
                                    ),
                                    DataCell(
                                      IconButton(
                                        icon: Icon(
                                          isSelected
                                              ? Icons.remove
                                              : Icons.add,
                                          color: isSelected
                                              ? Colors.red
                                              : ArgonColors.green,
                                        ),
                                        onPressed: () {
                                          setState(() {
                                            if (isSelected) {
                                              selectedItems
                                                  .removeWhere((e) =>
                                              e["code"] ==
                                                  item["code"]);
                                            } else {
                                              selectedItems.add(item);
                                            }
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                );
                              }).toList();
                            })(),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        selectedItems = result;
        isICDSelected = selectedItems.isNotEmpty;
      });
    }
  }

  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  bool searchFlag = false;
  bool hideTakePhotoButton = true;
  bool hideUseAIButton = true;

  void resetButtonVisibility() {
    box.write('hideTakePhotoButton', false);
    box.write('hideUseAIButton', false);
    setState(() {
      hideTakePhotoButton = false;
      hideUseAIButton = false;
    });
  }

  TextEditingController tempController = TextEditingController();
  TextEditingController hrController = TextEditingController();
  TextEditingController bmiController = TextEditingController();
  TextEditingController rrController = TextEditingController();
  TextEditingController bpController1 = TextEditingController();
  TextEditingController bpController2 = TextEditingController();
  TextEditingController htController = TextEditingController();
  TextEditingController wtController = TextEditingController();
  TextEditingController rbsController = TextEditingController();
  bool isVitalsEntered = false;
  List<TextEditingController> vitalControllers = [];

  @override
  void initState() {
    super.initState();
    print("Appointment: ${widget.appointment}");
    print("Token Response: ${widget.tokenResponse}");
    print("Current File Path: ${widget.currentFilePath}");
    print("Analysed Time: ${widget.analysedTime}");
    print("Audio Length: ${widget.audioLength}");
    _initializeListeners();
    fetchPrescriptions("");
    filteredPatientData = Constant.samplePatientData;
    _searchPatientController.addListener(_filterAppointments);

    var swipedOptions = box.read('swipedOptions')?.cast<String>() ?? [];
    for (var option in swipedOptions) {
      if (option == 'Take Photo') {
        hideTakePhotoButton = false;
      } else if (option == 'Use AI') {
        hideUseAIButton = false;
      } else if (option == 'Write Clinical Notes') {}
    }

    print("Received Token Response: ${widget.tokenResponse}");

    if (widget.tokenResponse != null) {
      followupInstructionController.text =
          widget.tokenResponse?.sData?.analyzedData?.followUp?.instructions ??
              "";
      followupDateController.text =
          widget.tokenResponse?.sData?.analyzedData?.followUp?.followUpDate ??
              "";
      recommendationsList =
          widget.tokenResponse?.sData?.analyzedData?.recommendations ?? [];

      diagnosisController.text =
          widget.tokenResponse?.sData?.analyzedData?.provisionalDiagnosis ?? '';
      doctorNotesController.text =
          widget.tokenResponse?.sData?.analyzedData?.advice.toString() ?? '';
      // complaintsController.text = widget.tokenResponse?.sData?.analyzedData?.chiefComplaints.toString() ?? '';
      complaintsController.text = widget
          .tokenResponse?.sData?.analyzedData?.chiefComplaints
          ?.map((complaint) =>
      '${complaint.complaint ?? 'Unknown Complaint'} (${complaint.duration ?? ''} ${complaint.unit ?? ''})')
          .join(', ') ??
          '';
      _selectedMedicines = widget
          .tokenResponse?.sData?.analyzedData?.prescription
          ?.map((prescription) {
        return {
          'name': prescription.medicine ?? 'Unknown Medicine',
          'strength': prescription.strength ?? '',
          'frequency': prescription.frequency ?? '',
          'days': prescription.days?.toString() ?? '',
          'instructions': prescription.instruction ?? ''
        };
      }).toList() ??
          [];
      _userInputText = widget.tokenResponse?.sData?.analyzedData?.prescription
          ?.map(
              (prescription) => prescription.medicine ?? 'Unknown Medicine')
          .join(', ') ??
          'No prescriptions available';

      if (widget.tokenResponse?.sData?.analyzedData?.vital != null) {
        Vital? vitalsData = widget.tokenResponse?.sData?.analyzedData?.vital!;
        if (vitalsData?.temp != null) {
          tempController.text = vitalsData?.temp?.value.toString() ?? '';
        }
        if (vitalsData?.bp != null) {
          bpController1.text = vitalsData?.bp?.systolic.toString() ?? '';
          bpController2.text = vitalsData?.bp?.diastolic.toString() ?? '';
        }
      } else {
        vitals = [];
      }
    }
  }

  void _initializeListeners() {
    bpController1.addListener(_checkVitalsEntered);
    bpController2.addListener(_checkVitalsEntered);
    vitalControllers.forEach((controller) {
      controller.addListener(_checkVitalsEntered);
    });
  }

  void _checkVitalsEntered() {
    setState(() {
      isVitalsEntered =
          vitalControllers.any((controller) => controller.text.isNotEmpty) ||
              bpController1.text.isNotEmpty ||
              bpController2.text.isNotEmpty;
    });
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

  bool isPlaying = false;

  AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> _playAudio() async {
    String? recordedAudioFilePath = widget.currentFilePath;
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

  @override
  void dispose() {
    _searchPatientController.removeListener(_filterAppointments);
    _searchPatientController.dispose();
    bpController1.removeListener(_checkVitalsEntered);
    bpController2.removeListener(_checkVitalsEntered);
    bpController1.dispose();
    bpController2.dispose();
    vitalControllers.forEach((controller) {
      controller.removeListener(_checkVitalsEntered);
      controller.dispose();
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    // bool isKeyboardOpen = MediaQuery.of(context).viewInsets.bottom > 0;

    final appointment = widget.appointment;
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
      body: Stack(
        children: [
          Container(
            color: Colors.white,
            child: SingleChildScrollView(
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
                              appointment?.patientId.toString() ?? '';
                        });
                      },
                      onCloseButtonClick: (bool? value) {
                        setState(() {
                          searchFlag = value!;
                        });
                      },
                    ),
                  Container(
                    color: Colors.white30,
                    padding: const EdgeInsets.only(
                        left: 12.0, top: 12.0, bottom: 4.0, right: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ----------- NAME, AGE, GENDER ROW -----------
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => PatientHistoryScreen(
                                        appointment: appointment),
                                  ),
                                );
                              },
                              child: Row(
                                children: [
                                  Text(
                                    (appointment.name ?? '').length > 25
                                        ? (appointment.name!.substring(0, 25) +
                                        '...')
                                        : (appointment.name ?? ''),
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),

                                  SizedBox(width: 5.0.sp),

                                  // GENDER / AGE
                                  if ((appointment.gender?.isNotEmpty ??
                                      false) ||
                                      (appointment.age != null &&
                                          appointment.age.toString() != "0"))
                                    Text(
                                      '(${(appointment.gender?.isNotEmpty ?? false) ? appointment.gender![0] : ''}'
                                          '${(appointment.gender?.isNotEmpty ?? false) && (appointment.age != null && appointment.age.toString() != '0') ? '/' : ''}'
                                          '${(appointment.age != null && appointment.age.toString() != '0') ? appointment.age : ''}'
                                          '${appointment.ageType == 'Years' ? '' : appointment.ageType ?? ''})',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Spacer(),

                            // ----------- ACTION ICONS -----------
                            Row(
                              children: [
                                if (appointment.abha_address?.isNotEmpty ??
                                    false)
                                  GestureDetector(
                                    onTap: () {
                                      setState(() => showABHA = !showABHA);
                                    },
                                    child: Image.asset(
                                      'assets/img/abha_logo.jpg',
                                      height: 32,
                                      width: 32,
                                    ),
                                  ),
                                if (widget.tokenResponse != null &&
                                    widget.currentFilePath != null)
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              Analyzednotessummary(
                                                appointment: appointment,
                                                tokenResponse: widget.tokenResponse,
                                                currentFilePath:
                                                widget.currentFilePath,
                                                analysedTime: widget.analysedTime,
                                                audioLength: widget.audioLength,
                                              ),
                                        ),
                                      );
                                    },
                                    child: Icon(
                                      isPlaying
                                          ? Icons.pause
                                          : Icons.play_arrow_rounded,
                                      color: ArgonColors.primary,
                                      size: 27.sp,
                                    ),
                                  ),
                                if (appointment.teleconsultationTypeId == 1)
                                  GestureDetector(
                                    onTap: () async {
                                      await _fetchGetAppointmentData(
                                          appointment.appointmentId.toString());
                                      if (getAppointmentData != null) {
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
                                      size: 22.sp,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),

                        // ----------- CONDITIONAL DETAILS -----------
                        SizedBox(height: 4),

                        // MOBILE (only if exists)
                        if (appointment.mobile?.isNotEmpty ?? false)
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(Icons.phone,
                                    color: Colors.black, size: 20),
                                onPressed: () {
                                  Utils.dialNumber(appointment.mobile!);
                                },
                              ),
                              Text(
                                appointment.mobile!,
                                style: TextStyle(
                                    fontSize: 16, color: Colors.grey[600]),
                              ),
                            ],
                          ),

                        // ABHA (only if exists AND toggled)
                        if (showABHA &&
                            (appointment.abha_address?.isNotEmpty ?? false))
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              appointment.abha_address!,
                              style: TextStyle(
                                  fontSize: 14, color: ArgonColors.black),
                            ),
                          ),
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                            Spacer(),
                            */
/* ElevatedButton(
                              onPressed: () {},
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ArgonColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                minimumSize:
                                Size(35, 35), // Width: 100, Height: 50
                              ),
                              child: const Text(
                                'ABHA Records',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 15),
                              ),
                            ),*//*

                          ],
                        ),
                        if (isSummaryExpanded)
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              localText.visitedSummaryText,
                              style: TextStyle(
                                fontSize: 16.0,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                        SizedBox(
                          height: 16,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localText.complaints,
                              style: TextStyle(
                                color: ArgonColors.primary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Spacer(),
                            ElevatedButton(
                              onPressed: () {
                                _fetchVitals();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isVitalsEntered
                                    ? ArgonColors.green
                                    : ArgonColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                minimumSize:
                                Size(30, 30), // Width: 100, Height: 50
                              ),
                              child: Text(
                                localText.vitals,
                                style: TextStyle(
                                    color: Colors.white, fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                        textBox(controller: complaintsController),
                        */
/*Container(
                          child: Card(
                            color: Colors.white,
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight:
                                      40, // single line height when empty
                                  maxHeight: 200, // expand only up to this
                                ),
                                child: TextField(
                                  controller: complaintsController,
                                  minLines: 1, // start with single line
                                  maxLines: null, // expand automatically
                                  keyboardType: TextInputType.multiline,
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),*//*

                        SizedBox(
                          height: 8,
                        ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              localText.diagnosis,
                              style: TextStyle(
                                color: ArgonColors.primary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Spacer(),
                            ElevatedButton(
                              onPressed: showICD10Dialog,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isICDSelected
                                    ? ArgonColors.green
                                    : ArgonColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                minimumSize:
                                Size(30, 30), // Width: 100, Height: 50
                              ),
                              child: Text(
                                localText.icd10,
                                style: TextStyle(
                                    color: Colors.white, fontSize: 15),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        textBox(controller: diagnosisController),

                        */
/*Container(
                          child: Card(
                            color: Colors.white,
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minHeight: 40, // single line initial height
                                  maxHeight:
                                      200, // expands up to this height only
                                ),
                                child: TextField(
                                  controller: diagnosisController,
                                  minLines: 1, // start with a single line
                                  maxLines: null, // auto-expand as text grows
                                  keyboardType: TextInputType.multiline,
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),*//*

                        SizedBox(
                          height: 8,
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: selectedItems.map((item) {
                            return Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: ArgonColors.green),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Flexible(
                                    child: Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                            text: "${localText.icd10}: ",
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: Colors.black,
                                            ),
                                          ),
                                          TextSpan(
                                            text:
                                            "${item['code']}: ${item['description'] ?? ''}",
                                            style: const TextStyle(
                                                color: Colors.black),
                                          ),
                                        ],
                                      ),
                                      softWrap: true,
                                      overflow: TextOverflow.visible,
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        selectedItems.remove(item);
                                      });
                                    },
                                    child: const Icon(
                                      Icons.highlight_remove_rounded,
                                      size: 18,
                                      color: Colors.black,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                        SizedBox(
                          height: 8,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              localText.prescription,
                              style: TextStyle(
                                color: ArgonColors.primary,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 5,),

                            */
/*Container(
                              width: double.infinity,
                              child: Stack(
                                children: [
                                  Card(
                                    color: Colors.white,
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize
                                            .min, // 🔹 allow auto height
                                        children: [
                                          // 🔹 Search Bar
                                          Row(
                                            children: [
                                              Expanded(
                                                child: TextField(
                                                  onChanged: (value) {
                                                    setState(() {
                                                      _searchQuery = value;
                                                    });
                                                  },
                                                  decoration: InputDecoration(
                                                    hintText: localText
                                                        .searchMedicinesHint,
                                                    hintStyle: const TextStyle(
                                                        color: Colors.grey),
                                                    border: InputBorder.none,
                                                  ),
                                                ),
                                              ),
                                              const Icon(Icons.search,
                                                  color: Colors.grey),
                                            ],
                                          ),

                                          Divider(
                                              color: Colors.grey[300],
                                              thickness: 1),

                                          // 🔹 User input area
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                                vertical: 4.0),
                                            child: TextField(
                                              onChanged: (value) {
                                                setState(() {
                                                  _userInputText = value;
                                                });
                                              },
                                              decoration: const InputDecoration(
                                                hintText: null,
                                                border: InputBorder.none,
                                              ),
                                              maxLines: 3,
                                            ),
                                          ),

                                          const SizedBox(height: 8),

                                          // 🔹 Selected medicines list
                                          if (_selectedMedicines.isNotEmpty)
                                            Wrap(
                                              spacing:
                                                  6.0, // horizontal space between containers
                                              runSpacing:
                                                  6.0, // vertical space between rows
                                              children: _selectedMedicines
                                                  .map((medicine) {
                                                final details = [
                                                  medicine['name'],
                                                  medicine['frequency'],
                                                  medicine['days'],
                                                  medicine['instructions']
                                                ]
                                                    .where((text) =>
                                                        text != null &&
                                                        text.trim().isNotEmpty)
                                                    .join(', ');

                                                return details.isNotEmpty
                                                    ? Container(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                                vertical: 4.0,
                                                                horizontal:
                                                                    8.0),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: Colors.white,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(20),
                                                          border: Border.all(
                                                              color:
                                                                  Colors.grey),
                                                        ),
                                                        child: Row(
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .center,
                                                          children: [
                                                            Flexible(
                                                              child: Text(
                                                                details,
                                                                style:
                                                                    const TextStyle(
                                                                  fontSize: 14,
                                                                  color: Colors
                                                                      .black,
                                                                ),
                                                              ),
                                                            ),
                                                            SizedBox(width: 4),
                                                            GestureDetector(
                                                              onTap: () {
                                                                setState(() {
                                                                  _selectedMedicines
                                                                      .remove(
                                                                          medicine);
                                                                });
                                                              },
                                                              child: const Icon(
                                                                Icons
                                                                    .cancel_outlined,
                                                                color:
                                                                    Colors.red,
                                                                size: 18,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      )
                                                    : const SizedBox.shrink();
                                              }).toList(),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ),

                                  // 🔹 Dropdown Search Results
                                  if (_searchQuery.isNotEmpty)
                                    Positioned(
                                      top: 60,
                                      left: 8,
                                      right: 8,
                                      child: Material(
                                        elevation: 4.0,
                                        borderRadius:
                                            BorderRadius.circular(8.0),
                                        child: Container(
                                            color: Colors.white,
                                            constraints: BoxConstraints(
                                                maxHeight: 200.h),
                                            child: ListView(
                                              shrinkWrap: true,
                                              physics:
                                                  const BouncingScrollPhysics(),
                                              children: (() {
                                                // Filter
                                                final searchedList = _prescriptions
                                                    .where((medicine) =>
                                                        (medicine.genericName ??
                                                                "")
                                                            .toLowerCase()
                                                            .contains(_searchQuery
                                                                .toLowerCase()))
                                                    .toList();

                                                // Sort: exact match → startsWith → contains → alphabetical
                                                searchedList.sort((a, b) {
                                                  String nameA =
                                                      (a.genericName ?? "")
                                                          .toLowerCase();
                                                  String nameB =
                                                      (b.genericName ?? "")
                                                          .toLowerCase();
                                                  String query = _searchQuery
                                                      .toLowerCase();

                                                  // Exact match priority
                                                  if (nameA == query &&
                                                      nameB != query) return -1;
                                                  if (nameB == query &&
                                                      nameA != query) return 1;

                                                  // startsWith priority
                                                  if (nameA.startsWith(query) &&
                                                      !nameB.startsWith(query))
                                                    return -1;
                                                  if (nameB.startsWith(query) &&
                                                      !nameA.startsWith(query))
                                                    return 1;

                                                  // alphabetical fallback
                                                  return nameA.compareTo(nameB);
                                                });

                                                // Build widgets
                                                return searchedList
                                                    .map((medicine) {
                                                  return ListTile(
                                                    title: Text(
                                                      "${medicine.genericName ?? ""} "
                                                      "(${medicine.drugName ?? ""}) "
                                                      "[${medicine.strength ?? ""} - ${medicine.formulation ?? ""}]",
                                                      style: const TextStyle(
                                                        fontSize: 16.0,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                    onTap: () {
                                                      _showMedicineDialog(
                                                          medicine);
                                                      setState(() {
                                                        _searchQuery = "";
                                                      });
                                                    },
                                                  );
                                                }).toList();
                                              })(),
                                            ) *//*
 */
/* ListView(
                                            shrinkWrap: true,
                                            physics:
                                            const BouncingScrollPhysics(),
                                            children: _prescriptions
                                                .where((medicine) =>
                                                (medicine.genericName ?? "")
                                                    .toLowerCase()
                                                    .contains(_searchQuery
                                                    .toLowerCase()))
                                                .map((medicine) => ListTile(
                                              title: Text(
                                                "${medicine.genericName ?? ""} "
                                                    "(${medicine.drugName ?? ""}) "
                                                    "[${medicine.strength ?? ""} - ${medicine.formulation ?? ""}]",
                                                style: const TextStyle(
                                                  fontSize: 16.0,
                                                  fontWeight:
                                                  FontWeight.w500,
                                                ),
                                              ),
                                              onTap: () {
                                                _showMedicineDialog(
                                                    medicine);
                                                setState(() {
                                                  _searchQuery = "";
                                                });
                                              },
                                            ))
                                                .toList(),
                                          ),*//*
 */
/*
                                            ),
                                      ),
                                    ),
                                ],
                              ),
                            ),*//*

                            Container(
                              width: double.infinity,
                              child: Stack(
                                children: [
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                          color: Colors.grey.shade300),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: IntrinsicHeight(
                                        // 🔥 auto-expands naturally
                                        child: Column(
                                          crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize
                                              .min, // 🔹 auto height
                                          children: [
                                            // 🔹 Search Bar
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: TextField(
                                                    onChanged: (value) {
                                                      setState(() {
                                                        _searchQuery = value;
                                                      });
                                                    },
                                                    minLines: 1,
                                                    maxLines:
                                                    null, // 🔥 auto-expand when typing
                                                    decoration: InputDecoration(
                                                      hintText: localText
                                                          .searchMedicinesHint,
                                                      hintStyle:
                                                      const TextStyle(
                                                          color:
                                                          Colors.grey),
                                                      border: InputBorder.none,
                                                      isDense:
                                                      true, // keeps single-line height
                                                    ),
                                                  ),
                                                ),
                                                const Icon(Icons.search,
                                                    color: Colors.grey),
                                              ],
                                            ),

                                            Divider(
                                              color: Colors.grey[300],
                                              thickness: 1,
                                            ),

                                            // 🔹 User Input Area (auto-expand)
                                            Padding(
                                              padding:
                                              const EdgeInsets.symmetric(
                                                  vertical: 4.0),
                                              child: TextField(
                                                onChanged: (value) {
                                                  setState(() {
                                                    _userInputText = value;
                                                  });
                                                },
                                                minLines:
                                                1, // 🔹 single line when empty
                                                maxLines:
                                                null, // 🔹 expands as user types
                                                keyboardType:
                                                TextInputType.multiline,
                                                decoration:
                                                const InputDecoration(
                                                  hintText: null,
                                                  border: InputBorder.none,
                                                ),
                                              ),
                                            ),

                                            const SizedBox(height: 6),

                                            // 🔹 Selected Medicines Section
                                            if (_selectedMedicines.isNotEmpty)
                                              Wrap(
                                                spacing: 6.0,
                                                runSpacing: 6.0,
                                                children: _selectedMedicines
                                                    .map((medicine) {
                                                  final details = [
                                                    medicine['name'],
                                                    medicine['frequency'],
                                                    medicine['days'],
                                                    medicine['instructions'],
                                                  ]
                                                      .where((text) =>
                                                  text != null &&
                                                      text
                                                          .trim()
                                                          .isNotEmpty)
                                                      .join(', ');

                                                  if (details.isEmpty)
                                                    return const SizedBox
                                                        .shrink();

                                                  return Container(
                                                    padding: const EdgeInsets
                                                        .symmetric(
                                                        vertical: 4.0,
                                                        horizontal: 8.0),
                                                    decoration: BoxDecoration(
                                                      color: Colors.white,
                                                      borderRadius:
                                                      BorderRadius.circular(
                                                          20),
                                                      border: Border.all(
                                                          color: Colors.grey),
                                                    ),
                                                    child: Row(
                                                      mainAxisSize:
                                                      MainAxisSize.min,
                                                      children: [
                                                        Flexible(
                                                          child: Text(
                                                            details,
                                                            style:
                                                            const TextStyle(
                                                                fontSize:
                                                                14,
                                                                color: Colors
                                                                    .black),
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                            width: 4),
                                                        GestureDetector(
                                                          onTap: () {
                                                            setState(() {
                                                              _selectedMedicines
                                                                  .remove(
                                                                  medicine);
                                                            });
                                                          },
                                                          child: const Icon(
                                                            Icons
                                                                .cancel_outlined,
                                                            color: Colors.red,
                                                            size: 18,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  );
                                                }).toList(),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),

                                  // 🔹 Dropdown Search Suggestions
                                  if (_searchQuery.isNotEmpty)
                                    Positioned(
                                      top: 60,
                                      left: 8,
                                      right: 8,
                                      child: Material(
                                        elevation: 4.0,
                                        borderRadius:
                                        BorderRadius.circular(8.0),
                                        child: Container(
                                          color: Colors.white,
                                          constraints:
                                          BoxConstraints(maxHeight: 200),
                                          child: ListView(
                                            shrinkWrap: true,
                                            children: (() {
                                              final searchedList = _prescriptions
                                                  .where((medicine) =>
                                                  (medicine.genericName ??
                                                      "")
                                                      .toLowerCase()
                                                      .contains(_searchQuery
                                                      .toLowerCase()))
                                                  .toList();

                                              searchedList.sort((a, b) {
                                                final nameA =
                                                (a.genericName ?? "")
                                                    .toLowerCase();
                                                final nameB =
                                                (b.genericName ?? "")
                                                    .toLowerCase();
                                                final query =
                                                _searchQuery.toLowerCase();

                                                if (nameA == query &&
                                                    nameB != query) return -1;
                                                if (nameB == query &&
                                                    nameA != query) return 1;
                                                if (nameA.startsWith(query) &&
                                                    !nameB.startsWith(query))
                                                  return -1;
                                                if (nameB.startsWith(query) &&
                                                    !nameA.startsWith(query))
                                                  return 1;

                                                return nameA.compareTo(nameB);
                                              });

                                              return searchedList
                                                  .map((medicine) {
                                                return ListTile(
                                                  title: Text(
                                                    "${medicine.genericName ?? ""} "
                                                        "(${medicine.drugName ?? ""}) "
                                                        "[${medicine.strength ?? ""} - ${medicine.formulation ?? ""}]",
                                                    style: const TextStyle(
                                                        fontSize: 16,
                                                        fontWeight:
                                                        FontWeight.w500),
                                                  ),
                                                  onTap: () {
                                                    _showMedicineDialog(
                                                        medicine);
                                                    setState(() {
                                                      _searchQuery = "";
                                                    });
                                                  },
                                                );
                                              }).toList();
                                            })(),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localText.doctorsPad,
                                  style: TextStyle(
                                    color: ArgonColors.primary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                */
/*SizedBox(width: 16),*//*

                              ],
                            ),
                            SizedBox(height: 5,),

                            Container(
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // 🔹 Title: Recommendations
                                    Text(
                                      localText.recommendations,
                                      style: TextStyle(
                                        color: ArgonColors.primary,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: 12),

                                    // 🔹 Recommendations widget content
                                    RecommendationsWidget(recommendationsList),
                                    SizedBox(height: 14),

                                    // 🔹 Chips Section
                                    Wrap(
                                      spacing: 8.0,
                                      runSpacing: 10.0,
                                      children: recommendationsList
                                          .map((recommendation) {
                                        int index = recommendationsList
                                            .indexOf(recommendation);

                                        return Chip(
                                          backgroundColor: Colors.white,
                                          elevation: 1,
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 10, vertical: 4),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                            BorderRadius.circular(10),
                                            side: BorderSide(
                                                color: Colors.grey.shade400),
                                          ),
                                          label: Text(
                                            recommendation ?? "",
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.black87,
                                            ),
                                          ),
                                          deleteIcon: Icon(Icons.close,
                                              size: 18, color: Colors.black),
                                          onDeleted: () {
                                            setState(() {
                                              recommendationsList
                                                  .removeAt(index);
                                            });
                                          },
                                        );
                                      }).toList(),
                                    ),

                                    SizedBox(height: 20),

                                    // 🔹 Title: Follow Up
                                    Text(
                                      localText.followUp,
                                      style: TextStyle(
                                        color: ArgonColors.primary,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(height: 12),

                                    // 🔹 Follow-up Date
                                    GestureDetector(
                                      onTap: () => _selectDate(context),
                                      child: AbsorbPointer(
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                            BorderRadius.circular(10),
                                            border: Border.all(
                                                color: Colors.grey.shade300),
                                          ),
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 12),
                                          child: Row(
                                            children: [
                                              Icon(Icons.calendar_month,
                                                  color: ArgonColors.primary),
                                              SizedBox(width: 10),
                                              Expanded(
                                                child: TextField(
                                                  controller:
                                                  followupDateController,
                                                  decoration: InputDecoration(
                                                    hintText:
                                                    localText.selectDate,
                                                    border: InputBorder.none,
                                                    isCollapsed: true,
                                                    hintStyle: TextStyle(
                                                      color:
                                                      Colors.grey.shade500,
                                                      fontWeight:
                                                      FontWeight.w500,
                                                    ),
                                                  ),
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),

                                    SizedBox(height: 16),

                                    // 🔹 Follow-up Instructions (Medical style textbox)
                                    Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                            color: Colors.grey.shade300),
                                      ),
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 10),
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          minHeight: 40,
                                          maxHeight: 200,
                                        ),
                                        child: TextField(
                                          controller:
                                          followupInstructionController,
                                          minLines: 1,
                                          maxLines: null,
                                          keyboardType: TextInputType.multiline,
                                          decoration: InputDecoration(
                                            // hintText: localText.enterFollowUpInstruction,
                                            hintStyle: TextStyle(
                                              color: Colors.grey.shade500,
                                              fontSize: 14,
                                            ),
                                            border: InputBorder.none,
                                            isCollapsed: true,
                                          ),
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: Colors.black87,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            */
/*Container(
                              decoration: BoxDecoration(
                                color: Colors.grey.shade50,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.grey.shade300),
                              ),

                              child: Padding(
                                padding: EdgeInsets.all(16.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      localText.recommendations,
                                      style: TextStyle(
                                        color: ArgonColors.primary,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    RecommendationsWidget(
                                        recommendationsList),
                                    SizedBox(height: 10),
                                    Wrap(
                                      spacing: 8.0,
                                      runSpacing: 8.0,
                                      children: recommendationsList
                                          .map((recommendation) {
                                        int index = recommendationsList
                                            .indexOf(recommendation);
                                        return Chip(
                                          backgroundColor:
                                              Colors.grey.shade50,
                                          label: Text(recommendation ?? ''),
                                          deleteIcon: Icon(Icons.close),
                                          shape: RoundedRectangleBorder(
                                            side: BorderSide(
                                                color: Colors
                                                    .grey), // Black border
                                            borderRadius: BorderRadius.circular(
                                                8.0), // Optional: Rounded corners
                                          ),
                                          onDeleted: () {
                                            setState(() {
                                              recommendationsList
                                                  .removeAt(index);
                                            });
                                          },
                                        );
                                      }).toList(),
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      localText.followUp,
                                      style: TextStyle(
                                        color: ArgonColors.primary,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    GestureDetector(
                                      onTap: () => _selectDate(context),
                                      child: AbsorbPointer(
                                        child: TextField(
                                          controller: followupDateController,
                                          decoration: InputDecoration(
                                            hintText: localText.selectDate,
                                            border: OutlineInputBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8.0),
                                            ),
                                            contentPadding: EdgeInsets.symmetric(
                                                vertical: 10.0,
                                                horizontal:
                                                    12.0), // Add padding here
                                          ),
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 10),
                                    TextField(
                                      controller:
                                          followupInstructionController,
                                      minLines: 1, // single line when empty
                                      maxLines:
                                          null, // auto-expand as user types
                                      keyboardType: TextInputType.multiline,
                                      decoration: InputDecoration(
                                        hintText: null,
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(8.0),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                          vertical: 10.0,
                                          horizontal: 12.0,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            ),*//*

                            SizedBox(height: 12),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  localText.doctorNote,
                                  style: TextStyle(
                                    color: ArgonColors.primary,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                */
/*SizedBox(width: 16),*//*

                              ],
                            ),
                            SizedBox(height: 5,),

                            textBox(controller: doctorNotesController),
                            */
/*Container(
                              child: Card(
                                color: Colors.white,
                                child: Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minHeight:
                                          40, // single line initial height
                                      maxHeight:
                                          200, // expand only up to this much
                                    ),
                                    child: TextField(
                                      controller: doctorNotesController,
                                      minLines: 1, // start as single line
                                      maxLines: null, // auto-expands with input
                                      keyboardType: TextInputType.multiline,
                                      decoration: InputDecoration(
                                        border: InputBorder.none,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),*//*

                            SizedBox(height: 20.sp),
                            Align(
                              alignment: Alignment.center,
                              child: ElevatedButton(
                                onPressed: _handleSaveDetails,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: ArgonColors.primary,
                                  padding: EdgeInsets.symmetric(
                                      vertical: 6.0, horizontal: 20.0),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                child: Text(
                                  localText.save,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16.0,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 200),
                ],
              ),
            ),
          ),
          */
/*if(!isKeyboardOpen)*//*

          Positioned(
            bottom: 30.0,
            right: 20.0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (hideUseAIButton)
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => VoiceConsultationScreen(
                                appointment: appointment)),
                      );
                    },
                    child: SizedBox(
                      width: 52.sp,
                      height: 52.sp,
                      child: Image.asset(
                        'assets/img/voice_consultation2.png',
                        color: ArgonColors.primary,
                      ),
                    ),
                  ),
                SizedBox(height: 10.0),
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
                    child: SizedBox(
                      width: 52.sp,
                      height: 52.sp,
                      child: Image.asset(
                        'assets/img/photo_consultation2.png',
                        color: ArgonColors.primary,
                        width: 60.sp,
                        height: 60.sp,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget textBox({
    required TextEditingController controller,
    double minHeight = 40,
    double maxHeight = 200,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: minHeight,
                maxHeight: maxHeight,
              ),
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black87,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  isCollapsed: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
*/
