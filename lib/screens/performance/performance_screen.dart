import 'dart:convert';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:outpatient_department/Controller/PerformanceController.dart';
import 'package:outpatient_department/Model/Performance/AppointmentStatsResponse.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/Performance/ChartStatsResponse.dart';
import '../../Model/Performance/PatientStatsResponse.dart';
import '../../Model/Performance/RevenueStatsResponse.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/navbar.dart';
import '../../widgets/searchbar.dart';

class PerformanceScreen extends StatefulWidget {
  const PerformanceScreen({super.key});

  @override
  State<PerformanceScreen> createState() => _PerformanceScreenState();
}

late String selectedYear;
late List<String> availableYears;
late String selectedMonth;
late List<String> availableMonths;
final int dailyLogins = 331;
final int monthlyLogins = 54;
final int maxLogins = dailyLogins > monthlyLogins ? dailyLogins : monthlyLogins;
final double scrollAmount = 180.0;

class _PerformanceScreenState extends State<PerformanceScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;

  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  bool searchFlag = false;
  bool graphShowFlag = false;
  bool performanceFlag = true;

  final box = GetStorage();
  AppointmentStats? appointmentStats;
  ChartStats? chartStats;
  PatientStats? patientStats;
  RevenueStats? revenueStats;

  //New graph code
  List<_ChartData> appointmentChartData = [
    _ChartData('Scheduled', 100, 200),
    _ChartData('Started', 150, 250),
    _ChartData('Cancelled', 130, 270),
    _ChartData('Tele consults', 200, 150),
  ];

  List<_ChartData> billChartData = [
    _ChartData('Total\nBilling', 100, 200),
    _ChartData('Payment\nCollected', 150, 250),
    _ChartData('Bills\nPending', 130, 270),
    _ChartData('Pending\nbill amount', 200, 150),
  ];

  List<_ChartData> barChartData = [
    _ChartData('ABHA\nCreated', 100, 200),
    _ChartData('Scan &\nShare', 150, 250),
    _ChartData('ABHA\nLinked\nSchedule', 130, 270),
    _ChartData('ABHA\nLinked\nRecord', 200, 150),
  ];

  List<_PieData> pieChartData = [
    _PieData('Feb 2025', 30, ArgonColors.blueApp),
    _PieData('Jan 2025', 70, ArgonColors.orangeApp),
  ];
  final ScrollController _revenueScrollController = ScrollController();

  void scrollRevenueRight() {
    if (!_revenueScrollController.hasClients) return;

    const double scrollAmount = 200; // scroll step
    double maxScroll = _revenueScrollController.position.maxScrollExtent;
    double newPosition = _revenueScrollController.offset + scrollAmount;

    if (newPosition > maxScroll) newPosition = maxScroll;

    _revenueScrollController.animateTo(
      newPosition,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void scrollRevenueLeft() {
    if (!_revenueScrollController.hasClients) return;

    const double scrollAmount = 200;
    double newPosition = _revenueScrollController.offset - scrollAmount;

    if (newPosition < 0) newPosition = 0;

    _revenueScrollController.animateTo(
      newPosition,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  final ScrollController _patientsScrollController = ScrollController();
  bool _canScrollLeft = false;
  bool _canScrollRight = true;

  void _scrollPatientsLeft() {
    _patientsScrollController.animateTo(
      (_patientsScrollController.offset - 200).clamp(
        0.0,
        _patientsScrollController.position.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _scrollPatientsRight() {
    _patientsScrollController.animateTo(
      (_patientsScrollController.offset + 200).clamp(
        0.0,
        _patientsScrollController.position.maxScrollExtent,
      ),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  void initState() {
    super.initState();
    _patientsScrollController.addListener(() {
      setState(() {
        _canScrollLeft = _patientsScrollController.offset > 0;
        _canScrollRight = _patientsScrollController.offset <
            _patientsScrollController.position.maxScrollExtent;
      });
    });
    _revenueScrollController.addListener(() {
      final maxScroll = _revenueScrollController.position.maxScrollExtent;
      final offset = _revenueScrollController.offset;

      setState(() {
        _canScrollLeft = offset > 0;
        _canScrollRight = offset < maxScroll;
      });
    });
    filteredPatientData = Constant.samplePatientData;
    _searchPatientController.addListener(_filterAppointments);
    _getAppointmentStats();
    _getChartStats();
    _getPatientStats();
    _getRevenueStats();
    int currentMonthIndex = DateTime.now().month;
    List<String> allMonths = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    availableMonths = allMonths.sublist(currentMonthIndex - 1);
    selectedMonth = availableMonths.first;
    int currentYear = DateTime.now().year;
    availableYears =
        List.generate(5, (index) => (currentYear + index).toString());
    selectedYear = availableYears.first;
  }

  Future<void> _getAppointmentStats() async {
    bool _isLoading = true;
    if (await Utils.isConnected()) {
      // Utils.onLoading(context);

      Performancecontroller controller = Performancecontroller();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response = await controller.getAppointmentStats(token);
        print("📦 Raw API Response:");
        print(response);
        if (response != null) {
          AppointmentStatsResponse appointmentStatsResponse =
              AppointmentStatsResponse.fromJson(response.data);

          if (appointmentStatsResponse.sCode == 200) {
            setState(() {
              appointmentStats =
                  appointmentStatsResponse.sData!.appointmentStats;
            });
          } else {
            Utils.showToastMessage('${appointmentStatsResponse.sMessage}');
          }
        } else {
          //Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        //Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        if (_isLoading) {
          //Navigator.pop(context);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _getChartStats() async {
    bool _isLoading = true;

    if (await Utils.isConnected()) {
      Performancecontroller controller = Performancecontroller();

      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response = await controller.getChartStats(token);
        print("📦 Raw API chart Response: ${response?.data}");

        if (response != null && response.data != null) {
          try {
            // Parse safely
            final chartStatsResponse =
                ChartStatsResponse.fromJson(response.data);

            if (chartStatsResponse.sCode == 200) {
              setState(() {
                chartStats = chartStatsResponse.sData?.chartStats;
              });

              print(
                  "✅ appointmentType: ${chartStats?.appointmentType?.map((e) => e.percentage).toList()}");
              print(
                  "✅ timeSpend: ${chartStats?.timeSpend}, type: ${chartStats?.timeSpend.runtimeType}");
            } else {
              Utils.showToastMessage(
                  chartStatsResponse.sMessage ?? "Unknown error");
            }
          } catch (e, st) {
            print("❌ JSON parsing error: $e");
            print(st);
            Utils.showToastMessage("Error while parsing chart stats data");
          }
        } else {
          Utils.showToastMessage("Empty response from server");
        }
      } catch (e, st) {
        print("❌ Exception in _getChartStats: $e");
        print(st);
        Utils.showToastMessage("Something went wrong while fetching stats");
      } finally {
        if (_isLoading) {
          // Close loader if opened
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _getPatientStats() async {
    bool _isLoading = true;
    if (await Utils.isConnected()) {
      //Utils.onLoading(context);

      Performancecontroller controller = Performancecontroller();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response = await controller.getPatientStats(token);

        if (response != null) {
          PatientStatsResponse patientStatsResponse =
              PatientStatsResponse.fromJson(response.data);

          if (patientStatsResponse.sCode == 200) {
            setState(() {
              patientStats = patientStatsResponse!.sData!.patientStats;
            });
          } else {
            Utils.showToastMessage('${patientStatsResponse.sMessage}');
          }
        } else {
          //Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        //Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        if (_isLoading) {
          //Navigator.pop(context);
        }
      }
    } else {
      Utils.showToastMessage(Constant.internetConMsg);
    }
  }

  Future<void> _getRevenueStats() async {
    bool _isLoading = true;
    if (await Utils.isConnected()) {
      //Utils.onLoading(context);

      Performancecontroller controller = Performancecontroller();
      try {
        var clinicResponse = box.read(Constant.clinicTokenResponse);
        SelectClinicResponse selectClinicResponse =
            SelectClinicResponse.fromJson(json.decode(clinicResponse));
        String token = selectClinicResponse.sData!.sAuthToken!;

        final response = await controller.getRevenueStats(token);

        if (response != null) {
          RevenueStatsResponse revenueStatsResponse =
              RevenueStatsResponse.fromJson(response.data);

          if (revenueStatsResponse.sCode == 200) {
            setState(() {
              revenueStats = revenueStatsResponse!.sData!.revenueStats;
            });
          } else {
            Utils.showToastMessage('${revenueStatsResponse.sMessage}');
          }
        } else {
          //Utils.showToastMessage('Something went wrong!');
          print(response);
        }
      } catch (e) {
        //Utils.showToastMessage('Something went wrong!');
        print(e);
      } finally {
        if (_isLoading) {
          //Navigator.pop(context);
        }
      }
    } else {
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
      backgroundColor: ArgonColors.white,
      drawerEnableOpenDragGesture: false,
      drawer: ArgonDrawer(currentPage: Constant.performance),
      body: Container(
          padding: const EdgeInsets.only(top: 0.0),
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
                Container(
                  padding: EdgeInsets.all(16.0),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: 0,
                        ),
                        if (performanceFlag)
                          Column(
                            children: [
                              Text(
                                localText.appointments,
                                //'Appointments',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 20.0),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 1,
                                    child: Container(
                                      height: 125.sp,
                                      // width: 103.sp,
                                      padding: EdgeInsets.all(16.0),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.grey.withOpacity(0.3),
                                            blurRadius: 10.0,
                                            offset: Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            localText.today,
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 30.0),
                                          Text(
                                            appointmentStats?.today ?? "",
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: ArgonColors.green,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    flex: 1,
                                    child: Container(
                                      height: 125.sp,
                                      //width: 103.sp,
                                      padding: EdgeInsets.all(16.0),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.grey.withOpacity(0.3),
                                            blurRadius: 10.0,
                                            offset: Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            localText.currentWeek,
                                            //'Current Week',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 12.0),
                                          Text(
                                            appointmentStats?.week ?? "",
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.amber,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    flex: 1,
                                    child: Container(
                                      height: 125.sp,
                                      // width: 103.sp,
                                      padding: EdgeInsets.all(16.0),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(12.0),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.grey.withOpacity(0.3),
                                            blurRadius: 10.0,
                                            offset: Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            localText.currentMonth,
                                            textAlign: TextAlign.center,
                                            //'Current Month',
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          SizedBox(height: 12.0),
                                          Text(
                                            appointmentStats?.month ?? "",
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.purple,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 10),
                                ],
                              ),
                              SizedBox(height: 20.0),
                              Row(
                                children: [
                                  Text(
                                    localText.revenue,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    localText.currencySymbol,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: Icon(
                                      Icons.chevron_left,
                                      size: 24,
                                      color: _canScrollLeft
                                          ? ArgonColors.black
                                          : Colors.grey.shade300,
                                    ),
                                    onPressed: _canScrollLeft
                                        ? scrollRevenueLeft
                                        : null,
                                  ),
                                  IconButton(
                                    icon: Icon(
                                      Icons.chevron_right,
                                      size: 24,
                                      color: _canScrollRight
                                          ? ArgonColors.black
                                          : Colors.grey.shade300,
                                    ),
                                    onPressed: _canScrollRight
                                        ? scrollRevenueRight
                                        : null,
                                  ),
                                ],
                              ),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                controller: _revenueScrollController,
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          height: 125.sp,
                                          width: 180.sp,
                                          padding: EdgeInsets.all(16.0),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.3),
                                                blurRadius: 10.0,
                                                offset: Offset(0, 5),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                localText.today,
                                                //'Today',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              SizedBox(height: 20.sp),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceEvenly,
                                                children: [
                                                  Column(
                                                    children: [
                                                      Text(
                                                        localText.billed,
                                                        //'Billed',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color:
                                                              Colors.grey[600],
                                                        ),
                                                      ),
                                                      SizedBox(height: 4.0),
                                                      Text(
                                                        (revenueStats?.today
                                                                    ?.billed ??
                                                                "")
                                                            .toString(),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: ArgonColors
                                                              .blueApp,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Column(
                                                    children: [
                                                      Text(
                                                        localText.pending,
                                                        //'Pending',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color:
                                                              Colors.grey[600],
                                                        ),
                                                      ),
                                                      SizedBox(height: 4.0),
                                                      Text(
                                                        (revenueStats?.today
                                                                    ?.pending ??
                                                                "")
                                                            .toString(),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color:
                                                              ArgonColors.green,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Column(
                                                    children: [
                                                      Text(
                                                        localText.collected,
                                                        //'Collected',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color:
                                                              Colors.grey[600],
                                                        ),
                                                      ),
                                                      SizedBox(height: 4.0),
                                                      Text(
                                                        (revenueStats?.today
                                                                    ?.paid ??
                                                                "")
                                                            .toString(),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.red,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        Container(
                                          height: 125.sp,
                                          width: 180.sp,
                                          padding: EdgeInsets.all(16.0),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.3),
                                                blurRadius: 10.0,
                                                offset: Offset(0, 5),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                localText.currentMonth,
                                                //'Current Month',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              SizedBox(height: 20.sp),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceEvenly,
                                                children: [
                                                  Column(
                                                    children: [
                                                      Text(
                                                        localText.billed,
                                                        //'Billed',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color:
                                                              Colors.grey[600],
                                                        ),
                                                      ),
                                                      SizedBox(height: 4.0),
                                                      Text(
                                                        (revenueStats?.month
                                                                    ?.billed ??
                                                                "")
                                                            .toString(),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: ArgonColors
                                                              .blueApp,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Column(
                                                    children: [
                                                      Text(
                                                        localText.pending,
                                                        //'Pending',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color:
                                                              Colors.grey[600],
                                                        ),
                                                      ),
                                                      SizedBox(height: 4.0),
                                                      Text(
                                                        (revenueStats?.month
                                                                    ?.pending ??
                                                                "")
                                                            .toString(),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color:
                                                              ArgonColors.green,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Column(
                                                    children: [
                                                      Text(
                                                        localText.collected,
                                                        //'Collected',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color:
                                                              Colors.grey[600],
                                                        ),
                                                      ),
                                                      SizedBox(height: 4.0),
                                                      Text(
                                                        (revenueStats?.month
                                                                    ?.paid ??
                                                                "")
                                                            .toString(),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.red,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        Container(
                                          height: 125.sp,
                                          width: 150.sp,
                                          padding: EdgeInsets.all(16.0),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.3),
                                                blurRadius: 10.0,
                                                offset: Offset(0, 5),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                localText.yearToDate,
                                                //'Year to Date',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              SizedBox(height: 10.sp),
                                              Text(
                                                (revenueStats?.toDate ?? "")
                                                    .toString(),
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                        height:
                                            20), // Space below the entire row
                                  ],
                                ),
                              ),
                              SizedBox(height: 15.0),
                              Row(
                                children: [
                                  Text(
                                    localText.patients,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const Spacer(),
                                  IconButton(
                                    icon: Icon(Icons.chevron_left,
                                        size: 24,
                                        color: _canScrollLeft
                                            ? Colors.black
                                            : Colors.grey.shade300),
                                    onPressed: _canScrollLeft
                                        ? _scrollPatientsLeft
                                        : null,
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.chevron_right,
                                        size: 24,
                                        color: _canScrollRight
                                            ? Colors.black
                                            : Colors.grey.shade300),
                                    onPressed: _canScrollRight
                                        ? _scrollPatientsRight
                                        : null,
                                  ),
                                ],
                              ),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                controller: _patientsScrollController,
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          height: 150.sp,
                                          width: 150.sp,
                                          padding: EdgeInsets.all(16.0),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.3),
                                                blurRadius: 10.0,
                                                offset: Offset(0, 5),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                localText.currentMonth,
                                                //'Current Month',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              SizedBox(height: 20.sp),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceEvenly,
                                                children: [
                                                  Column(
                                                    children: [
                                                      Text(
                                                        localText.total,
                                                        //'Total',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color:
                                                              Colors.grey[600],
                                                        ),
                                                      ),
                                                      SizedBox(height: 4.0),
                                                      Text(
                                                        (patientStats?.month
                                                                    ?.total ??
                                                                "")
                                                            .toString(),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: ArgonColors
                                                              .blueApp,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Column(
                                                    children: [
                                                      Text(
                                                        localText.newP,
                                                        //'New',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color:
                                                              Colors.grey[600],
                                                        ),
                                                      ),
                                                      SizedBox(height: 4.0),
                                                      Text(
                                                        (patientStats?.month
                                                                    ?.newM ??
                                                                "")
                                                            .toString(),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color:
                                                              ArgonColors.green,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Column(
                                                    children: [
                                                      Text(
                                                        localText.repeat,
                                                        // 'Repeat',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color:
                                                              Colors.grey[600],
                                                        ),
                                                      ),
                                                      SizedBox(height: 4.0),
                                                      Text(
                                                        (patientStats?.month
                                                                    ?.repeat ??
                                                                "")
                                                            .toString(),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          color: Colors.red,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        // Year to Date Container
                                        Container(
                                          height: 150.sp,
                                          width: 150.sp,
                                          padding: EdgeInsets.all(16.0),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.3),
                                                blurRadius: 10.0,
                                                offset: Offset(0, 5),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                localText.yearToDate,
                                                //'Year to Date',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              SizedBox(height: 10.sp),
                                              Text(
                                                (patientStats?.year ?? "")
                                                    .toString(),
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.amber,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        // All Appointments Container
                                        Container(
                                          height: 150.sp,
                                          width: 150.sp,
                                          padding: EdgeInsets.all(16.0),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius:
                                                BorderRadius.circular(12.0),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.3),
                                                blurRadius: 10.0,
                                                offset: Offset(0, 5),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                localText.all,
                                                //'All',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              SizedBox(height: 25.sp),
                                              Text(
                                                (patientStats?.all ?? "")
                                                    .toString(),
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                  color: ArgonColors.green,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(
                                      height: 20,
                                    )
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  Text(
                                    localText.avgPatientLoad,
                                    //'Avg Patient Load',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Spacer(),
                                  Text(
                                    (chartStats?.averagePatientLoad ?? "")
                                        .toString(),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: ArgonColors.blueApp,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16),
                              Column(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(16),
                                    margin: EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.withOpacity(0.2),
                                          spreadRadius: 2,
                                          blurRadius: 6,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: HorizontalComparisonGraph(
                                      title:
                                          '${localText.patients}: ${(chartStats?.averagePatientLoadMonthly ?? "").toString()} (${localText.month}) | ${(chartStats?.averagePatientLoadToDate ?? "").toString()} (${localText.date})',
                                      dailyPercentage: chartStats
                                              ?.averagePatientLoadToDate
                                              ?.toDouble() ??
                                          0.0,
                                      monthlyPercentage: chartStats
                                              ?.averagePatientLoadMonthly
                                              ?.toDouble() ??
                                          0.0,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 20),
                              Row(
                                children: [
                                  Text(
                                    localText.avgPatientWaitTime,
                                    // 'Avg Patient Wait Time',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Spacer(),
                                  Text(
                                    (chartStats?.averageStaffLoad ?? "")
                                        .toString(),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: ArgonColors.blueApp,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16),
                              Column(
                                children: [
                                  Container(
                                      padding: EdgeInsets.all(16),
                                      margin:
                                          EdgeInsets.symmetric(vertical: 10),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.grey.withOpacity(0.2),
                                            spreadRadius: 2,
                                            blurRadius: 6,
                                            offset: Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      child: HorizontalComparisonGraph(
                                        title:
                                            '${localText.mins}: ${(chartStats?.averageStaffLoadMonthly ?? "").toString()} (${localText.month}) | ${(chartStats?.averageStaffLoadToDate ?? "").toString()} (${localText.date})',
                                        dailyPercentage: (chartStats
                                                    ?.averageStaffLoadToDate
                                                    ?.toDouble() ??
                                                0.0)
                                            .clamp(0.0, 100.0),
                                        monthlyPercentage: (chartStats
                                                    ?.averageStaffLoadMonthly
                                                    ?.toDouble() ??
                                                0.0)
                                            .clamp(0.0, 100.0),
                                      )),
                                ],
                              ),
                              Row(
                                children: [
                                  Text(
                                    localText.noOfLogins,
                                    //'No of Logins',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Spacer(),
                                  Text(
                                    (chartStats?.noOfLogins ?? "").toString(),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: ArgonColors.blueApp,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16),
                              Column(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(16),
                                    margin: EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.withOpacity(0.2),
                                          spreadRadius: 2,
                                          blurRadius: 6,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    /////
                                    child: HorizontalComparisonGraph(
                                      title:
                                          '${localText.logins}: ${(chartStats?.noOfLoginsMonthly ?? "").toString()} (${localText.month}) | ${(chartStats?.noOfLoginsToDate ?? "").toString()} (${localText.date})',
                                      dailyPercentage: ((chartStats
                                                      ?.noOfLoginsToDate
                                                      ?.toDouble() ??
                                                  0.0) /
                                              (chartStats?.noOfLogins
                                                      ?.toDouble() ??
                                                  1.0)) *
                                          100,
                                      monthlyPercentage: ((chartStats
                                                      ?.noOfLoginsMonthly
                                                      ?.toDouble() ??
                                                  0.0) /
                                              (chartStats?.noOfLogins
                                                      ?.toDouble() ??
                                                  1.0)) *
                                          100,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 20),
                              Row(
                                children: [
                                  Text(
                                    localText.timeSpent,
                                    //'Time Spent',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Spacer(),
                                  Text(
                                    (chartStats?.timeSpend ?? "")
                                        .toString()
                                        .replaceAll('Hrs', ''),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: ArgonColors.blueApp,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 16),
                              Column(
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(16),
                                    margin: EdgeInsets.symmetric(vertical: 10),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.grey.withOpacity(0.2),
                                          spreadRadius: 2,
                                          blurRadius: 6,
                                          offset: Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: HorizontalComparisonGraph(
                                      title:
                                          '${localText.timeInHrs}: ${(chartStats?.timeSpendMonthly ?? "").toString()} (${localText.month}) | ${(chartStats?.timeSpendToDate?.toString().replaceAll("Hrs", "") ?? "").toString()} (${localText.date})',
                                      dailyPercentage: ((double.tryParse(
                                                      chartStats
                                                              ?.timeSpendToDate
                                                              ?.toString()
                                                              .split(' ')
                                                              .first ??
                                                          "0.0") ??
                                                  0.0) /
                                              (double.tryParse(chartStats
                                                          ?.timeSpendToDate
                                                          ?.toString()
                                                          .split(' ')
                                                          .first ??
                                                      "1.0") ??
                                                  1.0)) *
                                          100,
                                      //(193.88 / 193.88) * 100,
                                      monthlyPercentage: ((double.tryParse(
                                                      chartStats
                                                              ?.timeSpendMonthly
                                                              ?.toString()
                                                              .split(' ')
                                                              .first ??
                                                          "0.0") ??
                                                  0.0) /
                                              (double.tryParse(chartStats
                                                          ?.timeSpendToDate
                                                          ?.toString()
                                                          .split(' ')
                                                          .first ??
                                                      "1.0") ??
                                                  1.0)) *
                                          100,
                                      //(49.35 / 193.88) * 100,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 20),
                              Text(
                                localText.appointmentType,
                                //'Appointment Type',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 20),
                              Container(
                                padding: EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      height: 300,
                                      child: CustomPieChart(
                                          chartStats?.appointmentType ?? []),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 20),
                              Text(
                                localText.abdm,
                                // 'ABDM',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 16),
                              Container(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 10.0, vertical: 8.0),
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.grey.withOpacity(0.2),
                                      spreadRadius: 2,
                                      blurRadius: 6,
                                      offset: Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          localText.hfr,
                                          //'HFR',
                                          style: TextStyle(
                                            fontSize: 14,
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        if (chartStats?.abdmStats
                                                ?.hfrRegistrationStatus ==
                                            1)
                                          Icon(
                                            Icons.check,
                                            color: ArgonColors.green,
                                            size: 20,
                                          ),
                                      ],
                                    ),
                                    SizedBox(height: 8),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: ArgonColors.blueApp,
                                      ),
                                      child: Text(
                                        (chartStats?.abdmStats?.hfrId ?? "")
                                            .toString(),
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Text(
                                          localText.hprDhis,
                                          //'HPR DHIS',
                                          style: TextStyle(
                                            fontSize: 14,
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        if (chartStats?.abdmStats
                                                ?.hprRegistrationStatus ==
                                            1)
                                          Icon(
                                            Icons.check,
                                            color: ArgonColors.green,
                                            size: 20,
                                          ),
                                        Spacer(),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 0),
                                          decoration: BoxDecoration(
                                            color: Colors.red,
                                          ),
                                          child: Text(
                                            (chartStats?.abdmStats
                                                        ?.totalHprRegisteredDoctors ??
                                                    "")
                                                .toString(),
                                            style: TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        Text(
                                          '|',
                                          style: TextStyle(
                                            fontSize: 14,
                                          ),
                                        ),
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 6, vertical: 0),
                                          decoration: BoxDecoration(
                                            color: ArgonColors.green,
                                          ),
                                          child: Text(
                                            (chartStats?.abdmStats
                                                        ?.totalDoctors ??
                                                    "")
                                                .toString(),
                                            style: TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8),
                                    Container(
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: ArgonColors.blueApp,
                                      ),
                                      child: Text(
                                        (chartStats?.abdmStats?.abdmHprId ?? "")
                                            .toString(),
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Text(
                                          localText.dhis,
                                          //'DHIS',
                                          style: TextStyle(
                                            fontSize: 14,
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        Icon(
                                          Icons.check,
                                          color: ArgonColors.green,
                                          size: 20,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(height: 20),
                            ],
                          ),
                        if (!performanceFlag)
                          Container(
                            padding: EdgeInsets.all(0.0),
                            child: SingleChildScrollView(
                              child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        DropdownButton<String>(
                                          value: selectedMonth,
                                          items: availableMonths
                                              .map((String value) {
                                            return DropdownMenuItem<String>(
                                              value: value,
                                              child: Text(value),
                                            );
                                          }).toList(),
                                          onChanged: (value) {
                                            setState(() {
                                              selectedMonth = value!;
                                            });
                                          },
                                        ),
                                        SizedBox(width: 6),
                                        DropdownButton<String>(
                                          value: selectedYear,
                                          items: availableYears
                                              .map((String value) {
                                            return DropdownMenuItem<String>(
                                              value: value,
                                              child: Text(value),
                                            );
                                          }).toList(),
                                          onChanged: (value) {
                                            setState(() {
                                              selectedYear = value!;
                                            });
                                          },
                                          isDense:
                                              true, // Makes the dropdown more compact
                                          elevation: 8, // Adds shadow effect
                                          iconSize: 24,
                                        ),
                                        Row(
                                          children: [
                                            SizedBox(width: 6.sp),
                                            ElevatedButton.icon(
                                              onPressed: () {},
                                              icon: Icon(Icons.search,
                                                  color: Colors.white,
                                                  size: 12.sp),
                                              label: Text("Generate",
                                                  style: TextStyle(
                                                      fontSize: 12.sp,
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.bold)),
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    ArgonColors.primary,
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 5, vertical: 6),
                                                minimumSize: Size(
                                                    40, 20), // Set button size
                                                shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          9), // Circular border
                                                ),
                                              ),
                                            ),
                                          ],
                                        )
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        ElevatedButton.icon(
                                          onPressed: () {},
                                          icon: Icon(
                                              Icons.calendar_month_outlined,
                                              color: Colors.white,
                                              size: 14.sp),
                                          label: Text("YTD",
                                              style: TextStyle(
                                                  fontSize: 12.sp,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold)),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                ArgonColors.orangeApp,
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 5, vertical: 6),
                                            minimumSize:
                                                Size(40, 20), // Set button size
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      9), // Circular border
                                            ),
                                          ),
                                        ),
                                        SizedBox(width: 5),
                                        ElevatedButton.icon(
                                          onPressed: () {
                                            // if(graphShowFlag)
                                            // performanceFlag=true;
                                            setState(() {
                                              graphShowFlag = !graphShowFlag;
                                            }
                                                // setState(() {
                                                //   if(graphShowFlag){
                                                //     graphShowFlag = false;
                                                //   }
                                                //   else {
                                                //     graphShowFlag = true;
                                                //   }

                                                // performa4nceFlag;
                                                );
                                          },
                                          icon: Icon(
                                            graphShowFlag
                                                ? Icons.arrow_drop_up_outlined
                                                : Icons
                                                    .arrow_drop_down_outlined,
                                            color: Colors.white,
                                            size: 17.sp,
                                          ),
                                          label: Text("Compare",
                                              style: TextStyle(
                                                  fontSize: 12.sp,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold)),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                ArgonColors.greenApp,
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 5, vertical: 6),
                                            minimumSize:
                                                Size(40, 20), // Set button size
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                      9), // Circular border
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),

                                    if (graphShowFlag)
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(height: 20),
                                          Text("ABHA Insights",
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold)),
                                          SizedBox(height: 10),
                                          Container(
                                            height: 300,
                                            padding: EdgeInsets.all(0),
                                            child: SfCartesianChart(
                                              primaryXAxis: CategoryAxis(),
                                              primaryYAxis: NumericAxis(),
                                              legend: Legend(isVisible: true),
                                              series: <CartesianSeries<
                                                  _ChartData, String>>[
                                                ColumnSeries<_ChartData,
                                                    String>(
                                                  dataSource: barChartData,
                                                  xValueMapper:
                                                      (_ChartData data, _) =>
                                                          data.label,
                                                  yValueMapper:
                                                      (_ChartData data, _) =>
                                                          data.value1,
                                                  name: 'Feb 2025',
                                                  color: ArgonColors.blueApp,
                                                ),
                                                ColumnSeries<_ChartData,
                                                    String>(
                                                  dataSource: barChartData,
                                                  xValueMapper:
                                                      (_ChartData data, _) =>
                                                          data.label,
                                                  yValueMapper:
                                                      (_ChartData data, _) =>
                                                          data.value2,
                                                  name: 'Jan 2025',
                                                  color: ArgonColors.orangeApp,
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: 20),
                                          Text("Eligible for DHIS",
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold)),
                                          SizedBox(height: 10),
                                          Container(
                                            height: 250,
                                            padding: EdgeInsets.all(16),
                                            child: SfCircularChart(
                                              legend: Legend(isVisible: true),
                                              series: <CircularSeries<_PieData,
                                                  String>>[
                                                DoughnutSeries<_PieData,
                                                    String>(
                                                  dataSource: pieChartData,
                                                  xValueMapper:
                                                      (_PieData data, _) =>
                                                          data.label,
                                                  yValueMapper:
                                                      (_PieData data, _) =>
                                                          data.value,
                                                  pointColorMapper:
                                                      (_PieData data, _) =>
                                                          data.color,
                                                  dataLabelSettings:
                                                      DataLabelSettings(
                                                          isVisible: true),
                                                ),
                                              ],
                                            ),
                                          ),
                                          SizedBox(height: 20),
                                          Text("Appointments",
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.bold)),
                                          SizedBox(height: 10),
                                          SfCartesianChart(
                                            primaryXAxis: CategoryAxis(),
                                            legend: Legend(isVisible: true),
                                            series: <CartesianSeries<_ChartData,
                                                String>>[
                                              ColumnSeries<_ChartData, String>(
                                                dataSource:
                                                    appointmentChartData,
                                                xValueMapper:
                                                    (_ChartData data, _) =>
                                                        data.label,
                                                yValueMapper:
                                                    (_ChartData data, _) =>
                                                        data.value1,
                                                name: 'Feb 2025',
                                                color: ArgonColors.blueApp,
                                              ),
                                              ColumnSeries<_ChartData, String>(
                                                dataSource:
                                                    appointmentChartData,
                                                xValueMapper:
                                                    (_ChartData data, _) =>
                                                        data.label,
                                                yValueMapper:
                                                    (_ChartData data, _) =>
                                                        data.value2,
                                                name: 'Jan 2025',
                                                color: ArgonColors.orangeApp,
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 20),
                                          Text("Bills",
                                              style: TextStyle(
                                                  fontSize: 214,
                                                  fontWeight: FontWeight.bold)),
                                          SizedBox(height: 10),
                                          SfCartesianChart(
                                            primaryXAxis: CategoryAxis(),
                                            legend: Legend(isVisible: true),
                                            series: <CartesianSeries<_ChartData,
                                                String>>[
                                              ColumnSeries<_ChartData, String>(
                                                dataSource: billChartData,
                                                xValueMapper:
                                                    (_ChartData data, _) =>
                                                        data.label,
                                                yValueMapper:
                                                    (_ChartData data, _) =>
                                                        data.value1,
                                                name: 'Feb 2025',
                                                color: ArgonColors.blueApp,
                                              ),
                                              ColumnSeries<_ChartData, String>(
                                                dataSource: billChartData,
                                                xValueMapper:
                                                    (_ChartData data, _) =>
                                                        data.label,
                                                yValueMapper:
                                                    (_ChartData data, _) =>
                                                        data.value2,
                                                name: 'Jan 2025',
                                                color: ArgonColors.orangeApp,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),

                                    SizedBox(height: 20),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 2.0),
                                      child: Column(
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                  child: _infoBox(
                                                      "ABHAs created", "19")),
                                              SizedBox(width: 10),
                                              Expanded(
                                                  child: _infoBox(
                                                      "Scan & Share", "19")),
                                              SizedBox(width: 10),
                                              Expanded(
                                                  child: _infoBox(
                                                      "ABHA-linked schedules",
                                                      "19")),
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          Row(
                                            children: [
                                              Expanded(
                                                  child: _infoBox(
                                                      "ABHA-linked Records",
                                                      "19")),
                                              SizedBox(width: 10),
                                              Expanded(
                                                  child: _infoBox(
                                                      "DHIS eligible records",
                                                      "19")),
                                              SizedBox(width: 10),
                                              Expanded(
                                                  child: _infoBox(
                                                      "DHIS amount (approx)",
                                                      "19")),
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          Row(
                                            children: [
                                              Expanded(
                                                  child: _infoBox(
                                                      "Total Doctors/Staff",
                                                      "19/21")),
                                              SizedBox(width: 10),
                                              Expanded(
                                                  child: _infoBox(
                                                      "Total patient", "19")),
                                              SizedBox(width: 10),
                                              Expanded(
                                                  child: _infoBox(
                                                      "Total Days Of use",
                                                      "19")),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(height: 20),

                                    // Key Indicator Table
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(8),
                                        color: Colors.white,
                                      ),
                                      padding: EdgeInsets.all(10),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                "Key Indicator",
                                                style: TextStyle(
                                                  fontSize: 114,
                                                  fontWeight: FontWeight.bold,
                                                  color: ArgonColors.blueApp,
                                                ),
                                              ),
                                              Spacer(),
                                              Text(
                                                "Count / Amount",
                                                textAlign: TextAlign.right,
                                                style: TextStyle(
                                                  fontSize: 114,
                                                  fontWeight: FontWeight.bold,
                                                  color: ArgonColors.blueApp,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Divider(
                                            color: ArgonColors.blueApp,
                                            thickness: 2,
                                          ),
                                          _buildTableRow(
                                              "Total Patients Seen", "94"),
                                          Divider(color: Colors.grey),
                                          _buildTableRow(
                                              "Total New Patients Seen", "39"),
                                          Divider(color: Colors.grey),
                                          _buildTableRow(
                                              "Total Patients Seen Twice",
                                              "31"),
                                          Divider(color: Colors.grey),
                                          _buildTableRow(
                                              "Total Patients Seen Thrice",
                                              "10"),
                                          Divider(color: Colors.grey),
                                          _buildTableRow(
                                              "Total Patients Seen More Than Thrice",
                                              "17"),
                                          Divider(color: Colors.grey),
                                          _buildTableRow(
                                              "Total Appointments Scheduled",
                                              "318"),
                                          Divider(color: Colors.grey),
                                          _buildTableRow(
                                              "Total Appointments Cancelled",
                                              "1"),
                                          Divider(color: Colors.grey),
                                          _buildTableRow(
                                              "Total Appointments Started",
                                              "227"),
                                          Divider(color: Colors.grey),
                                          _buildTableRow(
                                              "Total Tele-Consults", "9"),
                                          Divider(color: Colors.grey),
                                          _buildTableRow("Total Billing Done",
                                              "Rs. 85,250"),
                                          Divider(color: Colors.grey),
                                          _buildTableRow(
                                              "Total Payments Collected",
                                              "Rs. 20,830"),
                                          Divider(color: Colors.grey),
                                          _buildTableRow(
                                              "Total Bills Pending", "219"),
                                          Divider(color: Colors.grey),
                                          _buildTableRow(
                                              "Total Pending Bill Amount",
                                              "Rs. 64,620"),
                                          Divider(
                                            color: ArgonColors.blueApp,
                                            thickness: 2,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ]),
                            ),
                          )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          )),
    );
  }

  Widget _infoBox(String title, String value) {
    return Container(
      height: 85,
      padding: EdgeInsets.symmetric(vertical: 5, horizontal: 6),
      decoration: BoxDecoration(
        color: ArgonColors.orangeApp,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment:
            MainAxisAlignment.spaceBetween, // Align title left and count right
        children: [
          Expanded(
            child: Text(
              // textAlign: TextAlign.le,
              title,
              style: TextStyle(
                  color: Colors.white, fontSize: 12.sp), // Smaller font size
              maxLines: 3, // Ensure text wraps in two lines if needed
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 10),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16, // Slightly bigger font for count
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTableRow(String key, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(key, style: TextStyle(fontSize: 14))),
          Text(value, style: TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}

class HorizontalComparisonGraph extends StatelessWidget {
  final String title;
  final double dailyPercentage;
  final double monthlyPercentage;

  const HorizontalComparisonGraph({
    Key? key,
    required this.title,
    required this.dailyPercentage,
    required this.monthlyPercentage,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final localText = AppLocalizations.of(context)!;
    double safeDaily =
        dailyPercentage.isFinite ? dailyPercentage.clamp(0.0, 100.0) : 0.0;
    double safeMonthly =
        monthlyPercentage.isFinite ? monthlyPercentage.clamp(0.0, 100.0) : 0.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localText.month,
                  // 'Month',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: ArgonColors.blueApp,
                  ),
                ),
                Text(
                  '${safeMonthly.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: ArgonColors.blueApp,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Container(
              height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: ArgonColors.blueApp,
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: (safeMonthly != null && safeMonthly >= 0)
                    ? (safeMonthly / 100)
                        .clamp(0.0, 1.0) // Ensure it's between 0 and 1
                    : 0.0,
                child: Container(
                  decoration: BoxDecoration(
                    color: ArgonColors.blueApp,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localText.toDate,
                  //'To Date',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: ArgonColors.orangeApp,
                  ),
                ),
                Text(
                  '${safeDaily.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: ArgonColors.orangeApp,
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Container(
              height: 20,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: ArgonColors.orangeApp,
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: safeDaily / 100,
                child: Container(
                  decoration: BoxDecoration(
                    color: ArgonColors.orangeApp,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class CustomPieChart extends StatelessWidget {
  final List<AppointmentType>? appointmentType;

  const CustomPieChart(this.appointmentType, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 250,
          padding: const EdgeInsets.all(8),
          child: PieChart(
            PieChartData(
              sections: _buildPieSections(),
              sectionsSpace: 2,
              centerSpaceRadius: 0,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: _buildLegendItems(context),
        ),
      ],
    );
  }

  List<PieChartSectionData> _buildPieSections() {
    final colors = [
      ArgonColors.blueApp,
      ArgonColors.orangeApp,
      Colors.green
    ]; // Add more colors if needed
    print(
        'Pie Sections: ${appointmentType!.map((e) => e.percentage).toList()}');

    if (appointmentType == null || appointmentType!.isEmpty) {
      return [];
    }

    return appointmentType!.asMap().entries.map((entry) {
      int index = entry.key;
      AppointmentType item = entry.value;

      return PieChartSectionData(
        color: colors[index % colors.length],
        value: item.percentage?.toDouble() ?? 0.0,

        /// ✅ Move text outside the pie slice
        titlePositionPercentageOffset: 1.4,
        title: '${item.percentage?.toStringAsFixed(2)}% (${item.iCount})',
        radius: 100,
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      );
    }).toList();
  }

  List<Widget> _buildLegendItems(BuildContext context) {
    final colors = [
      ArgonColors.blueApp,
      ArgonColors.orangeApp,
      ArgonColors.green
    ]; // Add more colors if needed

    if (appointmentType == null || appointmentType!.isEmpty) {
      return [];
    }

    return appointmentType!.asMap().entries.map((entry) {
      int index = entry.key;
      AppointmentType item = entry.value;
      String typeLabel = _getTeleconsultationTypeLabel(
          (item.teleconsultationType ?? 1).toInt(), context);

      return Padding(
        padding: const EdgeInsets.only(right: 10),
        child: _buildLegendItem(colors[index % colors.length], typeLabel),
      );
    }).toList();
  }

  String _getTeleconsultationTypeLabel(int type, BuildContext context) {
    final localText = AppLocalizations.of(context)!;

    switch (type) {
      case 0:
        return localText.clinic.toString();
      case 1:
        return localText.video.toString();
      case 2:
        return localText.audio.toString();
      default:
        return localText.unknown.toString();
    }
  }

  Widget _buildLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          color: color,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}

class _ChartData {
  final String label;
  final double value1;
  final double value2;
  _ChartData(this.label, this.value1, this.value2);
}

class _PieData {
  final String label;
  final double value;
  final Color color;
  _PieData(this.label, this.value, this.color);
}
