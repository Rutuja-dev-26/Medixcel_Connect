import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:outpatient_department/constants/Constant.dart';
import 'package:outpatient_department/widgets/app_bar.dart';
import 'package:outpatient_department/widgets/drawer.dart';
import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/Appointment/VoiceAnalyserClass.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../widgets/AudioPlayer.dart';

class Analyzednotessummary extends StatefulWidget {
  final Appointments appointment;
  final VoiceAnalyserClass? tokenResponse;
  final String? currentFilePath;
  final String? analysedTime;
  final String? audioLength;

  const Analyzednotessummary({
    required this.appointment,
    this.tokenResponse,
    this.currentFilePath,
    required this.analysedTime,required this.audioLength
  });

  @override
  State<Analyzednotessummary> createState() => _AnalyzednotessummaryState();
}

class _AnalyzednotessummaryState extends State<Analyzednotessummary> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  bool searchFlag = false;
  bool isPlaying = false;
  bool showAnalysedNoteSummary=false;
  bool isExpand=false;
  bool showPlayer=false;
  AudioPlayer _audioPlayer = AudioPlayer();

  Future<void> _playAudio() async {
    String? recordedAudioFilePath = widget.currentFilePath;
    if (recordedAudioFilePath != null && File(recordedAudioFilePath).existsSync()) {
      if (isPlaying) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.play(DeviceFileSource(recordedAudioFilePath));
      }
      setState(() {
        isPlaying = !isPlaying;
      });
    } else {
      Utils.showToastMessage("No audio file found!");
    }
  }

  String getFileSize(String filepath){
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
    return fileSizeText;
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
                "Analysed on : ${widget.analysedTime}" ?? "",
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
              /*GestureDetector(
                onTap: _playAudio,
                child: Icon(
                  Icons.volume_up_outlined,
                  color: ArgonColors.primary,
                  size: 40.sp,
                ),
              ),

               */
              if(!showPlayer)
                GestureDetector(
                  onTap: (){
                    print(widget.currentFilePath);
                    setState(() {
                      showPlayer=true;
                    });
                  },
                  child: Icon(
                    Icons.volume_up_outlined,
                    color: ArgonColors.black,
                    size: 42.sp,
                  ),
                ),
              if(showPlayer)
                AudioPlayerWidget(filePath:widget.currentFilePath ?? ""),
              SizedBox(height: 10.sp),
              if(showAnalysedNoteSummary)
                Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionTitle(
                      'Transcribed Notes',
                    ),
                    //SizedBox(height: 10.h,),
                    Text(
                      widget.tokenResponse?.sData?.transcribedAudio ?? '',
                      style: TextStyle(
                        fontSize: 12.sp,
                      ),
                    ),
                    SectionTitle(
                      "Total Usage Time",

                    ),
                    // SizedBox(height: 10.sp),
                    Text(
                      widget.audioLength ?? "",
                      style: TextStyle(
                        fontSize: 12.0.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white, // Set text color to white
                        backgroundColor:
                        Colors.black, // Set background color to black
                      ),
                    ),
                    SectionTitle(
                      "File Size",
                    ),
                    // SizedBox(height: 10.sp),
                    Text(
                      getFileSize(widget.currentFilePath!),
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
                  if(isExpand)
                    SizedBox(width: 8.sp),
                  if(isExpand)
                    GestureDetector(
                      onTap: (){
                        setState(() {
                          showAnalysedNoteSummary=!showAnalysedNoteSummary;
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


              if(!isExpand)
                TextButton(
                  style: TextButton.styleFrom(
                    backgroundColor: Colors.orangeAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero, // No border radius
                    ),
                  ),

                  onPressed: (){
                    setState(() {
                      isExpand=true;
                    });
                  },
                  child: Text('View',style: TextStyle(fontWeight: FontWeight.bold),),
                ),
              if (isExpand) ...[


                SectionTitle("Chief Complaints"),
                //BulletList(["Headache (2 days)", "Sore throat (2 days)", "Fever (2 days)"]),
                BulletList(widget.tokenResponse!.sData!.analyzedData!.chiefComplaints?.map((c) => "${c.complaint} (${c.duration} ${c.unit})").toList() ?? []),


                SectionTitle("Vitals"),
                VitalsTable(vital:widget.tokenResponse!.sData!.analyzedData!.vital ?? null,),

                SectionTitle("Provisional Diagnosis"),
                InfoCard(widget.tokenResponse!.sData!.analyzedData!.provisionalDiagnosis ?? ""),

                SectionTitle("Recommendations"),
                BulletList(widget.tokenResponse!.sData!.analyzedData!.recommendations ?? []),

                SectionTitle("Advice"),
                InfoCard(widget.tokenResponse!.sData!.analyzedData!.advice ?? ""),


                SectionTitle("Follow-Up"),
                InfoCard("Date : ${widget.tokenResponse!.sData!.analyzedData!.followUp!.followUpDate ?? ""}\nInstructions : ${widget.tokenResponse!.sData!.analyzedData!.followUp!.instructions ?? ""}"),

                SectionTitle("Drug List"),
                DrugTable(prescriptions: widget.tokenResponse!.sData!.analyzedData!.prescription ?? [],),
                SizedBox(height: 20.sp,),

              ]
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
        style:  TextStyle(fontSize: 14.sp, fontWeight: FontWeight.bold),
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

      child: Text(text, style:  TextStyle(fontSize: 12.sp)),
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
              Expanded(child: Text(item, style:  TextStyle(fontSize: 12.sp))),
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
            _buildVitalsRow(["${vital!.temp!.value ?? 0} ${vital!.temp!.unit ?? ""}",
              "${vital!.bp!.systolic ?? 0}/${vital!.bp!.diastolic ?? 0} ${vital!.bp!.unit ?? ""}",
              "--",
              "${vital!.spo2!.value ?? "--"} ${vital!.spo2!.unit ?? ""}",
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

