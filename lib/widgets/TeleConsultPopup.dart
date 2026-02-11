import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/Model/Appointment/GetAppointmentData.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/constants/utils.dart';
import 'package:url_launcher/url_launcher.dart';

import '../l10n/app_localizations.dart';

class TeleConsultPage extends StatefulWidget {
  final AppointmentData appointmentData;
  const TeleConsultPage({super.key, required this.appointmentData});

  @override
  State<TeleConsultPage> createState() => _TeleConsultPageState();
}

class _TeleConsultPageState extends State<TeleConsultPage> {
  List<bool> checklist = [false, false, false, false];
  String? startTime;
  String? addedOn;
  String? iScheduleDuration;
  String? consultationType;
  String? addedBy;
  String? patientConsentStatus;
  String? status;
  String? mStartTime;
  String? mEndTime;

  void _onJoinMeeting() async {
    bool allSelected = checklist.every((item) => item == true);

    if (allSelected) {
      print("All items are selected");

      final url = Uri.parse(widget.appointmentData.scheduleDetails!
          .aScheduleAppointmentData!.first.doctorTeleconsultationUrl!);

      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } else {
      Utils.showToastMessage("Please select all Tele-Consult checklist items");
      print("Please select all Tele-Consult checklist items");
    }
  }

  @override
  void initState() {
    super.initState();

    try {
      String? dateStr = widget.appointmentData.scheduleDetails?.dDBScheduleDate;
      String? timeStr = widget.appointmentData.scheduleDetails?.tScheduleTime;

      startTime = "$dateStr $timeStr";
      addedOn = widget.appointmentData.scheduleDetails?.dtAddedOn;
      iScheduleDuration =
          widget.appointmentData.scheduleDetails?.iScheduleDuration;

       consultationType=widget.appointmentData.scheduleDetails?.aScheduleAppointmentData?.first.teleconsultationInfo?.type;
       addedBy=widget.appointmentData.scheduleDetails?.aScheduleAppointmentData?.first.teleconsultationInfo?.addedBy;
       patientConsentStatus=widget.appointmentData.scheduleDetails?.aScheduleAppointmentData?.first.teleconsultationInfo?.status;
       status=widget.appointmentData.scheduleDetails?.aScheduleAppointmentData?.first.teleconsultationInfo?.status;
       mStartTime=widget.appointmentData.scheduleDetails?.aScheduleAppointmentData?.first.teleconsultationInfo?.startTime;
       mEndTime;
      if (mStartTime != null && mStartTime!.isNotEmpty) {

        // Parse full date + time
        DateTime parsedStart = DateFormat("dd-MM-yyyy hh:mm a").parse(mStartTime!);

        // Set only the time (hh:mm a)
        mStartTime = DateFormat("hh:mm a").format(parsedStart);

        // Add duration
        DateTime newEnd = parsedStart.add(Duration(minutes: int.parse(iScheduleDuration!)));

        // Set end time (hh:mm a)
        mEndTime = DateFormat("hh:mm a").format(newEnd);

        print("StartTime: $mStartTime");
        print("EndTime: $mEndTime");
      }


    } catch (e) {
      print(e);
    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          localText.teleConsultDetails,
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        leading: Container(
          padding: EdgeInsets.all(2.0),
          margin: EdgeInsets.only(left: 16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 4.0,
                spreadRadius: 1.0,
              ),
            ],
          ),
          child: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () {
              Navigator.pop(context);
            },
            iconSize: 20.0,
            color: Colors.black,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _detailRow(
              localText.startTime,
              startTime != null
                  ? DateFormat("dd-MM-yyyy HH:mm a")
                      .format(DateTime.parse(startTime!))
                  : "",
            ),
            _detailRow(localText.duration, "$iScheduleDuration Mins"),
            _detailRow(
                localText.consultationType, consultationType!),
            _detailRow(
              localText.addedOn,
              addedOn != null
                  ? DateFormat("dd-MM-yyyy HH:mm a")
                      .format(DateTime.parse(addedOn!))
                  : "",
            ),
            _detailRow(localText.addedBy, addedBy!),
            _detailRow(localText.patientConsentStatus, patientConsentStatus!),
            _detailRow(localText.status, status!),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localText.join,
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                InkWell(
                  onTap: () => _onJoinMeeting(),
                  child: const Icon(Icons.videocam, size: 26),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              localText.teleConsultChecklist,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            _checkboxItem("Patient eConsent for Tele-consultation", 0),
            _checkboxItem(
                "Announce Doctor's name to Patient before encounter", 1),
            _checkboxItem("Advice on next action", 2),
            _checkboxItem("Take feedback after consultation", 3),
            const SizedBox(height: 20),
            Text(
              localText.meetingHistory,
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            _infoCard(localText.meetingPending),
            const SizedBox(height: 12),
            _detailRow(localText.startTime, mStartTime!),
            Align(
              alignment: Alignment.centerRight,
              child:
                  Icon(Icons.play_arrow, color: ArgonColors.primary, size: 30),
            ),
            _detailRow(localText.endTime, mEndTime!),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              key,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _checkboxItem(String title, int index) {
    return Row(
      children: [
        Checkbox(
          value: checklist[index],
          onChanged: (v) => setState(() => checklist[index] = v!),
        ),
        Expanded(child: Text(title)),
      ],
    );
  }

  Widget _infoCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.lightBlue.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(message),
    );
  }
}
/*
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:outpatient_department/Model/Appointment/GetAppointmentData.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:url_launcher/url_launcher.dart';

class TeleConsultPopup extends StatefulWidget {
  final AppointmentData appointmentData;
  const TeleConsultPopup({super.key, required this.appointmentData});

  @override
  State<TeleConsultPopup> createState() => _TeleConsultPopupState();
}

class _TeleConsultPopupState extends State<TeleConsultPopup> {
  // Checkbox state list
  List<bool> checklist = [false, false, false, false];
  String? startTime;
  String? addedOn;
  String? iScheduleDuration;
  void _onJoinMeeting() async {
    final url = Uri.parse(widget.appointmentData.scheduleDetails!
        .aScheduleAppointmentData!.first.doctorTeleconsultationShortUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    try {
      String? dateStr = widget.appointmentData.scheduleDetails?.dDBScheduleDate;
      String? timeStr = widget.appointmentData.scheduleDetails?.tScheduleTime;

      startTime = "$dateStr $timeStr";

      addedOn = widget.appointmentData.scheduleDetails?.dtAddedOn;

      iScheduleDuration =
          widget.appointmentData.scheduleDetails?.iScheduleDuration;
    } catch (e) {
      print(e);
    }

    setState(() {
      iScheduleDuration;
      startTime;
      addedOn;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Tele-Consult Details",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                )
              ],
            ),
            const SizedBox(height: 10),

            // Details Section
            _detailRow(
                "Start Time",
                DateFormat("dd-MM-yyyy HH:mm a")
                        .format(DateTime.parse(startTime!)) ??
                    ""),
            _detailRow("Duration", "$iScheduleDuration Mins"),
            _detailRow("Consultation Type", "Video Consultation (Google)"),
            _detailRow(
                "Added On",
                DateFormat("dd-MM-yyyy HH:mm a")
                        .format(DateTime.parse(addedOn!)) ??
                    ""),
            _detailRow("Added By", "Sayoni"),
            _detailRow("Patient Consent Status", "Pending"),
            _detailRow("Status", "Pending"),
            const SizedBox(height: 6),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Join",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(width: 15),
                InkWell(
                    onTap: () {
                      _onJoinMeeting();
                    },
                    child: Icon(Icons.videocam, size: 26)),
              ],
            ),
            const SizedBox(height: 20),

            // Checklist Title
            const Text(
              "Tele-Consult Checklist",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),

            const SizedBox(height: 10),

            // Checklist Options
            _checkboxItem("Patient eConsent for Tele-consultation", 0),
            _checkboxItem(
                "Announce Doctor's name to Patient before encounter", 1),
            _checkboxItem("Advice on next action", 2),
            _checkboxItem("Take feedback after consultation", 3),

            const SizedBox(height: 20),

            // Meeting History
            const Text(
              "Meeting History",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),

            _infoCard("Meeting is still pending!"),
            const SizedBox(height: 12),

            _detailRow("Start Time", ""),

            Align(
              alignment: Alignment.centerRight,
              child: Icon(
                Icons.play_arrow,
                color: ArgonColors.primary,
                size: 30,
              ),
            ),

            _detailRow("End Time", ""),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              key,
              style: const TextStyle(fontWeight: FontWeight.bold),
              textAlign: TextAlign.left,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _checkboxItem(String title, int index) {
    return Row(
      children: [
        Checkbox(
          value: checklist[index],
          onChanged: (v) {
            setState(() {
              checklist[index] = v!;
            });
          },
        ),
        Expanded(child: Text(title)),
      ],
    );
  }

  Widget _infoCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.lightBlue.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(message),
    );
  }
}
*/
