import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../Controller/consultation_manual_controller.dart';
import '../../Model/clinic/select_clinic_response.dart';
import '../../constants/Constant.dart';
import '../../constants/Theme.dart';

class VitalsScreen extends StatefulWidget {
  final String? appointmentId;
  late List<dynamic> apiVitals; // from API vital_data
  final Function(List<Map<String, dynamic>>) onSaveVitals;
  final Function(bool) onVitalChanged;

  VitalsScreen(
      {super.key,
      required this.appointmentId,
      required this.apiVitals,
      required this.onSaveVitals,
      required this.onVitalChanged});

  @override
  State<VitalsScreen> createState() => _VitalsScreenState();
}

class _VitalsScreenState extends State<VitalsScreen> {
  final temp = TextEditingController();
  final hr = TextEditingController();
  final rr = TextEditingController();
  final sys = TextEditingController();
  final dia = TextEditingController();
  final weight = TextEditingController();
  final height = TextEditingController();
  var bmi = "";
  final rbs = TextEditingController();
  final box = GetStorage();
  final ConsultationManualController _controller =
      ConsultationManualController();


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
        if (code == "BMI") bmi = value;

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
      bmi = bmiValue.toStringAsFixed(1);
    } else {
      bmi = "";
    }
    setState(() {});
  }

  // ---------------------------------------------------------------------------
  // BEAUTIFUL UI FIELD BOX
  // ---------------------------------------------------------------------------
  BoxDecoration fieldBox() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black12.withOpacity(0.05),
          blurRadius: 8,
          offset: Offset(0, 3),
        )
      ],
      border: Border.all(color: Colors.grey.shade200),
    );
  }

  Widget item(String label, TextEditingController c) {
    return Container(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style:
                    const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Container(
              decoration: fieldBox(),
              child: TextField(
                controller: c,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 12),
                decoration: const InputDecoration(
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget bpRow() {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Container(
              decoration: fieldBox(),
              child: TextField(
                controller: sys,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  // labelText: "SYS",
                  labelStyle: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4),
          child: Text("/", style: TextStyle(fontSize: 16)),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Container(
              decoration: fieldBox(),
              child: TextField(
                controller: dia,
                keyboardType: TextInputType.number,
                style: const TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  // labelText: "DIA",
                  labelStyle: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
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
        return bmi;

      case "BP":
        final systolic = sys.text.isNotEmpty ? sys.text : "--";
        final diastolic = dia.text.isNotEmpty ? dia.text : "--";

        return "$systolic/$diastolic";
    }
    return "";
  }

  // ---------------------------------------------------------------------------
  // BUILD UI
  // ---------------------------------------------------------------------------
  Widget build(BuildContext context) {
    return Drawer(
      child: Scaffold(
        backgroundColor: Colors.white,

        // 👇 allows fields to move up while Save button stays fixed
        resizeToAvoidBottomInset: true,

        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 15),
              // ------------------ FIXED HEADER ------------------
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: const Text(
                    "Vitals",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Divider(),
              ),



              // ------------------ SCROLLABLE CONTENT ------------------
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      item("Temperature (F)", temp),
                      item("Heart Rate (bpm)", hr),
                      item("Resp Rate (rpm)", rr),
                      item("RBS (mg/dL)", rbs),

                      const SizedBox(height: 6),
                      const Padding(
                        padding: EdgeInsets.only(left: 6, top: 6),
                        child: Text(
                          "Blood Pressure (mmHg)",
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),

                      bpRow(),
                      item("Weight (kg)", weight),
                      item("Height (cm)", height),

                      if (bmi.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Row(
                            children: [
                              const Text("BMI : ",
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600)),
                              Text(bmi,
                                  style: const TextStyle(
                                      fontSize: 12,
                                      color: ArgonColors.primary,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),

                      const SizedBox(height: 0), // space above keyboard
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        // ------------------ FIXED SAVE BUTTON ------------------
        bottomNavigationBar: SafeArea(
          child: Container(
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
              },
              child: const Text(
                "Save",
                style: TextStyle(
                  fontSize: 12,
                  color: ArgonColors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/*

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../constants/Theme.dart';

class VitalsScreen extends StatefulWidget {
  final Function(Map<String, String>) onAddVital;
  Map<String, String> vital;

  VitalsScreen({required this.onAddVital, required this.vital});

  @override
  State<VitalsScreen> createState() => _BeautifulVitalsState();
}

class _BeautifulVitalsState extends State<VitalsScreen> {
  final temp = TextEditingController();
  final hr = TextEditingController();
  final rr = TextEditingController();
  final sys = TextEditingController();
  final dia = TextEditingController();
  final weight = TextEditingController();
  final height = TextEditingController();
  final bmi = TextEditingController();
  final rbs = TextEditingController();

  @override
  void initState() {
    super.initState();

    temp.text = widget.vital['Temp']??'';
    hr.text = widget.vital['HR']??'';
    rr.text = widget.vital['RR']??'';
    sys.text = widget.vital['sys']??'';
    dia.text = widget.vital['dia']??'';
    weight.text = widget.vital['Wt']??'';
    height.text = widget.vital['Ht']??'';
    bmi.text = widget.vital['BMI']??'';
    rbs.text = widget.vital['RBS']??'';

    weight.addListener(calculateBMI);
    height.addListener(calculateBMI);
  }

  // 🔵 Auto Calculate BMI
  void calculateBMI() {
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

  BoxDecoration fieldBox() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(
          color: Colors.black12.withOpacity(0.05),
          blurRadius: 8,
          offset: Offset(0, 3),
        )
      ],
      border: Border.all(color: Colors.grey.shade200),
    );
  }

  Widget item(String label, TextEditingController c) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Container(
              decoration: fieldBox(),
              child: TextField(
                controller: c,
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  border: InputBorder.none,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget bpRow() {
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Container(
              decoration: fieldBox(),
              child: TextField(
                controller: sys,
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  labelText: "SYS",
                  labelStyle: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text("/", style: TextStyle(fontSize: 16)),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: Container(
              decoration: fieldBox(),
              child: TextField(
                controller: dia,
                keyboardType: TextInputType.number,
                style: TextStyle(fontSize: 12),
                decoration: InputDecoration(
                  labelText: "DIA",
                  labelStyle: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                  border: InputBorder.none,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Container(
          color: Colors.white,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 15),
                  Text("Vitals",
                      style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),

                  // Row 1
                  Row(
                    children: [
                      item("Temperature (°C)", temp),
                      item("Heart Rate (bpm)", hr),
                    ],
                  ),

                  // Row 2
                  Row(
                    children: [
                      item("Resp Rate (rpm)", rr),
                      item("RBS (mg/dL)", rbs),
                    ],
                  ),

                  SizedBox(height: 6),

                  Padding(
                    padding: const EdgeInsets.only(left: 6, top: 6),
                    child: Text("Blood Pressure (mmHg)",
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,)),
                  ),

                  bpRow(),
                  SizedBox(height: 6),

                  // Row 3 → Weight + Height
                  Row(
                    children: [
                      item("Weight (kg)", weight),
                      item("Height (cm)", height),
                    ],
                  ),

                  // Row 4 → BMI Full Width
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "BMI",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 4),
                        Container(
                          decoration: fieldBox(),
                          child: TextField(
                            controller: bmi,
                            readOnly: true,
                            style: TextStyle(fontSize: 12),
                            decoration: InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 5),
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: 16),

                  // Save Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: ArgonColors.white,
                        //padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                     //   elevation: 1.5,
                      ),
                      onPressed: () {
                        widget.vital = {
                          'Temp': temp.text ?? '',
                          'HR': hr.text ?? '',
                          'BMI': bmi.text ?? '',
                          'RR': rr.text ?? '',
                          'Ht': height.text ?? '',
                          'Wt': weight.text ?? '',
                          'RBS': rbs.text ?? '',
                          'sys': sys.text ?? '',
                          'dia': dia.text ?? '',
                        };
                        widget.onAddVital(widget.vital);
                      },
                      child: Text(
                        "Add Vital",
                        style: TextStyle(
                          fontSize: 12,
                            color: ArgonColors.primary,fontWeight: FontWeight.bold
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
*/
