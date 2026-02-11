import 'package:flutter/material.dart';

import '../../constants/Constant.dart';
import '../../constants/Theme.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/drawer.dart';

class PerformanceData {
  final String doctorName;
  final String clinicName;
  final String timeSpent;
  final String avgPatients;
  final String avgWait;
  final Map<String, String> revenueToday;
  final Map<String, String> revenueMonth;
  final Map<String, String> patientsMonth;
  final Map<String, String> patientsYear;
  final double clinicPercent;
  final double videoPercent;
  final int totalAppointments;

  PerformanceData({
    required this.doctorName,
    required this.clinicName,
    required this.timeSpent,
    required this.avgPatients,
    required this.avgWait,
    required this.revenueToday,
    required this.revenueMonth,
    required this.patientsMonth,
    required this.patientsYear,
    required this.clinicPercent,
    required this.videoPercent,
    required this.totalAppointments,
  });
}

class NewPerformanceScreen extends StatefulWidget {
  const NewPerformanceScreen({super.key});

  @override
  State<NewPerformanceScreen> createState() => _NewPerformanceScreenState();
}

class _NewPerformanceScreenState extends State<NewPerformanceScreen> {
  final Color primaryBlue = ArgonColors.primary;
  final Color bgGrey = const Color(0xFFF8F9FB);
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  bool isABDMEnabled = true;
  bool searchFlag = false;
  String selectedPeriod = "Month"; // Dynamic state for period selector

