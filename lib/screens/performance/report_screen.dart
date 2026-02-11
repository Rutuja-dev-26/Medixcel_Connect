import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:math' as math;

import '../../Model/Appointment/GetAppointments.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';
import '../../widgets/searchbar.dart';

// import '../../constants/Constant.dart';
// import '../../constants/Theme.dart';
// import '../../widgets/app_bar.dart';
// import '../../widgets/drawer.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];
  bool searchFlag = false;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool isABDMEnabled = true;
  DateTime? startDate;
  DateTime? endDate;
  late DateTime? tempStart = startDate;
  late DateTime? tempEnd = endDate;

  String formattedDateRange = DateFormat("dd MMM yyyy").format(DateTime.now());
  String _formatSelectedRange() {
    if (startDate == null && endDate == null) {
      return DateFormat("dd MMM yyyy").format(DateTime.now());
    }

    if (startDate != null && endDate == null) {
      return DateFormat("dd MMM yyyy").format(startDate!);
    }

    return "${DateFormat('dd MMM').format(startDate!)} - "
        "${DateFormat('dd MMM yyyy').format(endDate!)}";
  }
  void _openDateRangePicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setStateB) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Select Date Range",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    SizedBox(height: 10),

                    /// Show selected date range preview
                    if (startDate != null && endDate != null)
                      Text(
                        "${DateFormat('dd MMM yyyy').format(startDate!)} → "
                            "${DateFormat('dd MMM yyyy').format(endDate!)}",
                        style: TextStyle(fontSize: 16),
                      )
                    else if (startDate != null)
                      Text(
                        DateFormat('dd MMM yyyy').format(startDate!),
                        style: TextStyle(fontSize: 16),
                      ),
                    SizedBox(height: 10),

                    /// Calendar Picker
                    TableCalendar(
                      focusedDay: startDate ?? DateTime.now(),
                      firstDay: DateTime.now().subtract(Duration(days: 30)),
                      lastDay: DateTime(2100),
                      rangeStartDay: startDate,
                      rangeEndDay: endDate,
                      rangeSelectionMode: RangeSelectionMode.toggledOn,
                      selectedDayPredicate: (day) =>
                      isSameDay(day, startDate) || isSameDay(day, endDate),
                      onDaySelected: (selectedDay, focusedDay) {
                        setStateB(() {
                          if (tempStart != null && tempEnd == null && selectedDay.isAfter(tempStart!)) {
                            tempEnd = selectedDay;
                          } else if (tempStart != null && tempEnd == null && selectedDay.isBefore(tempStart!)) {
                            tempEnd = tempStart;
                            tempStart = selectedDay;
                          } else {
                            tempStart = selectedDay;
                            tempEnd = null;
                          }
                        });
                      },

                      onRangeSelected: (start, end, focusedDay) {
                        setStateB(() {
                          startDate = start;
                          endDate = end;
                        });
                      },
                      headerStyle: HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                      ),
                      calendarStyle: CalendarStyle(
                        todayDecoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: ArgonColors.primary, width: 1.5),
                        ),
                        todayTextStyle: TextStyle(
                          color: Colors.black,
                        ),
                        rangeStartDecoration: BoxDecoration(
                          color: ArgonColors.primary,
                          shape: BoxShape.circle,
                        ),
                        rangeEndDecoration: BoxDecoration(
                          color: ArgonColors.primary,
                          shape: BoxShape.circle,
                        ),
                        rangeHighlightColor: ArgonColors.primary.withOpacity(0.2),
                        selectedDecoration: BoxDecoration(
                          color: ArgonColors.primary,
                          shape: BoxShape.circle,
                        ),
                        selectedTextStyle: TextStyle(color: Colors.white),
                      ),
                    ),

                    SizedBox(height: 10),

                    /// Save button
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          // Keep the chosen values
                          startDate = startDate;
                          endDate = endDate;

                          formattedDateRange = _formatSelectedRange();
                        });

                        Navigator.of(context).pop();


                      },
                      child: Text(
                        "Save",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ArgonColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
  final List<String> dateLabels = [
    'Aug5',
    'Aug6',
    'Aug7',
    'Aug8',
    'Aug9',
    'Aug10'
  ];

  final List<List<double>> appointmentData = [
    [21, 11, 10],
    [18, 9, 7],
    [22, 10, 10],
    [20, 12, 8],
    [25, 8, 9],
    [15, 10, 9],
  ];

  final List<List<double>> revenueData = [
    [300, 200],
    [250, 150],
    [300, 150],
    [280, 120],
    [350, 180],
    [200, 150],
  ];

  final List<List<double>> repeatData = [
    [31],
    [8],
    [12],
    [10],
    [32],
    [12],
  ];

  final List<List<double>> drugData = [
    [7, 4, 20], // Aug 5
    [15, 19, 30], // Aug 6
    [25, 10, 26], // Aug 7
    [8, 12, 20], // Aug 8
    [4, 7, 22], // Aug 9
    [10, 29, 26], // Aug 10
  ];

  final List<String> drugLabels = ['Paracetamol', 'Pan 40', 'Azithromycin'];

  // Controller and state for the horizontal charts pager with arrows
  final PageController _pageController = PageController(viewportFraction: 1.0);
  int _currentPage = 0;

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
      backgroundColor: ArgonColors.primary,
      drawerEnableOpenDragGesture: false,
      drawer: ArgonDrawer(currentPage: "Chart"),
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
              padding: const EdgeInsets.only(top: 0.0),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GestureDetector(
                    onTap: () => _openDateRangePicker(context),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    /*BoxShadow(
                      //color: Colors.black12.withOpacity(0.08),
                     // blurRadius: 12,
                      offset: Offset(0, 4),
                    ),*/
                  ],
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    SizedBox(width: 0),
                    Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.calendar_month_rounded,
                        color: Colors.blue,
                        size: 16,
                      ),
                    ),
                    SizedBox(width: 25),
                    Expanded(
                      child: Text(
                        formattedDateRange,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                   /* Icon(Icons.arrow_forward_ios_rounded,
                        size: 16, color: Colors.grey.shade600),*/
                  ],
                ),
              ),
            ),

              const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildStatBox(
                                  Icons.people,
                                  'Patients Seen Today',
                                  '14',
                                  '9 Repeat, 5 New',
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildStatBox(
                                  Icons.calendar_today,
                                  'Appointment Booked Today',
                                  '17',
                                  '',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildStatBox(
                                  Icons.monetization_on,
                                  'Revenue Collected',
                                  '3,600',
                                  '1500 pending',
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: _buildStatBox(
                                  Icons.hourglass_empty,
                                  'Pending Payment',
                                  '2,600',
                                  '',
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // First row of titles
                        // Row(
                        //   children: [
                        //     Expanded(
                        //       child: Text(
                        //         "Appointment Status",
                        //         style: const TextStyle(
                        //             fontSize: 14,
                        //             fontWeight: FontWeight.bold,
                        //             color: Colors.black),
                        //       ),
                        //     ),
                        //     const SizedBox(width: 16),
                        //     Expanded(
                        //       child: Text(
                        //         "Repeat Visit Trend",
                        //         style: const TextStyle(
                        //             fontSize: 14,
                        //             fontWeight: FontWeight.bold,
                        //             color: Colors.black),
                        //       ),
                        //     ),
                        //   ],
                        // ),
                        // const SizedBox(height: 4),
                        //
                        // // First row of charts
                        // Row(
                        //   crossAxisAlignment:
                        //       CrossAxisAlignment.start, // aligns charts to top
                        //   children: [
                        //     Flexible(
                        //       fit: FlexFit.loose,
                        //       child: _buildGraphContainer(
                        //         "",
                        //         _buildBarChartWithCounts(
                        //           [
                        //             Colors.cyan,
                        //             Colors.amberAccent,
                        //             Colors.orange
                        //           ],
                        //           appointmentData,
                        //           dateLabels,
                        //           false,
                        //         ),
                        //         legendColors: [
                        //           Colors.cyan,
                        //           Colors.amberAccent,
                        //           Colors.orange
                        //         ],
                        //         legendLabels: [
                        //           "Completed",
                        //           "No-show",
                        //           "Cancelled"
                        //         ],
                        //       ),
                        //     ),
                        //     const SizedBox(width: 16),
                        //     Flexible(
                        //       fit: FlexFit.loose,
                        //       child: _buildGraphContainer(
                        //         "",
                        //         _buildBarChartWithCounts(
                        //           [Colors.blue],
                        //           repeatData,
                        //           dateLabels,
                        //           false,
                        //         ),
                        //         legendColors: [Colors.blue],
                        //         legendLabels: ["Visit"],
                        //         spacingAfterLegend: 14,
                        //       ),
                        //     ),
                        //   ],
                        // ),
                        //
                        // const SizedBox(height: 16),
                        //
                        // // Second row of titles
                        // Row(
                        //   children: [
                        //     Expanded(
                        //       child: Text(
                        //         "Top 3 Drugs Prescribed",
                        //         style: const TextStyle(
                        //             fontSize: 14,
                        //             fontWeight: FontWeight.bold,
                        //             color: Colors.black),
                        //       ),
                        //     ),
                        //     const SizedBox(width: 16),
                        //     Expanded(
                        //       child: Text(
                        //         "Revenue Overview",
                        //         style: const TextStyle(
                        //             fontSize: 14,
                        //             fontWeight: FontWeight.bold,
                        //             color: Colors.black),
                        //       ),
                        //     ),
                        //   ],
                        // ),
                        // const SizedBox(height: 4),

                        // Second row of charts
                        // Row(
                        //   crossAxisAlignment: CrossAxisAlignment.start,
                        //   children: [
                        //     Flexible(
                        //       fit: FlexFit.loose,
                        //       child: _buildGraphContainer(
                        //         "",
                        //         _buildBarChartWithCounts(
                        //           [Colors.cyan, Colors.blue, Colors.teal],
                        //           drugData,
                        //           dateLabels,
                        //           false,
                        //         ),
                        //         legendColors: [
                        //           Colors.cyan,
                        //           Colors.blue,
                        //           Colors.teal
                        //         ],
                        //         legendLabels: [
                        //           "Paracetamol",
                        //           "Pan-40",
                        //           "Cancelled"
                        //         ],
                        //       ),
                        //     ),
                        //     const SizedBox(width: 16),
                        //     Flexible(
                        //       fit: FlexFit.loose,
                        //       child: _buildGraphContainer(
                        //         "",
                        //         _buildBarChartWithCounts(
                        //           [Colors.orange, Colors.amber],
                        //           revenueData,
                        //           dateLabels,
                        //           false,
                        //         ),
                        //         legendColors: [
                        //           Colors.amberAccent,
                        //           Colors.orange
                        //         ],
                        //         legendLabels: ["Paid", "Pending"],
                        //         spacingAfterLegend: 14,
                        //       ),
                        //     ),
                        //   ],
                        // ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Align(
                    //   alignment: Alignment.centerRight,
                    //   child: TextButton(
                    //     onPressed: () {},
                    //     child: const Text("See Less"),
                    //   ),
                    // ),
                    // Text(
                    //   "Appointment status",
                    //   style:
                    //       TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    // ),
                    // SizedBox(height: 20),
                    // Row(
                    //   mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    //   children: [
                    //     _buildLegend(Colors.blue, "Completed"),
                    //     _buildLegend(Colors.orange, "No Show"),
                    //     _buildLegend(Colors.yellow[700]!, "Cancelled"),
                    //   ],
                    // ),
                    // SizedBox(height: 20),
                    // SizedBox(
                    //   height: 280,
                    //   child: LayoutBuilder(
                    //     builder: (context, constraints) {
                    //       final chartHeight = 280.0;
                    //       final barWidth =
                    //           28.0; // specific bar width for accuracy
                    //       final groupSpacing = -25.0;
                    //       final totalGroups = appointmentData.length; // 6 bars
                    //       // Account for axis reserved spaces so overlays align with bars
                    //       const double leftPad =
                    //           30.0; // leftTitles.reservedSize
                    //       const double bottomPad =
                    //           32.0; // approximate bottom titles area
                    //       final double chartWidthAvail =
                    //           constraints.maxWidth - leftPad;
                    //       final double chartHeightAvail =
                    //           chartHeight - bottomPad;
                    //       final availableWidth = chartWidthAvail -
                    //           (totalGroups - 1) * groupSpacing;
                    //       final spacePerBar = availableWidth / totalGroups;
                    //
                    //       final maxY = appointmentData.fold(
                    //               0.0,
                    //               (max, group) => math.max(max,
                    //                   group.fold(0.0, (sum, v) => sum + v))) *
                    //           1.1;
                    //
                    //       return Stack(
                    //         children: [
                    //           // The main BarChart with Y-axis as scale
                    //           BarChart(
                    //             BarChartData(
                    //               maxY: maxY,
                    //               groupsSpace: groupSpacing,
                    //               barGroups: List.generate(
                    //                   appointmentData.length, (i) {
                    //                 final group = appointmentData[i];
                    //                 double sum = 0;
                    //                 final rodStackItems =
                    //                     <BarChartRodStackItem>[];
                    //                 for (int j = 0; j < group.length; j++) {
                    //                   rodStackItems.add(BarChartRodStackItem(
                    //                       sum,
                    //                       sum + group[j],
                    //                       j == 0
                    //                           ? Colors.blue
                    //                           : j == 1
                    //                               ? Colors.orange
                    //                               : Colors.yellow[700]!));
                    //                   sum += group[j];
                    //                 }
                    //                 return BarChartGroupData(
                    //                   x: i,
                    //                   barRods: [
                    //                     BarChartRodData(
                    //                       toY: sum,
                    //                       rodStackItems: rodStackItems,
                    //                       width: barWidth,
                    //                       borderRadius: BorderRadius.zero,
                    //                     ),
                    //                   ],
                    //                 );
                    //               }),
                    //               gridData: FlGridData(
                    //                 show: true,
                    //                 drawVerticalLine: false,
                    //                 horizontalInterval: 5,
                    //                 getDrawingHorizontalLine: (value) => FlLine(
                    //                   color: Colors.grey.shade300,
                    //                   strokeWidth: 1,
                    //                 ),
                    //               ),
                    //               borderData: FlBorderData(
                    //                 show: true,
                    //                 border: Border(
                    //                   bottom: BorderSide(
                    //                       color: Colors.grey, width: 1),
                    //                   left: BorderSide(
                    //                       color: Colors.grey, width: 1),
                    //                 ),
                    //               ),
                    //               titlesData: FlTitlesData(
                    //                 leftTitles: AxisTitles(
                    //                   sideTitles: SideTitles(
                    //                     showTitles: true,
                    //                     interval: 5,
                    //                     reservedSize: 30,
                    //                     getTitlesWidget: (value, meta) => Text(
                    //                       value.toInt().toString(),
                    //                       style: const TextStyle(
                    //                           fontSize: 10,
                    //                           color: Colors.black54),
                    //                     ),
                    //                   ),
                    //                 ),
                    //                 bottomTitles: AxisTitles(
                    //                   sideTitles: SideTitles(
                    //                     showTitles: true,
                    //                     getTitlesWidget: (value, meta) {
                    //                       int index = value.toInt();
                    //                       if (index >= 0 &&
                    //                           index < dateLabels.length) {
                    //                         return SideTitleWidget(
                    //                           axisSide: meta.axisSide,
                    //                           space: 6,
                    //                           child: Text(dateLabels[index],
                    //                               style:
                    //                                   TextStyle(fontSize: 12)),
                    //                         );
                    //                       }
                    //                       return const Text('');
                    //                     },
                    //                   ),
                    //                 ),
                    //                 rightTitles: AxisTitles(
                    //                     sideTitles:
                    //                         SideTitles(showTitles: false)),
                    //                 topTitles: AxisTitles(
                    //                     sideTitles:
                    //                         SideTitles(showTitles: false)),
                    //               ),
                    //               barTouchData: BarTouchData(enabled: false),
                    //             ),
                    //           ),
                    //
                    //           // Overlay counts on each stacked segment
                    //           ...List.generate(appointmentData.length,
                    //               (groupIndex) {
                    //             double cumulative = 0;
                    //             return Column(
                    //               children: List.generate(
                    //                   appointmentData[groupIndex].length,
                    //                   (stackIndex) {
                    //                 double value =
                    //                     appointmentData[groupIndex][stackIndex];
                    //                 double bottomValue = cumulative;
                    //                 cumulative += value;
                    //
                    //                 double topPx = (1 - cumulative / maxY) *
                    //                     chartHeightAvail;
                    //                 double bottomPx = (1 - bottomValue / maxY) *
                    //                     chartHeightAvail;
                    //                 double centerY = (topPx + bottomPx) / 2;
                    //
                    //                 double groupX = leftPad +
                    //                     groupIndex *
                    //                         (spacePerBar + groupSpacing) +
                    //                     spacePerBar / 2;
                    //
                    //                 return Positioned(
                    //                   left: groupX - barWidth / 2,
                    //                   top: centerY - 8,
                    //                   width: barWidth,
                    //                   child: Center(
                    //                     child: Text(
                    //                       value.toInt().toString(),
                    //                       style: const TextStyle(
                    //                         fontSize: 10,
                    //                         fontWeight: FontWeight.bold,
                    //                         color: Colors.black,
                    //                       ),
                    //                     ),
                    //                   ),
                    //                 );
                    //               }),
                    //             );
                    //           }).expand((e) => e.children).toList(),
                    //         ],
                    //       );
                    //     },
                    //   ),
                    // ),
                    SizedBox(height: 0),
                    SizedBox(
                      height: 360,
                      child: Builder(
                        builder: (context) {
                          final pages = <Widget>[
                            _buildSmallChart(
                              appointmentData,
                              [Colors.cyan, Colors.amberAccent, Colors.orange],
                              ["Completed", "No-show", "Cancelled"],
                            ),
                            // Repeat Visit Trend
                            _buildSmallChart(
                              repeatData,
                              [Colors.blue],
                              ["Visits"],
                              customYTicks: [0, 7, 14, 21, 28, 35, 42],
                            ),
                            // Top 3 Drugs Prescribed
                            _buildSmallChart(
                              drugData,
                              [Colors.cyan, Colors.blue, Colors.teal],
                              ["Paracetamol", "Pan-40", "Cancelled"],
                              customYTicks: [
                                0,
                                7,
                                14,
                                21,
                                28,
                                35,
                                42,
                                50,
                                57,
                                64
                              ],
                            ),
                            // Revenue Overview
                            _buildSmallChart(
                              revenueData,
                              [Colors.orange, Colors.amber],
                              ["Paid", "Pending"],
                              customYTicks: [
                                58,
                                116,
                                174,
                                233,
                                291,
                                349,
                                408,
                                466,
                                524,
                                563
                              ],
                            ),
                          ];
                          final totalPages = pages.length;
                          final titles = [
                            "Appointment Status",
                            "Repeat Visit Trend",
                            "Top 3 Drugs Prescribed",
                            "Revenue Overview",
                          ];

                          return Column(
                            children: [
                              // Header row: title on the left, arrows on the right (no Positioned)
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      titles[_currentPage],
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  _navArrow(
                                    _currentPage > 0,
                                    Icons.chevron_left,
                                    () {
                                      final target = (_currentPage - 1)
                                          .clamp(0, totalPages - 1);
                                      _pageController.animateToPage(
                                        target,
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeOut,
                                      );
                                    },
                                  ),
                                  const SizedBox(width: 8),
                                  _navArrow(
                                    _currentPage < totalPages - 1,
                                    Icons.chevron_right,
                                    () {
                                      final target = (_currentPage + 1)
                                          .clamp(0, totalPages - 1);
                                      _pageController.animateToPage(
                                        target,
                                        duration:
                                            const Duration(milliseconds: 300),
                                        curve: Curves.easeOut,
                                      );
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              // PageView occupies remaining height in this SizedBox
                              Expanded(
                                child: PageView(
                                  controller: _pageController,
                                  scrollDirection: Axis.horizontal,
                                  onPageChanged: (index) {
                                    setState(() => _currentPage = index);
                                  },
                                  children: pages,
                                ),
                              ),
                            ],
                          );
                        },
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

  Widget _buildSmallChart(
      List<List<double>> data, List<Color> colors, List<String> labels,
      {List<double>? customYTicks}) {
    final maxYRaw = data
        .map((row) => row.reduce((a, b) => a + b))
        .reduce((a, b) => a > b ? a : b);
    // Default fixed Y-axis tick marks at 5,10,15,...,45; can be overridden via customYTicks
    final double horizontalInterval = customYTicks == null ? 5.0 : 1.0;
    final double yCap =
        customYTicks == null ? 45.0 : (customYTicks..sort()).last;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        SizedBox(height: 8),
        Row(
          children: List.generate(colors.length, (i) {
            return Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  Container(width: 12, height: 12, color: colors[i]),
                  SizedBox(width: 6),
                  Text(labels[i], style: TextStyle(fontSize: 12)),
                ],
              ),
            );
          }),
        ),
        SizedBox(height: 12),
        // Make the chart take remaining space and overlay counts on each segment
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double chartHeight = constraints.maxHeight;
              // specific bar width for small charts
              final double barWidth = 24.0;
              const double groupSpacing = -25;
              final double totalGroups = data.length.toDouble();
              // Account for axis reserved spaces so overlays align with bars
              const double leftPad = 36.0; // leftTitles.reservedSize used below
              const double bottomPad = 22.0; // approximate bottom titles area
              final double chartWidthAvail = constraints.maxWidth - leftPad;
              final double chartHeightAvail = chartHeight - bottomPad;
              final double availableWidth =
                  chartWidthAvail - (totalGroups - 1) * groupSpacing;
              final double spacePerBar = availableWidth / totalGroups;
              final double baseMax = math.max(yCap, maxYRaw);
              final double maxYWithPad = baseMax + baseMax * 0.1;

              return Stack(
                children: [
                  BarChart(
                    BarChartData(
                      maxY: maxYWithPad,
                      barGroups: _buildBarGroupsForSmallCharts(data, colors,
                          barWidth: barWidth),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: horizontalInterval,
                        getDrawingHorizontalLine: (value) {
                          // Only draw at our desired ticks
                          if (customYTicks != null) {
                            final v = value.toDouble();
                            if (customYTicks
                                .any((t) => (t - v).abs() < 0.001)) {
                              return FlLine(
                                  color: Colors.grey.shade300, strokeWidth: 1);
                            }
                            return FlLine(
                                color: Colors.transparent, strokeWidth: 0);
                          }
                          // default every 5
                          if (value % 5 == 0) {
                            return FlLine(
                                color: Colors.grey.shade300, strokeWidth: 1);
                          }
                          return FlLine(
                              color: Colors.transparent, strokeWidth: 0);
                        },
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: const Border(
                          left: BorderSide(color: Colors.grey, width: 1),
                          bottom: BorderSide(color: Colors.grey, width: 1),
                        ),
                      ),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              int index = value.toInt();
                              if (index >= 0 && index < dateLabels.length) {
                                return SideTitleWidget(
                                  axisSide: meta.axisSide,
                                  child: Text(dateLabels[index],
                                      style: const TextStyle(fontSize: 10)),
                                  space: 6,
                                );
                              }
                              return const Text('');
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 36,
                            interval: horizontalInterval,
                            getTitlesWidget: (value, meta) {
                              if (customYTicks != null) {
                                final v = value.toDouble();
                                if (customYTicks
                                    .any((t) => (t - v).abs() < 0.001)) {
                                  return Text('${v.toInt()}',
                                      style: const TextStyle(
                                          fontSize: 10, color: Colors.black54));
                                }
                                return const SizedBox.shrink();
                              } else {
                                final v = value.toInt();
                                if (v % 5 == 0 && v >= 5 && v <= 45) {
                                  return Text('$v',
                                      style: const TextStyle(
                                          fontSize: 10, color: Colors.black54));
                                }
                                return const SizedBox.shrink();
                              }
                            },
                          ),
                        ),
                        topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false)),
                      ),
                      barTouchData: BarTouchData(enabled: false),
                    ),
                  ),

                  // Overlay counts on each stacked segment
                  ...List.generate(data.length, (groupIndex) {
                    double cumulative = 0;
                    return Column(
                      children:
                          List.generate(data[groupIndex].length, (stackIndex) {
                        final double value = data[groupIndex][stackIndex];
                        final double bottomValue = cumulative;
                        cumulative += value;

                        final double topPx =
                            (1 - (cumulative / maxYWithPad)) * chartHeightAvail;
                        final double bottomPx =
                            (1 - (bottomValue / maxYWithPad)) *
                                chartHeightAvail;
                        final double centerY = (topPx + bottomPx) / 2;

                        final double groupX = leftPad +
                            groupIndex * (spacePerBar + groupSpacing) +
                            spacePerBar / 2;

                        return Positioned(
                          left: groupX - barWidth / 2,
                          top: centerY - 7,
                          width: barWidth,
                          child: Center(
                            child: Text(
                              value.toInt().toString(),
                              style: const TextStyle(
                                fontSize: 8,
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }),
                    );
                  }).expand((e) => e.children).toList(),
                  // (Removed) Total count above each bar to keep all counts inside bars only
                ],
              );
            },
          ),
        ),
      ],
    );
  }

