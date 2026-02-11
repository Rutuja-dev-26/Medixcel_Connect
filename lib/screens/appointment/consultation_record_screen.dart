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

class ConsultationScreen extends StatefulWidget {
  final Appointments appointment;
  final VoiceAnalyserClass? tokenResponse;
  final String? currentFilePath;
  const ConsultationScreen({
    required this.appointment,
    this.tokenResponse,
    this.currentFilePath});

  @override
  State<ConsultationScreen> createState() => _ConsultationScreenState();
}

class _ConsultationScreenState extends State<ConsultationScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  bool searchFlag = false;
  bool isPlaying = false;
  AudioPlayer _audioPlayer = AudioPlayer();
  Future<void> _playAudio() async {
    String? recordedAudioFilePath = widget.currentFilePath;
    if (recordedAudioFilePath != null && File(recordedAudioFilePath!).existsSync()) {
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
  Widget build(BuildContext context) {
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
        onRefresh: (bool value){
          setState(() {
            searchFlag = !searchFlag;
          });
        },
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              color: Colors.white,
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 20.sp),
                    Center(
                      child: GestureDetector(
                        onTap: _playAudio,
                        child: Icon(
                          isPlaying ? Icons.pause : Icons.play_arrow_rounded,
                          color: ArgonColors.primary,
                          size: 82.sp,
                        ),
                      ),
                    ),
                    SizedBox(height: 20.sp),
                    Text(
                      widget.tokenResponse?.sData?.transcribedAudio ?? '',
                      style: TextStyle(
                        fontSize: 16.sp,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