  // Mock API Call
  Future<PerformanceData> _fetchPerformanceData() async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network
    return PerformanceData(
      doctorName: "Dr. Sayoni Ghosh",
      clinicName: "Lifewave Health",
      timeSpent: "27.71h",
      avgPatients: "61.0",
      avgWait: "5m",
      revenueToday: {
        "Billed": "₹1000",
        "Pending": "₹1000",
        "Collected": "₹500"
      },
      revenueMonth: {
        "Billed": "₹3000",
        "Pending": "₹3000",
        "Collected": "₹100"
      },
      patientsMonth: {"Total": "6", "New": "4", "Repeat": "2"},
      patientsYear: {"Total": "4", "New": "-", "Repeat": "-"},
      clinicPercent: 0.9475,
      videoPercent: 0.0525,
      totalAppointments: 305,
    );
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
        onRefresh: (bool value) => setState(() => searchFlag = !searchFlag),
      ),
      backgroundColor: bgGrey,
      drawer: ArgonDrawer(currentPage: Constant.performance),
      body: FutureBuilder<PerformanceData>(
        future: _fetchPerformanceData(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError)
            return const Center(child: Text("Error loading data"));
          final data = snapshot.data!;
          return SingleChildScrollView(
            child: Column(
              children: [
                // ... Search Logic remains the same ...
                _buildProfileHeader(data),

                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      // _buildProfileHeader(data),
                      const SizedBox(height: 10),
                      _buildTopMetrics(data),
                      const SizedBox(height: 16),
                      _buildSectionCard(
                        icon: "assets/img/rupee.png", //Icons.currency_rupee,
                        iconBg: Colors.blue[50]!,
                        iconColor: Colors.blue,
                        title: "Revenue",
                        content: Row(
                          children: [
                            _buildStatBox("Today", data.revenueToday),
                            const SizedBox(width: 12),
                            _buildStatBox("This Month", data.revenueMonth),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildSectionCard(
                        icon: "assets/img/patient.png", //Icons.group_outlined,
                        iconBg: Colors.purple[50]!,
                        iconColor: Colors.purple,
                        title: "Patients",
                        content: Row(
                          children: [
                            _buildStatBox("Current Month", data.patientsMonth),
                            const SizedBox(width: 12),
                            _buildStatBox("Year to Date", data.patientsYear),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildDistributionCard(data),
                      const SizedBox(height: 16),
                      _buildABDMCard(),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatBox(String title, Map<String, String> data) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
            color: Colors.grey[50], borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.bold,
                    fontSize: 12)),
            const SizedBox(height: 8),
            ...data.entries.map((e) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(e.key,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12)),
                      Text(e.value,
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                              color: e.value.contains('₹')
                                  ? (e.key == "Billed"
                                      ? Colors.blue
                                      : e.key == "Pending"
                                          ? Colors.orange
                                          : Colors.green)
                                  : Colors.blue)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(
      { //required IconData icon,
      required String icon,
      required Color iconBg,
      required Color iconColor,
      required String title,
      required Widget content}) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(children: [
              Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                      color: iconBg, borderRadius: BorderRadius.circular(8)),
                  child: Image.asset(
                    icon,
                    width: 20,
                    height: 20,
                    color: iconColor,
                  ) /*Icon(icon, color: iconColor, size: 20)*/),
              const SizedBox(width: 12),
              Text(title,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 16),
            content,
          ],
        ),
      ),
    );
  }

  // --- Dynamic UI Methods ---
// Logic to extract initials
  String getInitials(String name) {
    // Remove "Dr. " if it exists to get to the actual name
    String cleanName = name.replaceAll('Dr. ', '').trim();
    List<String> parts = cleanName.split(' ');

    String firstInitial = parts.isNotEmpty ? parts[0][0] : '';
    String lastInitial = parts.length > 1 ? parts.last[0] : '';

    return (firstInitial + lastInitial).toUpperCase();
  }

  Widget _buildProfileHeader(PerformanceData data) {
    String initials = getInitials(data.doctorName);
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF2160FD), // Bright blue top-left
                      Color(0xFF4CAF50), // Greenish bottom-right
                    ],
                  ),
                ),
                child: Center(
                  child: Text(initials,
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(data.doctorName,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold)),
                  Text(data.clinicName,
                      style: const TextStyle(color: Colors.grey, fontSize: 14)),
                ],
              )
            ],
          ),
          const SizedBox(height: 20),
          _buildPeriodSelector(),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Container(
      decoration: BoxDecoration(
          color: Colors.grey[200], borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: ["Today", "Week", "Month"]
            .map((p) => _buildPeriodBtn(p, selectedPeriod == p))
            .toList(),
      ),
    );
  }

  Widget _buildPeriodBtn(String label, bool active) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => selectedPeriod = label),
        child: Container(
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: active ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: active
                ? [const BoxShadow(color: Colors.black12, blurRadius: 4)]
                : [],
          ),
          child: Text(label,
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 12,
                  color: active ? Colors.blue : Colors.grey,
                  fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildTopMetrics(PerformanceData data) {
    return Row(
      children: [
        _buildMetricCard(
          "TIME SPENT",
          data.timeSpent,
          "$selectedPeriod | 27.71h Total",
          "assets/img/clock.png", //Icons.access_time,
          Colors.blue,
          0.2,
          Colors.blue[50]!,
        ),
        _buildMetricCard(
            "AVG PATIENTS",
            data.avgPatients,
            "$selectedPeriod | 1.15 Today",
            "assets/img/agent.png", //Icons.person_outline,
            Colors.green,
            0.6,
            const Color(0xFFE6F4EA)),
        _buildMetricCard(
            "AVG WAIT",
            data.avgWait,
            "$selectedPeriod | 0m Today",
            "assets/img/hourglass.png" // Icons.hourglass_empty
            ,
            Colors.orange,
            0.1,
            const Color(0xFFFFF3E0)),
      ],
    );
  }

  Widget _buildMetricCard(
      String title,
      String val,
      String sub,
      String icon, //IconData icon,
      Color color,
      double progress,
      Color iconBg) {
    return Expanded(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(title,
                    style: const TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey)),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                      color: iconBg, borderRadius: BorderRadius.circular(6)),
                  child: Image.asset(
                    icon,
                    width: 13,
                    height: 13,
                    color: color,
                  ) /*Icon(icon, size: 16, color: color)*/,
                ),
              ]),
              const SizedBox(height: 8),
              Text(val,
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.bold)),
              Text(sub,
                  style: const TextStyle(fontSize: 8, color: Colors.grey)),
              const SizedBox(height: 10),
              LinearProgressIndicator(
                  value: progress,
                  backgroundColor: Colors.grey[200],
                  color: color,
                  minHeight: 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDistributionCard(PerformanceData data) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            SizedBox(
              height: 70,
              width: 70,
              child: CircularProgressIndicator(
                  value: data.clinicPercent,
                  strokeWidth: 10,
                  color: Colors.blue,
                  backgroundColor: Colors.green),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                children: [
                  _distRow(
                      "Clinic",
                      "${(data.clinicPercent * 100).toStringAsFixed(1)}%",
                      Colors.blue),
                  _distRow(
                      "Video",
                      "${(data.videoPercent * 100).toStringAsFixed(1)}%",
                      Colors.green),
                  const SizedBox(height: 8),
                  Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                          "${data.totalAppointments} total appointments",
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 12))),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  static Widget _distRow(String label, String val, Color color) {
    return Row(children: [
      Icon(Icons.circle, size: 10, color: color),
      const SizedBox(width: 8),
      Text(label, style: const TextStyle(fontSize: 12, color: Colors.black)),
      const Spacer(),
      Text(val,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
    ]);
  }

  Widget _buildABDMCard() {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: Colors.blue[50], borderRadius: BorderRadius.circular(8)),
          child: Image.asset(
            "assets/img/database.png",
            width: 30,
            height: 30,
            color: Colors.blue,
          ),
        ),
/*const Icon(Icons.storage, color: Colors.blue)),*/
        title: const Text("ABDM Integration",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        subtitle: const Text(
          "Share health records with patients",
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
        trailing: Switch(
          value: isABDMEnabled,
          activeColor: Colors.white,
          activeTrackColor: Colors.green,
          onChanged: (v) => setState(() => isABDMEnabled = v),
        ),
      ),
    );
  }
}
