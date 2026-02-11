import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:outpatient_department/constants/utils.dart';

import '../Controller/search_patient_controller.dart';
import '../Model/Appointment/GetAppointments.dart';
import '../Model/clinic/select_clinic_response.dart';
import '../Model/patient/search_patient.dart';
import '../constants/Constant.dart';
import '../constants/Theme.dart';
import '../l10n/app_localizations.dart';
import '../screens/patient/patientList_screen.dart';
import '../screens/patient/patient_history_screen.dart';

class SearchAppointmentWidget extends StatefulWidget {
  final Function(Appointments?) onAppointmentSelected;
  final Function(bool) onCloseButtonClick;
  TextEditingController searchController;
  final List<Appointments> filteredAppointments;
  final Appointments? selectedAppointment;

  SearchAppointmentWidget({
    Key? key,
    required this.onAppointmentSelected,
    required this.onCloseButtonClick,
    required this.searchController,
    required this.filteredAppointments,
    this.selectedAppointment,
  }) : super(key: key);

  @override
  _SearchAppointmentWidgetState createState() =>
      _SearchAppointmentWidgetState();
}

class _SearchAppointmentWidgetState extends State<SearchAppointmentWidget> {
  final box = GetStorage();
  String? token;
  List<Patients> _patientsList = [];
  Patients? selectedAppointment;
  bool _isLoading = false;
  bool _noData = false;

  // Overlay fields
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  FocusNode _focusNode = FocusNode();
  bool _overlayShown = false;
  final GlobalKey _searchFieldKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    widget.searchController.addListener(_onSearchChanged);