// Helper for small charts with configurable bar width
  List<BarChartGroupData> _buildBarGroupsForSmallCharts(
      List<List<double>> data, List<Color> colors,
      {double barWidth = 24.0}) {
    return List.generate(data.length, (i) {
      final values = data[i];
      double fromY = 0;
      final rodStackItems = <BarChartRodStackItem>[];
      for (int j = 0; j < values.length; j++) {
        rodStackItems.add(
          BarChartRodStackItem(fromY, fromY + values[j], colors[j]),
        );
        fromY += values[j];
      }

      return BarChartGroupData(
        x: i,
        barRods: [
          BarChartRodData(
            toY: fromY,
            rodStackItems: rodStackItems,
            width: barWidth,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ],
      );
    });
  }

  Widget _buildLegend(Color color, String text) {
    return Row(
      children: [
        Container(width: 12, height: 12, color: color),
        SizedBox(width: 6),
        Text(text, style: TextStyle(fontSize: 12)),
      ],
    );
  }

  Widget _buildStatBox(
      IconData icon, String title, String amount, String subtitle) {
    return Padding(
      padding: const EdgeInsets.all(4.0),
      child: Column(
        mainAxisSize: MainAxisSize.max,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            //color: Colors.yellow,
            height: 30,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, size: 16, color: Colors.blue),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    title,
                    style: const TextStyle(
                        fontSize: 10, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                    softWrap: true,
                  ),
                ),
              ],
            ),
          ),
          //const SizedBox(height: 4),
          Container(
            //color: Colors.red,
            child: Text(
              amount,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildGraphContainer(
    String title,
    Widget chart, {
    List<Color>? legendColors,
    List<String>? legendLabels,
    double? spacingAfterLegend, // optional spacing
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
              fontSize: 14, fontWeight: FontWeight.bold, color: Colors.black),
        ),
        if (legendColors != null && legendLabels != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
            child: Wrap(
              spacing: 8, // space between items horizontally
              runSpacing: 4, // space between lines
              children: List.generate(
                legendLabels.length,
                (index) {
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        color: legendColors[index],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        legendLabels[index],
                        style: const TextStyle(fontSize: 7),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),

        // Optional spacing after legend
        if (spacingAfterLegend != null) SizedBox(height: spacingAfterLegend),

        const SizedBox(height: 8), // current spacing before chart
        SizedBox(
          height: 250,
          child: chart,
        ),
      ],
    );
  }

  Widget _buildBarChartWithCounts(
    List<Color> stackColors,
    List<List<double>> data,
    List<String> bottomLabels,
    bool rotateBottom, {
    List<Color>? barColors,
  }) {
    final double maxY = data.fold(
            0.0,
            (max, group) =>
                math.max(max, group.fold(0.0, (sum, v) => sum + v))) *
        1.1;

    const double barWidth = 18;
    const double groupSpacing = -10;

    return LayoutBuilder(builder: (context, constraints) {
      final double chartWidth = constraints.maxWidth;
      final double chartHeight = 250;

      // Account for axis reserved spaces so overlays align with bars
      const double leftPad = 20.0; // matches leftTitles.reservedSize below
      final double bottomPad =
          rotateBottom ? 100.0 : 32.0; // matches bottomTitles.reservedSize
      final double chartWidthAvail = chartWidth - leftPad;
      final double chartHeightAvail = chartHeight - bottomPad;

      final double totalGroups = data.length.toDouble();
      final double availableWidth =
          chartWidthAvail - (totalGroups - 1) * groupSpacing;
      final double spacePerBar = availableWidth / totalGroups;

      return Stack(
        children: [
          BarChart(
            BarChartData(
              maxY: maxY,
              groupsSpace: groupSpacing,
              barGroups: List.generate(data.length, (index) {
                double bottom = 0;
                List<BarChartRodStackItem> stacks = [];
                for (int i = 0; i < data[index].length; i++) {
                  Color color = stackColors[i % stackColors.length];
                  if (data[index].length == 1 &&
                      barColors != null &&
                      index < barColors.length) {
                    color = barColors[index];
                  }
                  stacks.add(
                    BarChartRodStackItem(
                        bottom, bottom + data[index][i], color),
                  );
                  bottom += data[index][i];
                }
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: bottom,
                      rodStackItems: stacks,
                      width: barWidth,
                      borderRadius: BorderRadius.zero,
                    ),
                  ],
                );
              }),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    interval: maxY / 10,
                    reservedSize: 20,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        value.toInt().toString(),
                        style:
                            const TextStyle(fontSize: 10, color: Colors.black),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: rotateBottom ? 100 : 32,
                    getTitlesWidget: (value, meta) {
                      final int idx = value.toInt();
                      if (idx >= 0 && idx < bottomLabels.length) {
                        Widget text = Text(
                          bottomLabels[idx],
                          style:
                              const TextStyle(fontSize: 7, color: Colors.black),
                        );
                        if (rotateBottom) {
                          return SideTitleWidget(
                            axisSide: meta.axisSide,
                            space: 4,
                            child: RotatedBox(
                              quarterTurns: -1,
                              child: text,
                            ),
                          );
                        }
                        return SideTitleWidget(
                          axisSide: meta.axisSide,
                          space: 4,
                          child: text,
                        );
                      }
                      return const Text('');
                    },
                  ),
                ),
                topTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles:
                    const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                horizontalInterval: maxY / 10,
                getDrawingHorizontalLine: (value) {
                  return FlLine(
                    color: Colors.grey.withOpacity(0.3),
                    strokeWidth: 1,
                  );
                },
              ),
              borderData: FlBorderData(
                show: true,
                border: const Border(
                  bottom: BorderSide(color: Colors.grey, width: 1),
                  left: BorderSide(color: Colors.transparent),
                  right: BorderSide(color: Colors.transparent),
                  top: BorderSide(color: Colors.transparent),
                ),
              ),
              barTouchData: BarTouchData(enabled: false),
            ),
          ),
          // Overlay counts inside each stacked section (kept entirely within bar area)
          ...List.generate(data.length, (groupIndex) {
            double cumulative = 0;
            return Column(
              children: List.generate(data[groupIndex].length, (stackIndex) {
                double segmentValue = data[groupIndex][stackIndex];
                double segmentBottom = cumulative;
                cumulative += segmentValue;

                // Calculate pixel positions within the plot area (accounting for reserved spaces)
                double topPx = (1 - (cumulative / maxY)) * chartHeightAvail;
                double bottomPx =
                    (1 - (segmentBottom / maxY)) * chartHeightAvail;
                double centerY = (topPx + bottomPx) / 2;

                // X within plot area plus left padding to align over bars
                double groupX = leftPad +
                    groupIndex * (spacePerBar + groupSpacing) +
                    spacePerBar / 2;

                return Positioned(
                  left: groupX - barWidth / 2,
                  top: centerY - 6, // keep label centered within the segment
                  child: SizedBox(
                    width: barWidth,
                    child: Center(
                      child: Text(
                        segmentValue.toInt().toString(),
                        style: const TextStyle(
                          fontSize: 6,
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            );
          }).expand((e) => e.children).toList(),
        ],
      );
    });
  }

  // Small circular arrow button used to page left/right over the PageView
  Widget _arrowButton(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(icon, size: 24),
        ),
      ),
    );
  }

  // Wrapper that visually disables the arrow and blocks taps when not enabled
  Widget _navArrow(bool enabled, IconData icon, VoidCallback onTap) {
    return Opacity(
      opacity: enabled ? 1.0 : 0.35,
      child: IgnorePointer(
        ignoring: !enabled,
        child: _arrowButton(icon, onTap),
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
