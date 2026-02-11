import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/screens/about/self_help_screen.dart';
import '../../Model/Appointment/GetAppointments.dart';
import '../../constants/Constant.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/searchbar.dart';

class ScanAndShareScreen extends StatefulWidget {
  const ScanAndShareScreen({super.key});

  @override
  _ScanAndShareScreenState createState() => _ScanAndShareScreenState();
}

class _ScanAndShareScreenState extends State<ScanAndShareScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;

  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  bool searchFlag = false;
  String? hipId;

  @override
  void initState() {
    super.initState();
    filteredPatientData = Constant.samplePatientData;
    _searchPatientController.addListener(_filterAppointments);
    _loadClinicDetails();
  }

  void _loadClinicDetails() async {
    await Future.delayed(Duration(milliseconds: 500));
    setState(() {
      // hipId = 'IN2710002019';
      hipId = Constant.selectedHipId;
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

  @override
  void dispose() {
    _searchPatientController.removeListener(_filterAppointments);
    _searchPatientController.dispose();
    super.dispose();
  }

  String? getQrUrl() {
    if (hipId != null && hipId!.isNotEmpty) {
      return "https://phr.abdm.gov.in/share-profile?hip-id=$hipId";
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return Scaffold(
      drawerEnableOpenDragGesture: false,
/*
      backgroundColor: Colors.white,
*/
      key: _scaffoldKey,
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
      backgroundColor: ArgonColors.primary,
      drawer: ArgonDrawer(currentPage: localText.scanAndShare),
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
              onCloseButtonClick: (bool? value) {
                setState(() {
                  searchFlag = value!;
                });
              },
            ),
          Expanded(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Center(
                    child: getQrUrl() != null
                        ? Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              QrImageView(
                                data: getQrUrl()!,
                                version: QrVersions.auto,
                                size: 250.0,
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Scan to Share Profile',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: ArgonColors.text,
                                ),
                              ),
                            ],
                          )
                        : const Text(
                            'DHIS is yet to implement',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: ArgonColors.border,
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
}