    _focusNode.addListener(() {
      if (!_focusNode.hasFocus) {
        _removeOverlay();
      } else {
        if (widget.searchController.text.isNotEmpty || _isLoading || _noData) {
          _showOverlay();
        }
      }
    });
  }

  void _onSearchChanged() {
    if (widget.searchController.text.isNotEmpty) {
      _fetchToken();

      if (_focusNode.hasFocus) _showOverlay();
    } else {
      _removeOverlay();
      setState(() {
        _patientsList = [];
        _noData = false;
        _isLoading = false;
      });
    }
  }

  void _fetchToken() {
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    if (clinicResponse != null) {
      SelectClinicResponse selectClinicResponse =
          SelectClinicResponse.fromJson(json.decode(clinicResponse));
      token = selectClinicResponse.sData!.sAuthToken!;
      _searchPatient(widget.searchController.text);
    }
  }

  Future<void> _searchPatient(String keyword) async {
    if (token == null) return;

    try {
      setState(() {
        _isLoading = true;
        _noData = false;
      });

      var jsonData = {"keyword": keyword};

      SearchPatientController searchPatientController =
          SearchPatientController();
      Response? response =
          await searchPatientController.SearchPatient(jsonData, token);

      if (response != null && response.statusCode == 200) {
        SearchPatient searchPatient = SearchPatient.fromJson(response.data);

        setState(() {
          _patientsList = searchPatient.sData?.patients ?? [];
          _noData = _patientsList.isEmpty;
        });
      } else {
        setState(() {
          _patientsList = [];
          _noData = true;
        });
      }
    } catch (e) {
      setState(() {
        _patientsList = [];
        _noData = true;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });

      if (_focusNode.hasFocus) _showOverlay();
    }
  }

  // OVERLAY FUNCTIONS
  void _showOverlay() {
    if (_overlayShown) {
      _overlayEntry?.markNeedsBuild();
      return;
    }

    _overlayEntry = _createOverlayEntry();
    Overlay.of(context)?.insert(_overlayEntry!);
    _overlayShown = true;
  }

  void _removeOverlay() {
    if (!_overlayShown) return;
    _overlayEntry?.remove();
    _overlayEntry = null;
    _overlayShown = false;
  }

  OverlayEntry _createOverlayEntry() {
    // SAFELY get render box from search field
    RenderBox? renderBox =
        _searchFieldKey.currentContext?.findRenderObject() as RenderBox?;

    final size =
        renderBox?.size ?? const Size(350, 60); // fallback to avoid crash

    return OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            // FULL SCREEN CLICK AREA (transparent)
            GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: () {
                _removeOverlay();
                FocusScope.of(context).unfocus();
              },
              child: Container(color: Colors.transparent),
            ),
            Positioned(
              //width: size.width - 32,
              width: size.width,

              child: CompositedTransformFollower(
                link: _layerLink,
                showWhenUnlinked: false,
                offset: Offset(0, size.height + 6),

                //offset: Offset(16, size.height + 10), // dynamically use height
                child: Material(
                  elevation: 4,
                  borderRadius: BorderRadius.circular(12),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: _isLoading
                        ? Center(
                            heightFactor: 3,
                            child: SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: ArgonColors.blueApp,
                              ),
                            ),
                          )
                        : (_noData
                            ? const SizedBox(
                                height: 60,
                                child: Center(
                                  child: Text(
                                    "No record found",
                                    style: TextStyle(
                                      color: Colors.grey,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              )
                            : ListView.separated(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                itemCount: _patientsList.length,
                                separatorBuilder: (_, __) => Padding(
                                  padding:
                                      const EdgeInsets.symmetric(horizontal: 8),
                                  child: Container(
                                    height: 1,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.grey.shade200,
                                          Colors.grey.shade400,
                                          Colors.grey.shade200,
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                itemBuilder: (context, index) {
                                  final patient = _patientsList[index];

                                  String genderAge = '';

                                  if ((patient.gender != null &&
                                          patient.gender!.isNotEmpty) ||
                                      (patient.age != null &&
                                          patient.age.toString() != "0")) {
                                    int age = int.tryParse((patient.age ?? '0')
                                                    .length >
                                                3
                                            ? (patient.age ?? '0').substring(
                                                (patient.age ?? '0').length - 3)
                                            : (patient.age ?? '0')) ??
                                        0;

                                    patient.age = age.toString();

                                    genderAge =
                                        '- ${(patient.gender != null && patient.gender!.isNotEmpty) ? patient.gender!.substring(0, 1) : ''}'
                                        '${((patient.gender != null && patient.gender!.isNotEmpty) && (patient.age != null && patient.age.toString() != '' && patient.age.toString() != '0')) ? '/' : ''}'
                                        '${(patient.age != null && patient.age.toString() != '' && patient.age.toString() != '0') ? patient.age : ''}'
                                        '${patient.ageType == 'Years' ? '' : patient.ageType ?? ''}';
                                  }

                                  return ListTile(
                                    title: Text(
                                      "${Utils.toCamelCase(patient.patientName ?? '')} $genderAge",
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12),
                                    ),
                                    subtitle: Text(
                                      Utils.searchPatientDropdown(patient),
                                      style: const TextStyle(
                                          fontWeight: FontWeight.normal,
                                          fontSize: 12),
                                    ),
                                    onTap: () {
                                      String name = Utils.toCamelCase(
                                          patient.patientName ?? '');

                                      widget.searchController.text = name;
                                      _removeOverlay();

                                      var appVal = Appointments(
                                        name: name,
                                        gender: patient.gender ?? '',
                                        patientId:
                                            int.parse(patient.patientId ?? '0'),
                                        ageType: "Years",
                                        age: num.parse(patient.age ?? '0'),
                                        mobile: patient.mobile ?? '',
                                        abha_address: patient.abhaAddress ?? '',
                                      );

                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => PatientHistoryScreen(
                                              appointment: appVal),
                                        ),
                                      );
                                    },
                                  );
                                },
                              )),
                  ),
                ),
              ),
            )
          ],
        );
      },
    );
  }

  void _onSearchTap() {
    if (widget.searchController.text.isNotEmpty) {
      _searchPatient(widget.searchController.text);
    } else {
      Utils.showToastMessage('Enter Patient Name, mobile, ABHA');
    }
  }

  void _clearSearch() {
    _removeOverlay();
    setState(() {
      Constant.searchFlag = false;
      widget.onAppointmentSelected(null);
      widget.onCloseButtonClick(false);
      _patientsList = [];
      widget.searchController.text = '';
      _isLoading = false;
      _noData = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    return Container(
      color: ArgonColors.primary,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            Expanded(
              child: CompositedTransformTarget(
                link: _layerLink,
                child: Container(
                  key: _searchFieldKey,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 8,
                        offset: Offset(0, 3),
                      ),
                    ],
                  ),
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: widget.searchController,
                          focusNode: _focusNode,
                          decoration: InputDecoration(
                            hintText: localText.searchPatientName,
                            border: InputBorder.none,
                          ),
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      GestureDetector(
                        onTap: _onSearchTap,
                        child: Icon(Icons.search_outlined,
                            color: ArgonColors.blueApp),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            IconButton(
              icon: Icon(Icons.close, color: Colors.white),
              onPressed: _clearSearch,
            )
          ],
        ),
      ),
    );
  }
}
