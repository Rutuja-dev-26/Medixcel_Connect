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
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/navbar.dart';
import '../../widgets/searchbar.dart';

class NewPerformanceScreen extends StatefulWidget {
  const NewPerformanceScreen({super.key});

  @override
  State<NewPerformanceScreen> createState() => _NewPerformanceScreenState();
}

class _NewPerformanceScreenState extends State<NewPerformanceScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;

  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  bool searchFlag = false;
  final box = GetStorage();
  List<_ChartData> appointmentChartData = [
    _ChartData('Scheduled', 100, 200),
    _ChartData('Started', 150, 250),
    _ChartData('Cancelled', 130, 270),
    _ChartData('Tele consults', 200, 150),
  ];

  List<_ChartData> billChartData = [
    _ChartData('Total Billing', 100, 200),
    _ChartData('Payment Collected', 150, 250),
    _ChartData('Bills Pending', 130, 270),
    _ChartData('Pending bill amount', 200, 150),
  ];

  List<_ChartData> barChartData = [
    _ChartData('ABHA Created', 100, 200),
    _ChartData('Scan & Share', 150, 250),
    _ChartData('ABHA Linked Schedule', 130, 270),
    _ChartData('ABHA Linked Record', 200, 150),
  ];

  List<_PieData> pieChartData = [
    _PieData('Feb 2025', 30, Colors.blue),
    _PieData('Jan 2025', 70, Colors.orange),
  ];
  String selectedMonth = 'Feb';
  String selectedYear = '2025';
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                child: Column(children: [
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
                padding: EdgeInsets.all(12.0),
                child: SingleChildScrollView(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            DropdownButton<String>(
                              value: selectedMonth,
                              items: ['Jan', 'Feb', 'Mar']
                                  .map((String value) => DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              ))
                                  .toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedMonth = value!;
                                });
                              },
                            ),
                            SizedBox(width: 6),
                            DropdownButton<String>(
                              value: selectedYear,
                              items: ['2025', '2024', '2023']
                                  .map((String value) => DropdownMenuItem<String>(
                                value: value,
                                child: Text(value),
                              ))
                                  .toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedYear = value!;
                                });
                              },
                            ),
                            Row(
                              children: [
                                SizedBox(width: 6.sp),
                                ElevatedButton.icon(
                                  onPressed: () {},
                                  icon: Icon(Icons.search, color: Colors.white, size: 14.sp),
                                  label: Text("Generate",
                                      style: TextStyle(fontSize: 13.sp, color: Colors.white,fontWeight: FontWeight.bold)),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: ArgonColors.primary,
                                    padding: EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                                    minimumSize: Size(40, 20), // Set button size
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(9), // Circular border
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
                              icon: Icon(Icons.calendar_month_outlined, color: Colors.white, size: 14.sp),
                              label: Text("YTD",
                                  style: TextStyle(fontSize: 13.sp, color: Colors.white,fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:  Colors.orange,
                                padding: EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                                minimumSize: Size(40, 20), // Set button size
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9), // Circular border
                                ),
                              ),
                            ),
                            SizedBox(width: 5),
                            ElevatedButton.icon(
                              onPressed: () {},
                              icon: Icon(Icons.timeline_outlined, color: Colors.white, size: 13.sp),
                              label: Text("Compare",
                                  style: TextStyle(fontSize: 14.sp, color: Colors.white,fontWeight: FontWeight.bold)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor:  ArgonColors.green,
                                padding: EdgeInsets.symmetric(horizontal: 5, vertical: 6),
                                minimumSize: Size(40, 20), // Set button size
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9), // Circular border
                                ),
                              ),
                            ),
                          ],
                        ),

                        SizedBox(height: 20),
                        Text("ABHA Insights",
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        SizedBox(height: 10),
                        Container(
                          height: 300,
                          padding: EdgeInsets.all(16),
                          child: SfCartesianChart(
                            primaryXAxis: CategoryAxis(),
                            primaryYAxis: NumericAxis(),
                            legend: Legend(isVisible: true),
                            series: <CartesianSeries<_ChartData, String>>[
                              ColumnSeries<_ChartData, String>(
                                dataSource: barChartData,
                                xValueMapper: (_ChartData data, _) =>
                                    data.label,
                                yValueMapper: (_ChartData data, _) =>
                                    data.value1,
                                name: 'Feb 2025',
                                color: Colors.blue,
                              ),
                              ColumnSeries<_ChartData, String>(
                                dataSource: barChartData,
                                xValueMapper: (_ChartData data, _) =>
                                    data.label,
                                yValueMapper: (_ChartData data, _) =>
                                    data.value2,
                                name: 'Jan 2025',
                                color: Colors.orange,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),
                        Text("Eligible for DHIS",
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        SizedBox(height: 10),
                        Container(
                          height: 250,
                          padding: EdgeInsets.all(16),
                          child: SfCircularChart(
                            legend: Legend(isVisible: true),
                            series: <CircularSeries<_PieData, String>>[
                              DoughnutSeries<_PieData, String>(
                                dataSource: pieChartData,
                                xValueMapper: (_PieData data, _) => data.label,
                                yValueMapper: (_PieData data, _) => data.value,
                                pointColorMapper: (_PieData data, _) =>
                                    data.color,
                                dataLabelSettings:
                                    DataLabelSettings(isVisible: true),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 20),
                        Text("Appointments",
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        SizedBox(height: 10),
                        SfCartesianChart(
                          primaryXAxis: CategoryAxis(),
                          legend: Legend(isVisible: true),
                          series: <CartesianSeries<_ChartData, String>>[
                            ColumnSeries<_ChartData, String>(
                              dataSource: appointmentChartData,
                              xValueMapper: (_ChartData data, _) => data.label,
                              yValueMapper: (_ChartData data, _) => data.value1,
                              name: 'Feb 2025',
                              color: Colors.blue,
                            ),
                            ColumnSeries<_ChartData, String>(
                              dataSource: appointmentChartData,
                              xValueMapper: (_ChartData data, _) => data.label,
                              yValueMapper: (_ChartData data, _) => data.value2,
                              name: 'Jan 2025',
                              color: Colors.orange,
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                        Text("Bills",
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                        SizedBox(height: 10),
                        SfCartesianChart(
                          primaryXAxis: CategoryAxis(),
                          legend: Legend(isVisible: true),
                          series: <CartesianSeries<_ChartData, String>>[
                            ColumnSeries<_ChartData, String>(
                              dataSource: billChartData,
                              xValueMapper: (_ChartData data, _) => data.label,
                              yValueMapper: (_ChartData data, _) => data.value1,
                              name: 'Feb 2025',
                              color: Colors.blue,
                            ),
                            ColumnSeries<_ChartData, String>(
                              dataSource: billChartData,
                              xValueMapper: (_ChartData data, _) => data.label,
                              yValueMapper: (_ChartData data, _) => data.value2,
                              name: 'Jan 2025',
                              color: Colors.orange,
                            ),
                          ],
                        ),
                        SizedBox(height: 20),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 2.0),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                      child: _infoBox("ABHAs created", "19")),
                                  SizedBox(width: 10),
                                  Expanded(
                                      child: _infoBox("Scan & Share", "19")),
                                  SizedBox(width: 10),
                                  Expanded(
                                      child: _infoBox(
                                          "ABHA-linked schedules", "19")),
                                ],
                              ),
                              SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                      child: _infoBox(
                                          "ABHA-linked Records", "19")),
                                  SizedBox(width: 10),
                                  Expanded(
                                      child: _infoBox(
                                          "DHIS eligible records", "19")),
                                  SizedBox(width: 10),
                                  Expanded(
                                      child: _infoBox(
                                          "DHIS amount (approx)", "19")),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ]),
                ),
              )
            ]))));
  }
  Widget _infoBox(String title, String value) {
    return Container(
      height: 65,
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: 6),
      decoration: BoxDecoration(
        color: Colors.orange,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween, // Align title left and count right
        children: [
          Expanded(
            child: Text(
             // textAlign: TextAlign.le,
              title,
              style: TextStyle(color: Colors.white, fontSize: 12.sp), // Smaller font size
              maxLines: 2, // Ensure text wraps in two lines if needed
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 10),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp, // Slightly bigger font for count
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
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
