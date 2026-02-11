import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:get_storage/get_storage.dart';

import '../../../Controller/consultation_manual_controller.dart';
import '../../../Model/Appointment/GetAppointments.dart';
import '../../../Model/clinic/select_clinic_response.dart';
import '../../../constants/Constant.dart';
import '../../../constants/Theme.dart';
import '../../../widgets/app_bar.dart';
import '../../../widgets/drawer.dart';
import '../../../widgets/searchbar.dart';
import 'PrimaryButton.dart';

class PatientVitalsDashboardPage extends StatefulWidget {
  final String? appointmentId;
  late List<dynamic> apiVitals; // from API vital_data
  final Function(List<Map<String, dynamic>>) onSaveVitals;
  final Function(bool) onVitalChanged;

  PatientVitalsDashboardPage(
      {super.key,
      required this.appointmentId,
      required this.apiVitals,
      required this.onSaveVitals,
      required this.onVitalChanged});

  @override
  State<PatientVitalsDashboardPage> createState() =>
      _PatientVitalsDashboardPageState();
}

class _PatientVitalsDashboardPageState
    extends State<PatientVitalsDashboardPage> {
  /* bool searchFlag = false;
  bool isABDMEnabled = true;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  TextEditingController _searchPatientController = TextEditingController();
  Appointments? selectedPatient;
  List<Appointments> filteredPatientData = [];*/
  final TextEditingController temp = TextEditingController();
  final TextEditingController hr = TextEditingController();
  final TextEditingController sys = TextEditingController();
  final TextEditingController dia = TextEditingController();
  final TextEditingController rr = TextEditingController();
  final TextEditingController weight = TextEditingController();
  final TextEditingController height = TextEditingController();
  final TextEditingController bmi = TextEditingController();
  final box = GetStorage();
  final ConsultationManualController _controller =
      ConsultationManualController();

  final rbs = TextEditingController();

  Future<void> _fetchVitals() async {
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
        SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;
    final String appointmentId = widget.appointmentId?.toString() ?? '';

    if (appointmentId.isEmpty) {
      /*setState(() {
        _isLoading = false;
      });*/
      return;
    }

    try {
      /* setState(() {
        _isLoading = true;
      });*/
      final response = await _controller.getVitals(appointmentId, token);
      if (response != null) {
        print("Response Data: ${response.data}");
        if (response.statusCode == 200) {
          final jsonResponse = response.data;
          if (jsonResponse != null && jsonResponse['sData'] != null) {
            var sData = jsonResponse['sData'];
            if (sData['vital_data'] != null) {
              setState(() {
                widget.apiVitals = sData['vital_data'];

                print("e");
              });
            }
            // setState(() {
            //   _isLoading = false;
            // });

            print("Vitals successfully fetched.");
          } else {
            /* setState(() {
              _isLoading = false;
            });*/
          }
        } else {
          /* setState(() {
            _isLoading = false;
          });*/
        }
      } else {
        /* setState(() {
          _isLoading = false;
        });*/
      }
    } catch (e) {
      /* setState(() {
        _isLoading = false;
      });*/
      print("Error during API call: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    _prefillFromApi();
    weight.addListener(_calculateBMI);
    height.addListener(_calculateBMI);
    _addListeners();
  }

  void _addListeners() {
    List<TextEditingController> ctrls = [
      temp,
      hr,
      rr,
      sys,
      dia,
      weight,
      height,
      rbs
    ];

    for (var c in ctrls) {
      c.addListener(() {
        _calculateBMI();
        _checkFormFilled();
        setState(() {});
      });
    }
  }

  void _checkFormFilled() {
    bool isFilled = temp.text.isNotEmpty ||
        hr.text.isNotEmpty ||
        rr.text.isNotEmpty ||
        sys.text.isNotEmpty ||
        dia.text.isNotEmpty ||
        weight.text.isNotEmpty ||
        height.text.isNotEmpty ||
        rbs.text.isNotEmpty;

    widget.onVitalChanged(isFilled);
  }

  // ---------------------------------------------------------------------------
  // PREFILL FROM API
  // ---------------------------------------------------------------------------
  void _prefillFromApi() {
    for (var vital in widget.apiVitals) {
      String code = vital['vital_short_code'];

      for (var field in vital['fields']) {
        String fid = field['field_id'];
        String value = field['value'] ?? "";

        if (code == "Temp") temp.text = value;
        if (code == "HR") hr.text = value;
        if (code == "RR") rr.text = value;
        if (code == "RBS") rbs.text = value;
        if (code == "BMI") bmi.text = value;

        if (code == "Wt") weight.text = value;
        if (code == "Ht") height.text = value;

        if (code == "BP") {
          if (fid == "14") {
            if (value.contains("/")) {
              List<String> bp = value.split("/");

              String sysValue = bp.isNotEmpty ? bp[0].trim() : "";
              String diaValue = bp.length > 1 ? bp[1].trim() : "";

              // Remove '--' if any
              sys.text = sysValue == "--" ? "" : sysValue;
              dia.text = diaValue == "--" ? "" : diaValue;
            } else {
              sys.text = value;
            }
          }
          if (fid == "15") {
            if (value.contains("/")) {
              List<String> bp = value.split("/");

              String sysValue = bp.isNotEmpty ? bp[0].trim() : "";
              String diaValue = bp.length > 1 ? bp[1].trim() : "";

              // Remove '--' if any
              sys.text = sysValue == "--" ? "" : sysValue;
              dia.text = diaValue == "--" ? "" : diaValue;
            } else {
              dia.text = value;
            }
          }
        }
      }
    }
  }

  // ---------------------------------------------------------------------------
  // AUTO CALCULATE BMI
  // ---------------------------------------------------------------------------
  void _calculateBMI() {
    double? w = double.tryParse(weight.text);
    double? h = double.tryParse(height.text);

    if (w != null && h != null && h > 0) {
      double bmiValue = w / ((h / 100) * (h / 100));
      bmi.text = bmiValue.toStringAsFixed(1);
    } else {
      bmi.text = "";
    }
    setState(() {});
  }

  @override
  void dispose() {
    hr.dispose();
    sys.dispose();
    dia.dispose();
    rr.dispose();
    weight.dispose();
    height.dispose();
    bmi.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: ArgonColors.primary,
        automaticallyImplyLeading: false, // ✅ removes default back button
        title: const Text(
          "Patient Vitals Dashboard",
          style: TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.close,
              color: Colors.white,
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ],
        elevation: 0,
      ),

      /* drawer: ArgonDrawer(currentPage: ''),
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
      ),*/
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(0),
        child: Column(
          children: [
            /*if (searchFlag)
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
              ),*/
            /*Container(
              padding: EdgeInsets.symmetric(horizontal: 12),
              height: 60,
              width: double.infinity,
              color: ArgonColors.primary,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Patient Vitals Dashboard",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),

                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),*/
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: _vitalsGrid(),
            ),
            PrimaryButton(
              label: 'Save',
              width: 180,
              isNeedIcon: true,
              onPressed: () async {
                await _fetchVitals();
                widget.onSaveVitals(_prepareVitalsForAPI());
                Navigator.pop(context);
              },
            ),

            /*ElevatedButton(
              onPressed: () async {
                await _fetchVitals();
                widget.onSaveVitals(_prepareVitalsForAPI());
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                //minimumSize: Size(double.infinity, 52),
                backgroundColor: ArgonColors.primary,
                foregroundColor: Colors.white,

                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              */ /*style: ElevatedButton.styleFrom(
                backgroundColor: ArgonColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                minimumSize: const Size(30, 40),
              ),*/ /*
              child: Text(
                "Save",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),*/
            /*SafeArea(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                color: Colors.white,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ArgonColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    await _fetchVitals();
                    widget.onSaveVitals(_prepareVitalsForAPI());
                    Navigator.pop(context);
                  },
                  child: const Text(
                    "Save",
                    style: TextStyle(
                      fontSize: 15,
                      color: ArgonColors.white,
                      //fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),*/
            //const SizedBox(height: 16),
            /*Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0),
              child: bloodPressureTrendCard(),
            ),*/
          ],
        ),
      ),
    );
  }

  /// ===================== VITALS GRID =====================
  Widget _vitalsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _VitalTile(
          iconPath: 'assets/img/cardiogram.png',
          icon: Icons.favorite,
          iconColor: Colors.red,
          controller: [hr],
          label: "Heart Rate",
          status: "Normal",
        ),
        _VitalTile(
          iconPath: 'assets/img/gauge.png',
          icon: Icons.monitor_heart,
          iconColor: Colors.blue,
          controller: [sys, dia],
          label: "Blood Pressure",
          status: "Normal",
        ),
        _VitalTile(
          iconPath: '',
          icon: Icons.air,
          iconColor: const Color(0xFF137333),
          controller: [rr],
          label: "Respiratory Rate",
          status: "Normal",
        ),
        _VitalTile(
          iconPath: 'assets/img/weight-scale.png',
          icon: Icons.monitor_weight,
          iconColor: Colors.purple,
          controller: [weight],
          label: "Weight(kg)",
          status: "+2Kg",
        ),
        _VitalTile(
          iconPath: 'assets/img/size.png',
          icon: Icons.scale,
          iconColor: Colors.indigo,
          controller: [height],
          label: "Height(cm)",
          status: "Stable",
        ),
        _VitalTile(
          iconPath: 'assets/img/calculator.png',
          icon: Icons.fitness_center,
          iconColor: Colors.orange,
          controller: [bmi],
          label: "BMI",
          status: "Overweight",
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // PREPARE API DATA
  // ---------------------------------------------------------------------------
  List<Map<String, dynamic>> _prepareVitalsForAPI() {
    List<Map<String, dynamic>> out = [];

    for (var vital in widget.apiVitals) {
      String code = vital['vital_short_code'] ?? "";
      String id = vital['iVitalID'] ?? "";
      String name = vital['sVitalName'] ?? "";

      List fields = [];

      for (var f in vital['fields']) {
        String fid = f['field_id'];

        fields.add({
          "field_id": fid,
          "value": _getValue(code, fid),
          "field_unit": f['field_unit'],
          "separator": f['separator']
        });
      }

      out.add({
        "vital_id": id,
        "vital_name": name,
        "vital_short_code": code,
        "fields": fields
      });
    }

    return out;
  }

  String _getValue(String code, String fid) {
    switch (code) {
      case "Temp":
        return temp.text;
      case "HR":
        return hr.text;
      case "RR":
        return rr.text;
      case "RBS":
        return rbs.text;
      case "Wt":
        return weight.text;
      case "Ht":
        return height.text;
      case "BMI":
        return bmi.text;

      case "BP":
        final systolic = sys.text.isNotEmpty ? sys.text : "--";
        final diastolic = dia.text.isNotEmpty ? dia.text : "--";

        return "$systolic/$diastolic";
    }
    return "";
  }

  /// ===================== BP TREND =====================
  Widget bloodPressureTrendCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE0E0E0),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// TITLE
          const Text(
            "Blood Pressure Trend",
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),

          /// LEGEND
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _LegendDot(
                  borderColor: Color(0x1FFF0000),
                  color: Colors.red,
                  label: "Systolic"),
              SizedBox(width: 12),
              _LegendDot(
                  borderColor: Color(0x1F0000FF),
                  color: Colors.blue,
                  label: "Diastolic"),
            ],
          ),
          const SizedBox(height: 12),

          /// CHART
          SizedBox(
            height: 200,
            child: Stack(
              children: [
                Padding(
                  /// ✅ creates space for unit + Y-axis
                  padding: const EdgeInsets.only(left: 18),
                  child: LineChart(
                    LineChartData(
                      minY: 70,
                      maxY: 150,
                      gridData: FlGridData(show: false),
                      borderData: FlBorderData(show: false),
                      titlesData: _bpTitles(),
                      lineBarsData: [
                        _systolicLine(),
                        _diastolicLine(),
                      ],
                    ),
                  ),
                ),

                /// ✅ Y-AXIS UNIT
                const Positioned(
                  left: 0,
                  top: 75,
                  child: RotatedBox(
                    quarterTurns: 3,
                    child: Text(
                      "mmHg",
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF666666),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  FlTitlesData _bpTitles() {
    return FlTitlesData(
      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),

      /// LEFT Y-AXIS
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: 10,
          reservedSize: 28, // 🔥 space for values
          getTitlesWidget: (value, _) {
            return Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Text(
                value.toInt().toString(),
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF666666),
                ),
              ),
            );
          },
        ),
      ),

      /// BOTTOM X-AXIS
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: 1,
          getTitlesWidget: (value, _) {
            const days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
            if (value.toInt() >= 0 && value.toInt() < days.length) {
              return Text(
                days[value.toInt()],
                style: const TextStyle(
                  fontSize: 10,
                  color: Color(0xFF666666),
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  LineChartBarData _diastolicLine() {
    return LineChartBarData(
      color: Colors.blue,
      barWidth: 2,
      isCurved: true,
      dotData: FlDotData(
        show: true,
        getDotPainter: (_, __, ___, ____) {
          return FlDotCirclePainter(
            radius: 3,
            color: Colors.blue,
            strokeWidth: 1,
            strokeColor: Colors.white,
          );
        },
      ),
      belowBarData: BarAreaData(
        show: true,
        color: Colors.blue.withOpacity(0.12),
      ),
      spots: const [
        FlSpot(0, 90),
        FlSpot(1, 88),
        FlSpot(2, 86),
        FlSpot(3, 92),
        FlSpot(4, 89),
        FlSpot(5, 87),
        FlSpot(6, 85),
      ],
    );
  }

  LineChartBarData _systolicLine() {
    return LineChartBarData(
      color: Colors.red,
      barWidth: 2,
      isCurved: true,
      dotData: FlDotData(
        show: true,
        getDotPainter: (_, __, ___, ____) {
          return FlDotCirclePainter(
            radius: 3,
            color: Colors.red,
            strokeWidth: 1,
            strokeColor: Colors.white,
          );
        },
      ),
      belowBarData: BarAreaData(
        show: true,
        color: Colors.red.withOpacity(0.12),
      ),
      spots: const [
        FlSpot(0, 140),
        FlSpot(1, 138),
        FlSpot(2, 136),
        FlSpot(3, 142),
        FlSpot(4, 139),
        FlSpot(5, 137),
        FlSpot(6, 135),
      ],
    );
  }
}

/// ===================== VITAL TILE =====================
class _VitalTile extends StatelessWidget {
  final String iconPath;
  final IconData icon;
  final Color iconColor;
  final String label;
  String? status;
  final List<TextEditingController> controller;

  _VitalTile({
    required this.iconPath,
    required this.icon,
    required this.iconColor,
    required this.label,
    this.status,
    required this.controller,
  });

  String getBMIStatus({
    required double bmi,
  }) {
    if (bmi < 18.5) {
      return 'Underweight';
    } else if (bmi >= 18.5 && bmi <= 24.9) {
      return 'Normal';
    } else if (bmi >= 25.0 && bmi <= 29.9) {
      return 'Overweight';
    } else {
      return 'Obese';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // LEFT icon
                iconPath.isNotEmpty
                    ? Image.asset(
                        iconPath,
                        width: 30,
                        height: 30,
                        color: iconColor,
                      )
                    : Icon(icon, size: 30, color: iconColor),

                // pushes label to the right side
                const Spacer(),

                // RIGHT label
                Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFF666666),
                    fontSize: 13,
                  ),
                  textAlign: TextAlign.right,
                  softWrap: true,
                  maxLines: 2,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          /*if (iconPath.isNotEmpty)
            Image.asset(
              iconPath,
              width: 30,
              height: 30,
              color: iconColor,
            ),
          if (iconPath.isEmpty) Icon(icon, color: iconColor, size: 35),*/
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: List.generate(controller.length * 2 - 1, (index) {
              // "/" separator — visually attached
              if (index.isOdd) {
                return const Text(
                  '/',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ArgonColors.primary,
                    height: 1, // tight vertical alignment
                  ),
                );
              }

              final i = index ~/ 2;
              if (label == "BMI") {
                if (controller[i].text.isNotEmpty) {
                  status = getBMIStatus(
                    bmi: double.parse(controller[i].text ?? "0.0"),
                  );
                } else {
                  status = "";
                }
              }
              return SizedBox(
                width: 70, // tighter width
                child: TextField(
                  controller: controller[i],
                  cursorColor: ArgonColors.primary,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: ArgonColors.primary,
                    height: 1, // same line height as "/"
                  ),
                  decoration: const InputDecoration(
                    hintText: "Type here",
                    hintStyle: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF999999),
                    ),
                    isDense: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              );
            }),
          ),

          /*SizedBox(
            height: 30,
            child: TextField(
              controller: controller,
              cursorColor: ArgonColors.primary,
              textAlign: TextAlign.center,
              keyboardType: TextInputType.text,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: ArgonColors.primary,
              ),
              decoration: const InputDecoration(
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),*/
          /* const SizedBox(height: 10),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF666666), fontSize: 13),
          ),*/
          const SizedBox(height: 20),
          if (status != null && status!.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: status == "Underweight"
                    ? const Color(0xFFFFF3E0)
                    : ((status == "Normal" || status == "Stable")
                        ? const Color(0xFFE6F4EA)
                        : const Color(0xFFFCE8E6)),
                borderRadius: const BorderRadius.all(Radius.circular(16)),
              ),
              child: Text(
                status!,
                style: TextStyle(
                  fontSize: 12,
                  color: status == "Underweight"
                      ? Colors.orange
                      : ((status == "Normal" || status == "Stable")
                          ? const Color(0xFF137333)
                          : const Color(0xFFC5221F)),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final Color borderColor;

  final String label;

  const _LegendDot(
      {required this.color, required this.borderColor, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 30, // rectangle width
          height: 10, // rectangle height
          decoration: BoxDecoration(
            color: borderColor, // fill color
            border: Border.all(
              color: color, // border color
              width: 2, // border thickness
            ),
          ),
        ),

        /*
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),*/
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF666666)),
        ),
      ],
    );
  }
}

class StatusResult {
  final String value;
  final String category;
  final Color color;
  final Color bgColor;

  StatusResult(
      {required this.value,
      required this.category,
      required this.color,
      required this.bgColor});
}
