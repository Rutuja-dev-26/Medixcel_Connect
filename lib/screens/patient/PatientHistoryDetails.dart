import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:intl/intl.dart';
import 'package:open_filex/open_filex.dart';
import 'package:outpatient_department/Controller/get_patient_appoinment_controller.dart';
import 'package:outpatient_department/Model/Appointment/GetAppointmentData.dart';
import 'package:outpatient_department/Model/Appointment/getPatientAppointments.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/searchbar.dart';

class PatientHistoryDetails extends StatefulWidget {
  final GetAppointment? appointment;

  const PatientHistoryDetails({super.key, required this.appointment});

  @override
  State<PatientHistoryDetails> createState() => _PatientHistoryDetailsState();
}

class _PatientHistoryDetailsState extends State<PatientHistoryDetails> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  final List<Map<String, String>> drugData = [];
  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  bool searchFlag = false;
  final box = GetStorage();
  late final GetAppointment? appointment;

  @override
  void initState() {
    super.initState();
    filteredPatientData = Constant.samplePatientData;
    _searchPatientController.addListener(_filterAppointments);
    _fetchGetAppointmentData();
  }

  AppointmentData? getAppointmentData;
  Future<void> _fetchGetAppointmentData() async {
    if (await Utils.isConnected()) {
      try{
        Utils.onLoading(context);
        final controller = GetPatientAppointmentsController();
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
        SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;
        String appointmentId = widget.appointment?.appointmentId ?? "";

        final response = await controller.getAppointmentData(appointmentId, token);
        print('GetAppointmentData: ${response?.data}');

        if (response != null && response.statusCode == 200) {
          final result = GetAppointmentData.fromJson(response.data);
          setState(() {
            getAppointmentData = result.sData?.appointmentData;

            if((getAppointmentData?.helpers?.vitals != null && getAppointmentData!.helpers!.vitals!.isNotEmpty)){
              String createddate = getAppointmentData!.helpers!.vitals?.last.createdAt??'';
              String cleanedCreatedDate = createddate.contains('01-01-1970 05:30:00')
                  ? createddate.replaceAll('01-01-1970 05:30:00', '').trim()
                  : createddate;
              getAppointmentData!.helpers!.vitals?.last.createdAt = cleanedCreatedDate;
            }

          });
        }
      }
      catch(e){}
      finally{
        Navigator.pop(context);
      }

    }
    else {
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
  void openBase64PDF(String base64String,String patientID) async {
    try {
      Uint8List bytes = base64Decode(base64String);
      Directory tempDir = await getTemporaryDirectory();
      String timestamp = DateFormat('dd_MM_yyyy_HHmmss').format(DateTime.now());
      String filePath = '${tempDir.path}/${patientID}_${timestamp}.pdf';
      print("File Path $filePath");
      File pdfFile = File(filePath);
      await pdfFile.writeAsBytes(bytes);
      if (await pdfFile.exists()) {
        await OpenFilex.open(filePath);
      } else {
        debugPrint("Error: PDF file not found");
        Utils.showToastMessage("Failed to open PDF");
      }
    } catch (e) {
      debugPrint("Error opening PDF: $e");
      Utils.showToastMessage("Failed to open PDF");
    }
  }

  void showBase64Image(BuildContext context, String base64String) async {
    Uint8List bytes;

    try {
      bytes = base64Decode(base64String);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid base64 data")),
      );
      return;
    }

    // 🔍 Detect if file is PDF using header bytes
    bool isPdf = bytes.length > 4 &&
        bytes[0] == 0x25 && // '%'
        bytes[1] == 0x50 && // 'P'
        bytes[2] == 0x44 && // 'D'
        bytes[3] == 0x46;   // 'F'

    if (isPdf) {
      // Save PDF to temp file so PDFView can read it
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/temp.pdf');
      await file.writeAsBytes(bytes);

      // 📄 Show PDF in dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Dialog(
            backgroundColor: Colors.white,
            insetPadding: EdgeInsets.zero,
            child: Stack(
              children: [
                PDFView(
                  filePath: file.path,
                  enableSwipe: true,
                  swipeHorizontal: true,
                  autoSpacing: true,
                  pageFling: true,
                ),
                Positioned(
                  top: 40,
                  right: 20,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.black, size: 30),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          );
        },
      );
    } else {
      // 🖼 Show image
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return Dialog(
            backgroundColor: Colors.white,
            insetPadding: EdgeInsets.zero,
            child: Stack(
              children: [
                Positioned.fill(
                  child: InteractiveViewer(
                    panEnabled: true,
                    boundaryMargin: const EdgeInsets.all(20),
                    minScale: 0.5,
                    maxScale: 3.0,
                    child: Image.memory(
                      bytes,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Text(
                            "Invalid image or unsupported file format",
                            style: TextStyle(color: Colors.red),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                Positioned(
                  top: 40,
                  right: 20,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: Colors.black, size: 30),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ],
            ),
          );
        },
      );
    }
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
      body: Stack(
        children: [
          Container(
            color: ArgonColors.white,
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
                          _searchPatientController.text = appointment?.name ?? '';
                        });
                      },
                      onCloseButtonClick: (bool? value) {
                        setState(() {
                          searchFlag = value!;
                        });
                      },
                    ),
                  SingleChildScrollView(
                    padding: EdgeInsets.all(12.0),
                    child: Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Consultation Details Section
                        //  if (getAppointmentData?.iScheduleID != null)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    "${localText.consultationDetails}: ${getAppointmentData?.iScheduleID??''}",
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: ArgonColors.primary,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: Icon(Icons.picture_as_pdf, color: Colors.black, size: 20),
                                  onPressed: () {
                                    String? base64String = getAppointmentData?.iServiceReportBase64;

                                    if (base64String != null && base64String.isNotEmpty) {
                                      openBase64PDF(base64String,getAppointmentData!.patientDetails?.sPatientNo ?? "");
                                    } else {
                                      Utils.showToastMessage(localText.noDocumentFound);
                                    }

                                  },
                                ),
                              ],
                            ),
                          if (getAppointmentData?.iScheduleID != null)
                            Divider(color: ArgonColors.border, thickness: 1),
                          if (getAppointmentData?.iScheduleID != null)
                            SizedBox(height: 16.h),
                          // Clinic Name Section
                          if (getAppointmentData?.clinicDetails?.clinicName != null)
                            _buildSectionHeader(getAppointmentData?.clinicDetails?.clinicName ?? ""),
                          if (getAppointmentData?.clinicDetails?.clinicName != null)
                            SizedBox(height: 16.h),
                          // Visit Date Section
                          if (getAppointmentData?.scheduleDetails?.dScheduleDate != null)
                            _buildRowDetails("${localText.visitDate}", getAppointmentData?.scheduleDetails?.dScheduleDate ?? ""),
                          if (getAppointmentData?.scheduleDetails?.dScheduleDate != null)
                            SizedBox(height: 16.h),
                          // Patient Section
                          if (getAppointmentData?.patientDetails?.sPatientName != null)
                            _buildRowDetails("${localText.patients}:", getAppointmentData?.patientDetails?.sPatientName ?? ""),
                          if (getAppointmentData?.patientDetails?.sPatientName != null)
                            _buildRowDetails("${localText.service}:", getAppointmentData?.serviceDetails?.serviceName ?? ""),
                          if (getAppointmentData?.patientDetails?.sPatientName != null)
                            SizedBox(height: 16.h),
                          if (getAppointmentData?.helpers?.attachments != null && getAppointmentData!.helpers!.attachments!.isNotEmpty)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionHeader(localText.attachments),
                                for (var attachment in getAppointmentData!.helpers!.attachments!)
                                  Row(
                                    children: [
                                      Text(
                                        attachment.description ?? "",
                                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.remove_red_eye,
                                          color: ArgonColors.primary,
                                        ),
                                        onPressed: () {
                                          String? base64String = attachment.base64;

                                          if (base64String != null && base64String.isNotEmpty) {
                                            showBase64Image(context, base64String);
                                          } else {
                                            Utils.showToastMessage(localText.noImageFound);
                                          }
                                        },
                                      )
                                    ],
                                  ),
                              ],
                            ),


                          SizedBox(height: 16.h),

                          // Complaints Section
                          if (getAppointmentData?.helpers?.complaints?.isNotEmpty ?? false)
                            _buildComplaintsSection(),
                          if (getAppointmentData?.helpers?.complaints?.isNotEmpty ?? false)

                            SizedBox(height: 16.h),

                          // Vitals Section
                          if (getAppointmentData?.helpers?.vitals != null && getAppointmentData!.helpers!.vitals!.isNotEmpty)
                            _buildSectionHeader(localText.vitals),
                          if (getAppointmentData?.helpers?.vitals != null && getAppointmentData!.helpers!.vitals!.isNotEmpty)
                            SizedBox(height: 8.h),
                          if (getAppointmentData?.helpers?.vitals != null && getAppointmentData!.helpers!.vitals!.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.all(6.w),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Table(
                                  border: TableBorder(
                                    horizontalInside: BorderSide(color: ArgonColors.border, width: 1),
                                  ),
                                  columnWidths: const <int, TableColumnWidth>{
                                    0: FixedColumnWidth(160),
                                    1: FixedColumnWidth(160),
                                  },
                                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                                  children: [
                                    // Table Header
                                    TableRow(
                                      children: [
                                        _buildTableCell(localText.vitalName, isHeader: true),
                                        _buildTableCell(
                                          (getAppointmentData?.helpers?.vitals != null &&
                                              getAppointmentData!.helpers!.vitals!.isNotEmpty)
                                              ? (getAppointmentData!.helpers!.vitals?.last.createdAt ?? '')
                                              : '',
                                          isHeader: true,
                                        ),
                                      ],
                                    ),
                                    // Table Content
                                    ...?getAppointmentData?.helpers?.vitals?[0].vitals?.map((vital) {
                                      String value = vital.fields!
                                          .map((field) {
                                        return "${field.value ?? ''} ${field.fieldUnit ?? ''}".trim();
                                      })
                                          .join(" ");
                                      return _buildTableRow(vital.vitalName ?? localText.unknownVital, value);
                                    }).toList(),
                                  ],
                                ),
                              ),
                            ),
                          if (getAppointmentData?.helpers?.vitals == null ||
                              getAppointmentData!.helpers!.vitals!.isEmpty)
                            SizedBox.shrink(),

                          // Doctor Notes Section
                          SizedBox(height: 16.h),
                          (getAppointmentData?.helpers?.doctorNotes != null &&
                              getAppointmentData!.helpers!.doctorNotes!.isNotEmpty)
                              ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeader(localText.doctorNotes),
                              SizedBox(height: 4.h),
                              _buildDoctorNotes(getAppointmentData!.helpers!.doctorNotes),
                            ],
                          )
                              : SizedBox.shrink(),
                          // Prescription Section
                          if (getAppointmentData?.helpers?.prescription?.items != null &&
                              getAppointmentData!.helpers!.prescription!.items!.isNotEmpty)
                            _buildSectionHeader(localText.prescription),
                          if (getAppointmentData?.helpers?.prescription?.items != null &&
                              getAppointmentData!.helpers!.prescription!.items!.isNotEmpty)
                            SizedBox(height: 8.h),
                          if (getAppointmentData?.helpers?.prescription?.items != null &&
                              getAppointmentData!.helpers!.prescription!.items!.isNotEmpty)
                            Padding(
                              padding: EdgeInsets.all(6.0),
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Table Header
                                    Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            SizedBox(
                                              width: 170,
                                              child: Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Text(
                                                  localText.drugNameStrengthFormulation,
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12.0,
                                                  ),
                                                  textAlign: TextAlign.start,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 90,
                                              child: Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Text(
                                                  localText.dosageFrequency,
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12.0,
                                                  ),
                                                  textAlign: TextAlign.start,
                                                ),
                                              ),
                                            ),
                                            SizedBox(
                                              width: 80,
                                              child: Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Text(
                                                  localText.days,
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12.0,
                                                  ),
                                                  textAlign: TextAlign.start,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Divider(color: Colors.grey, thickness: 1),
                                      ],
                                    ),
                                    // Table Content
                                    ...?getAppointmentData?.helpers?.prescription?.items?.map((drug) {
                                      return Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          SizedBox(
                                            width: 170,
                                            child: Padding(
                                              padding: EdgeInsets.all(8.0),
                                              child: Text( _buildDrugDisplayString(drug)
                                                /*"${drug.drugName} (${drug.genericName}) [${drug.strength} - ${drug.formulationName}]"*/,
                                                style: TextStyle(
                                                  fontSize: 12.0,
                                                  color: Colors.grey.shade600,
                                                ),
                                                textAlign: TextAlign.start,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 90,
                                            child: Padding(
                                              padding: EdgeInsets.all(8.0),
                                              child: Text(
                                                "${drug.dosage} ${drug.frequencyName ?? ''}",
                                                style: TextStyle(
                                                  fontSize: 12.0,
                                                  color: Colors.grey.shade600,
                                                ),
                                                textAlign: TextAlign.start,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 80,
                                            child: Padding(
                                              padding: EdgeInsets.all(8.0),
                                              child: Text(
                                                drug.noOfDays ?? '-',
                                                style: TextStyle(
                                                  fontSize: 12.0,
                                                  color: Colors.grey.shade600,
                                                ),
                                                textAlign: TextAlign.start,
                                              ),
                                            ),
                                          ),
                                        ],
                                      );
                                    }).toList(),
                                  ],
                                ),
                              ),
                            ),
                          if (getAppointmentData?.helpers?.prescription?.items == null ||
                              getAppointmentData!.helpers!.prescription!.items!.isEmpty)
                            SizedBox.shrink(),

                          // Diagnosis Section
                          SizedBox(height: 16.h),
                          (getAppointmentData?.helpers?.diagnosis != null &&
                              (getAppointmentData!.helpers!.diagnosis!.provisionalDiagnosis != null ||
                                  (getAppointmentData!.helpers!.diagnosis!.icd10Codes?.isNotEmpty ?? false)))
                              ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeader(localText.diagnosis),
                              SizedBox(height: 8.h),
                              _buildDetails(
                                [
                                  if (getAppointmentData!.helpers!.diagnosis!.provisionalDiagnosis != null)
                                    "${localText.provisionalDiagnosis}: ${getAppointmentData!.helpers!.diagnosis!.provisionalDiagnosis}",
                                  if (getAppointmentData!.helpers!.diagnosis!.icd10Codes?.isNotEmpty ?? false)
                                    getAppointmentData!.helpers!.diagnosis!.icd10Codes!
                                        .map((icd) => "ICD10: ${icd.code}: ${icd.text}")
                                        .join("\n"),
                                ].join("\n"),
                              ),
                            ],
                          )
                              : SizedBox.shrink(),

                          // Recommendations Section
                          SizedBox(height: 16.h),
                          getAppointmentData?.helpers?.recommendations?.any((rec) => rec.serviceName != null) == true
                              ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeader(localText.recommendations),
                              SizedBox(height: 8.h),
                              _buildDetails(
                                getAppointmentData!.helpers!.recommendations!
                                    .map((rec) => (rec.serviceName != null && rec.serviceName!.trim().isNotEmpty)
                                    ? rec.serviceName!
                                    : localText.na)
                                    .join(", "),
                              ),
                            ],
                          )
                              : SizedBox.shrink(),

                          // Follow-up Section
                          SizedBox(height: 16.h),
                          (getAppointmentData?.helpers?.followup != null &&
                              (getAppointmentData!.helpers!.followup!.date != null ||
                                  (getAppointmentData!.helpers!.followup!.instruction?.trim().isNotEmpty ?? false)))
                              ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildSectionHeader(localText.followUp),
                              SizedBox(height: 8.h),
                              _buildDetails(
                                [
                                  getAppointmentData!.helpers!.followup!.date != '01-01-0001' ? getAppointmentData!.helpers!.followup!.date : '',
                                  //getAppointmentData!.helpers!.followup!.date ?? 'N/A',
                                  getAppointmentData!.helpers!.followup!.instruction?.trim().isNotEmpty == true
                                      ? getAppointmentData!.helpers!.followup!.instruction!
                                      : 'N/A',
                                ].join("\n"),
                              ),
                            ],
                          )
                              : SizedBox.shrink(),

                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildSectionHeader(String title) {
    return Text(
      title,
        style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: ArgonColors.black)
      /*style: TextStyle(
        fontSize: 13.sp,
        fontWeight: FontWeight.bold,
        color: ArgonColors.black,
      ),*/
    );
  }

  Widget _buildRowDetails(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SizedBox(
          width: 170,
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: ArgonColors.black,
            ),
          ),
        ),
      ],
    );
  }
  Widget _buildComplaintsSection() {
    final localText = AppLocalizations.of(context)!;

    final complaints= getAppointmentData?.helpers?.complaints;

    var filteredComplaints = [];
    if (complaints != null && complaints.isNotEmpty)
      {
        filteredComplaints = getAppointmentData?.helpers?.complaints
            ?.map((c) => c.text ?? localText.unknownComplaint)
            .toSet()
            .toList() ??
            [];
      }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(localText.complaints),
        SizedBox(height: 8.h),
        (filteredComplaints != null && filteredComplaints.isNotEmpty)
            ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: filteredComplaints.map((complaint) {
           // final text = complaint.text?.trim() ?? '';
           // final days = complaint.days?.trim();

            return _buildComplaintDetails(
              complaint/*
              (days != null && days.isNotEmpty) ? "$days day(s)" : '',*/
            );
          }).toList(),
        )
            : Text('N/A',style: TextStyle(fontSize: 12),),
      ],
    );
  }

  String _buildDrugDisplayString(dynamic drug) {
    final name = drug.drugName?.trim() ?? '';
    final generic = drug.genericName?.trim();
    final strength = drug.strength?.trim();
    final formulation = drug.formulationName?.trim();

    final genericPart = (generic != null && generic.isNotEmpty) ? " ($generic)" : "";
    final strengthPart = (strength != null && strength.isNotEmpty) ? strength : "";
    final formulationPart = (formulation != null && formulation.isNotEmpty) ? formulation : "";

    String squareBracketPart = "";
    if (strengthPart.isNotEmpty && formulationPart.isNotEmpty) {
      squareBracketPart = " [$strengthPart - $formulationPart]";
    } else if (strengthPart.isNotEmpty || formulationPart.isNotEmpty) {
      squareBracketPart = " [${[strengthPart, formulationPart].where((s) => s.isNotEmpty).join(' ')}]";
    }

    return "$name$genericPart$squareBracketPart";
  }

  Widget _buildComplaintDetails(String complaint/*, String duration*/) {
    final displayText = [complaint]
        .where((text) => text.trim().isNotEmpty)
        .join(" --> ");

    return displayText.isNotEmpty
        ? Text(
      displayText,
      style: TextStyle(
        fontSize: 12,
        color: Colors.grey.shade600,
      ),
    )
        : SizedBox.shrink(); // Hide if no valid content
  }


  // Function to remove HTML tags and return plain text
  String stripHtmlTags(String htmlText) {
    final RegExp exp = RegExp(r'<[^>]*>');
    return htmlText.replaceAll(exp, '');
  }

// Displaying doctor notes
  Widget _buildDoctorNotes(String? htmlContent) {
    final localText = AppLocalizations.of(context)!;

    return Padding(
      padding: EdgeInsets.all(8.0),
      child: htmlContent != null
          ? Text(
        stripHtmlTags(htmlContent),
        style: TextStyle(fontSize: 12, color: Colors.black),
      )
          : Text(
        localText.noDoctorNotesAvailable,
        style: TextStyle(fontSize: 12, color: Colors.grey),
      ),
    );
  }

  Widget _buildDetails(String details) {
    return Text(
      "$details",
      style: TextStyle(
        fontSize: 12,

        color: Colors.grey.shade600,
      ),
    );
  }

  TableRow _buildTableRow(String date, String patient) {
    return TableRow(
      children: [
        _buildTableCell(date),
        _buildTableCell(patient),
      ],
    );
  }

  Widget _buildTableCell(String content, {bool isHeader = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 8.w),
      child: Text(
        content,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
          color: isHeader ? ArgonColors.primary : Colors.black,
        ),
        textAlign: TextAlign.start,
      ),
    );
  }
}
