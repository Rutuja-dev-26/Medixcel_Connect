import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:outpatient_department/constants/Constant.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/widgets/app_bar.dart';
import 'package:outpatient_department/widgets/drawer.dart';

import '../../Controller/get_patient_appoinment_controller.dart';
import '../../Model/Appointment/GetAppointmentData.dart';
import '../../Model/clinic/select_clinic_response.dart';

class DoctorNoteAnalyser extends StatefulWidget {
  final dynamic appointment;
  const DoctorNoteAnalyser({super.key,required this.appointment});

  @override
  State<DoctorNoteAnalyser> createState() => _DoctorNoteAnalyserState();
}

class _DoctorNoteAnalyserState extends State<DoctorNoteAnalyser> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  bool isSummaryExpanded = false;
  bool searchFlag = false;
  final box = GetStorage();
  @override
  void initState() {
    super.initState();
    _fetchGetAppointmentData();
  }

  AppointmentData? getAppointmentData;
  Future<void> _fetchGetAppointmentData() async {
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
  @override
  Widget build(BuildContext context) {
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
              SectionTitle("Transcribed Notes"),
              InfoCard("Patient has been having headache, sore throat and fever for past 2 days. She has a high fever of 102°F and her BP is 100/78 mmHg. A blood test and chest X-ray are recommended."),

              SectionTitle("Chief Complaints"),
              BulletList(getAppointmentData?.helpers?.complaints?.map((complaint) => complaint.text ?? "No complaints").toList() ?? []),

              SectionTitle("Vitals"),
              VitalsTable(vitalsData: getAppointmentData?.helpers?.vitals ?? []),

              SectionTitle("Provisional Diagnosis"),
              BulletList(
                  [getAppointmentData?.helpers?.diagnosis?.provisionalDiagnosis ?? "No provisional diagnosis",]
              ),

              SectionTitle("Follow-Up"),
              InfoCard(getAppointmentData?.helpers?.doctorNotes ?? ''),

              SectionTitle("Drug List"),
              DrugTable(
                drugs: getAppointmentData?.helpers?.prescription?.items?.map((item) => {
                  "Medicine": item.name ?? "",
                  "Strength": item.strength ?? "",
                  "Formulation": item.formulationName ?? "",
                  "Frequency": item.frequencyName ?? "",
                  "NoOfDays": item.noOfDays?.toString() ?? "",
                  "Instruction": getAppointmentData?.helpers?.prescription?.instruction ?? "",
                  // "MatchingDrugs": item.matchingDrugs ?? "",
                }).toList() ?? [],
              ),



            ],
          ),
        ),
      ),

    );
  }
}
class DrugTable extends StatelessWidget {
  final List<Map<String, String>> drugs;

  const DrugTable({Key? key, required this.drugs}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (drugs.isEmpty) {
      return Text("No drugs prescribed.");
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          itemCount: drugs.length,
          itemBuilder: (context, index) {
            final drug = drugs[index];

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
                    drug["Medicine"] ?? "",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(height: 8),
                  GridView.count(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    childAspectRatio: 4,
                    children: [
                      _buildRow("Strength", drug["Strength"] ?? ""),
                      _buildRow("Formulation", drug["Formulation"] ?? ""),
                      _buildRow("Frequency", drug["Frequency"] ?? ""),
                      _buildRow("No. of Days", drug["NoOfDays"] ?? ""),
                      _buildRow("Instruction", drug["Instruction"] ?? ""),
                      _buildRow("Matching Drugs", drug["MatchingDrugs"] ?? ""),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      child: Row(
        children: [
          Text(
            "$label: ",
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


class VitalsTable extends StatelessWidget {
  final List<dynamic> vitalsData;

  const VitalsTable({Key? key, required this.vitalsData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
          columnWidths: const {
            0: FixedColumnWidth(160),
            1: FixedColumnWidth(160),
          },
          children: [
            _buildVitalsColumn(["Vitals", "Value"], isHeader: true),
            ..._buildVitalsRows(),
          ],
        ),
      ),
    );
  }

  List<TableRow> _buildVitalsRows() {
    List<TableRow> rows = [];

    for (var vitalSet in vitalsData) {
      // Assuming `vitalSet` is of type Vitals and has a property `vitals`
      for (var vital in vitalSet.vitals ?? []) {
        String vitalName = vital.vitalName ?? '';
        String values = vital.fields
            ?.map((field) => "${field.value ?? '-'} ${field.fieldUnit ?? ''}")
            .join(', ') ?? '-';

        rows.add(_buildVitalsColumn([vitalName, values]));
      }
    }
    return rows;
  }


  TableRow _buildVitalsColumn(List<String> cells, {bool isHeader = false}) {
    return TableRow(
      decoration: BoxDecoration(
        color: isHeader ? ArgonColors.blueApp.withOpacity(0.2) : Colors.white,
      ),
      children: cells.map((cell) {
        return Container(
          padding: EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade300, width: 1),
            ),
          ),
          child: Text(
            cell,
            style: TextStyle(
              fontSize: 13, // Replace with 11.sp if using flutter_screenutil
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
// Widget for Section Titles
class SectionTitle extends StatelessWidget {
  final String title;
  const SectionTitle(this.title, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style:  TextStyle(fontSize: 15.sp, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// Widget for General Information Cards
class InfoCard extends StatelessWidget {
  final String text;
  const InfoCard(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text, style:  TextStyle(fontSize: 14.sp)),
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
              const Icon(Icons.circle, size: 8),
              const SizedBox(width: 8),
              Expanded(child: Text(item, style:  TextStyle(fontSize: 14.sp))),
            ],
          ),
        );
      }).toList(),
    );
  }
}




