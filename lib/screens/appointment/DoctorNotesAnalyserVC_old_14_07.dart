import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:outpatient_department/constants/Constant.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/widgets/app_bar.dart';
import 'package:outpatient_department/widgets/drawer.dart';

import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/Appointment/VoiceAnalyserClass.dart';
import 'consultation_manual.dart';

class DoctorNotesAnalyzerVC extends StatefulWidget {
  final VoiceAnalyserClass? voiceAnalyserClass;
  final Appointments appointment;
  final String? currentFilePath;
  final String? analysedTime;
  final String? audioLength;

  const DoctorNotesAnalyzerVC({super.key,required this.appointment, required this.voiceAnalyserClass,required this.currentFilePath,required this.analysedTime,required this.audioLength});

  @override
  State<DoctorNotesAnalyzerVC> createState() => _DoctorNotesAnalyzerVCState();
}

class _DoctorNotesAnalyzerVCState extends State<DoctorNotesAnalyzerVC> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  bool isSummaryExpanded = false;
  bool searchFlag = false;
  String? transcribedNotes;
  List<ChiefComplaint>? chiefComplaints;
  Vital? vital;
  String? provisionalDiagnosis;
  String? finalDiagnosis;
  List<String>? recommendations;
  List<Prescription>? prescription;
  String? advice;
  FollowUp? followUp;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    if(widget.voiceAnalyserClass?.sData != null){
      setState(() {
        transcribedNotes=widget.voiceAnalyserClass?.sData?.transcribedAudio ?? "";
        chiefComplaints=widget.voiceAnalyserClass?.sData?.analyzedData?.chiefComplaints ?? [];
        vital=widget.voiceAnalyserClass?.sData?.analyzedData?.vital ??  null;
        provisionalDiagnosis=widget.voiceAnalyserClass?.sData?.analyzedData?.provisionalDiagnosis ?? "";
        finalDiagnosis=widget.voiceAnalyserClass?.sData?.analyzedData?.finalDiagnosis ?? "";
        recommendations=widget.voiceAnalyserClass?.sData?.analyzedData?.recommendations ?? [];
        prescription=widget.voiceAnalyserClass?.sData?.analyzedData?.prescription ?? [];
        advice=widget.voiceAnalyserClass?.sData?.analyzedData?.advice ?? "";
        followUp=widget.voiceAnalyserClass?.sData?.analyzedData?.followUp ?? null;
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
              Text(
                "Doctor Notes Analyser",
                style:  TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
              ),
              Divider(),
              SectionTitle("Transcribed Notes"),
              InfoCard(
                  transcribedNotes ?? ""
                //"Patient has been having headache, sore throat and fever for past 2 days. She has a high fever of 102°F and her BP is 100/78 mmHg. A blood test and chest X-ray are recommended."
              ),

              SectionTitle("Chief Complaints"),
              //BulletList(["Headache (2 days)", "Sore throat (2 days)", "Fever (2 days)"]),
              BulletList(chiefComplaints?.map((c) => "${c.complaint} (${c.duration} ${c.unit})").toList() ?? []),


              SectionTitle("Vitals"),
              VitalsTable(vital: vital ?? null,),

              SectionTitle("Provisional Diagnosis"),
              InfoCard(provisionalDiagnosis ?? ""),

              SectionTitle("Recommendations"),
              BulletList(recommendations ?? []),

              SectionTitle("Advice"),
              InfoCard(advice ?? ""),

              SectionTitle("Follow-Up"),
              InfoCard(
                  "Date : ${followUp?.followUpDate != '01-01-0001' ? followUp?.followUpDate : ''}\n"
                      "Instructions : ${followUp?.instructions ?? ""}"
              ),

              SectionTitle("Drug List-Select one from list"),
              DrugTable(prescriptions: prescription ?? [],),
              SizedBox(height: 20.sp,),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                   /* Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            ManualConsultationScreen(

                              appointment: widget.appointment,
                              tokenResponse: widget.voiceAnalyserClass,
                              currentFilePath: widget.currentFilePath,
                              analysedTime: widget.analysedTime,
                              audioLength: widget.audioLength,

                            ),
                      ),
                    );*/
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ArgonColors.primary,
                    padding: EdgeInsets.symmetric(
                        vertical: 6.0, horizontal: 20.0),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: Text(
                    "Submit",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 16.0,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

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
        style:  TextStyle(fontSize: 16.sp, fontWeight: FontWeight.bold),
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
      //padding: const EdgeInsets.all(12),
      /* decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),*/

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

// Widget for Vitals Table
class VitalsTable extends StatelessWidget {
  final Vital? vital;

  VitalsTable({this.vital});
  @override
  Widget build(BuildContext context) {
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
            0: FixedColumnWidth(80.w),
            1: FixedColumnWidth(90.w),
            2: FixedColumnWidth(80.w),
            3: FixedColumnWidth(80.w),
          },
          children: [
            _buildVitalsRow(["Temperature", "Blood Pressure", "Heart Rate", "SpO2"], isHeader: true),
            _buildVitalsRow(["${vital?.temp?.value ?? 0} ${vital?.temp?.unit ?? ""}",
              "${vital?.bp?.systolic ?? 0}/${vital?.bp?.diastolic ?? 0} ${vital?.bp?.unit ?? ""}",
              "--",
              "${vital?.spo2?.value ?? "--"} ${vital?.spo2?.unit ?? ""}",
            ]),
          ],
        ),
      ),
    );
  }

  TableRow _buildVitalsRow(List<String> cells, {bool isHeader = false}) {
    return TableRow(
      decoration: BoxDecoration(
        color: isHeader ? Colors.blueAccent.withOpacity(0.2) : Colors.white, // Header background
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
              fontSize: 12.sp,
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
                        fontSize: 14.sp,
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
                        _buildRow("Strength", drug.strength ?? ""),
                        _buildRow("Formulation", drug.formulation ?? ""),
                        _buildRow("Frequency", drug.frequency ?? ""),
                        _buildRow("No. of Days", drug.days?.toString() ?? ""),
                        _buildRow("Instruction", drug.instruction ?? ""),
                        _buildRow("Matching Drugs", drug.matchingDrugs?.toString() ?? ""),
                      ],
                    ),
                  ],
                ),
              );
            },
          )
        else
          Center(child: Text("No prescriptions available")),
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
              fontSize: 12.sp,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontSize: 12.sp, color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }
}

