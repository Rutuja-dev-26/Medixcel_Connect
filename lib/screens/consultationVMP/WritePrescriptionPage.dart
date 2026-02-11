import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../Model/Appointment/GetAppointmentData.dart';
import '../../Model/Appointment/GetAppointments.dart';
import '../../Model/ConsultationManual/GetPrescriptionsMedicine.dart';
import '../../constants/Theme.dart';
import '../../constants/utils.dart';
import 'Widgets/AddMedicationSheet.dart';
import 'Widgets/DiagnosisCard.dart';
import 'Widgets/DiagnosisChip.dart';
import 'Widgets/MedicationCard.dart';
import 'Widgets/PrimaryButton.dart';
import 'Widgets/RecommendationCard.dart';

class Medication {
  final String name;
  final String dosage;
  final String timing;
  final String frequency;
  final String duration;

  Medication(
      this.name, this.dosage, this.timing, this.frequency, this.duration);
}

/*class WritePrescriptionPage extends StatelessWidget {
  final Appointments appointment;
  final AppointmentData? appointmentData;
  const WritePrescriptionPage(
      {super.key, required this.appointment, this.appointmentData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _section("Complaints / Symptoms",
                controllerText: "Headache for 3 days, mild fever"),
            _section("Doctor Notes",
                controllerText: "BP improving, lifestyle advice needed"),
            const SizedBox(height: 12),
            const Text("Diagnosis"),
            Wrap(
              spacing: 8,
              children: const [
                DiagnosisChip(label: "Hypertension"),
                DiagnosisChip(label: "Diabetes"),
              ],
            ),
            const SizedBox(height: 16),
            const Text("Current Prescription"),
            MedicationCard(
              name: "Telmisartan 40mg",
              spec: "1 tab • Once daily • After meal",
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  builder: (_) => const AddMedicationSheet(),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text("Add Medication"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(String title, {String? controllerText}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        TextField(
          maxLines: 2,
          controller: TextEditingController(text: controllerText),
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}*/
class WritePrescriptionPage extends StatefulWidget {
  final Appointments appointment;
  final AppointmentData? appointmentData;
  final List<Prescriptions>? meds;
  bool isVitalsFilled = false;
  TextEditingController complaintsController;
  TextEditingController icdController;
  TextEditingController diagnosisController;
  TextEditingController doctorNotesController;
  TextEditingController instructionController;

  List<Map<String, String>> selectedICDItems;
  List<String?> added;
  TextEditingController followupDateController;
  List<Prescriptions>? selectedPrescriptionList;

  WritePrescriptionPage({
    super.key,
    required this.appointment,
    this.appointmentData,
    required this.meds,
    required this.isVitalsFilled,
    required this.complaintsController,
    required this.icdController,
    required this.diagnosisController,
    required this.doctorNotesController,
    required this.instructionController,
    required this.selectedICDItems,
    required this.added,
    required this.followupDateController,
    required this.selectedPrescriptionList,
  });

  @override
  State<WritePrescriptionPage> createState() => _WritePrescriptionPageState();
}

class _WritePrescriptionPageState extends State<WritePrescriptionPage> {
  /*// late TextEditingController _symptomsController = new TextEditingController();
  late TextEditingController _doctorNotesController =
      new TextEditingController();
  late TextEditingController _instructionController =
      new TextEditingController();
  late TextEditingController icdController = new TextEditingController();
  List<Map<String, String>> selectedICDItems = [];

  late TextEditingController _diagnosisController = new TextEditingController();
 */
  //late List<String?> added = [];
  bool showDignosis = false;
  String selectedFollowUp = "1 month";
  DateTime? customDate;

  DateTime appointmentDate = DateTime.now();

  /* final List<Medication> medicationList = [
    Medication(
      "Telmisartan 40mg",
      "1 Tab",
      "After meal",
      "Once daily",
      "30",
    ),
    Medication(
      "Metformin 500mg",
      "1 Tab",
      "With meal",
      "Twice daily",
      "30",
    ),
    Medication(
      "Atorvastatin 20mg",
      "1 Tab",
      "After meal",
      "Twice daily",
      "30",
    ),
  ];
*/
  final List<String> diagnosisList = [
    "Hypertension Stage 2",
    "Type 2 Diabetes",
    "Dyslipidemia",
  ];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    final rawDate = widget.appointment.date; // "2026-01-05"

    DateTime appointmentDate = DateFormat('yyyy-MM-dd').parse(rawDate!);

    print("appointmentDate : ${appointmentDate.toString()}");
    try {
      if (widget.followupDateController.text.isNotEmpty) {
        DateTime followUpDate =
            DateFormat('yyyy-MM-dd').parse(widget.followupDateController.text);
        final dateText =
            widget.followupDateController.text.replaceAll('-', '/');

        followUpDate = DateFormat('dd/MM/yyyy').parse(dateText);

        print("followUpDate : ${widget.followupDateController.text}");

        DateTime oneWeekDate = appointmentDate.add(const Duration(days: 7));
        DateTime twoWeekDate = appointmentDate.add(const Duration(days: 14));
        DateTime oneMonthDate = _addOneMonth(appointmentDate);
        print(
            "Date :oneWeekDate ${oneWeekDate.toString()} twoWeekDate ${twoWeekDate.toString()} oneMonthDate ${oneMonthDate.toString()}");

        String label = "";
        if (followUpDate == oneWeekDate) {
          label = "1 week";
        } else if (followUpDate == twoWeekDate) {
          label = "2 weeks";
        } else if (followUpDate == oneMonthDate) {
          label = "1 month";
        } else {
          label = "Custom";
        }

        customDate = followUpDate;
        selectedFollowUp = label;

        /*final dateText =
            widget.followupDateController.text.replaceAll('-', '/');

        customDate = DateFormat('dd/MM/yyyy').parse(dateText);*/
      } else {
        DateTime updatedDate = _addOneMonth(appointmentDate);

        String formattedDate = DateFormat('dd/MM/yyyy').format(updatedDate);

        customDate = DateFormat('dd/MM/yyyy').parse(formattedDate);
        widget.followupDateController.text = customDate.toString();

        selectedFollowUp = "1 month";
      }
    } catch (e) {
      print(e);
    }
    /* widget.complaintsController.text = "Headache for 3 days, mild fever, fatigue";
    _doctorNotesController.text =
        "Patient reports improved adherence to medication. BP readings show moderate improvement (140/90 mmHg). Needs lifestyle counseling.";
    _instructionController.text =
        "1. Take medications as prescribed\n2. Follow low-sodium diet\n3. Regular walking for 30 mins daily\n4. Monitor BP twice daily";
*/
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(0.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader("Complaints/Symptoms"),
                      _buildTextBox(widget.complaintsController, ""),
                    ]),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildSectionHeader("Diagnosis"),
                          /* GestureDetector(
                              onTap: () {
                                if (showDignosis &&
                                    _diagnosisController.text.isNotEmpty) {
                                  setState(() {
                                    diagnosisList
                                        .add(_diagnosisController.text);
                                    _diagnosisController.text = "";
                                  });
                                }
                                setState(() {
                                  showDignosis = !showDignosis;
                                });
                              },
                              child: const Icon(Icons.add, color: Colors.blue)),*/
                        ],
                      ),
                      const SizedBox(height: 8),
                      DiagnoseCard(
                        selectedICDItems: widget.selectedICDItems ?? [],
                        icdController: widget.icdController,
                        onSelectedChanged: (list) {
                          setState(() {
                            widget.selectedICDItems = list;
                          });
                          print("Selected ICD list: $list");
                        },
                      ),
                      //if (showDignosis)
                      const SizedBox(height: 8),
                      //if (showDignosis)
                      // _buildSectionHeader("Diagnosis"),
                      _buildTextBox(
                          widget.diagnosisController, "Enter Diagnosis"),
                      /* const SizedBox(height: 8),

                      Wrap(
                        spacing: 8,
                        children: diagnosisList
                            .map((diagnosis) =>
                                _buildDiagnosisChip(context, diagnosis))
                            .toList(),
                      ),*/

                      const SizedBox(height: 20),
                      _buildSectionHeader("Doctor Notes"),
                      _buildTextBox(
                          widget.doctorNotesController, "Doctor Notes"),
                    ]),
              ),
            ),
            const SizedBox(height: 10),
            Container(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader("Current Prescription"),
                      /*Column(
                        children: [
                          ...widget.selectedPrescriptionList.asMap().entries.map(
                                (entry) => _buildMedicationItem(
                                  entry.key,
                                  entry.value,
                                ),
                              ),
                        ],
                      ),*/
                      Column(
                        children: [
                          ...(widget.selectedPrescriptionList ?? [])
                              .asMap()
                              .entries
                              .map(
                                (entry) => _buildMedicationItem(
                                  entry.key,
                                  entry.value,
                                ),
                              ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: CustomPaint(
                          painter: DashedRectPainter(
                            color: Colors.grey.shade400,
                            strokeWidth: 1,
                            radius: 8,
                            dashPattern: const [6, 4],
                          ),
                          child: Container(
                            width: double.infinity,
                            height: 45,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF8F9FA),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () {
                                _openMedicationDialog(context);
                              },
                              child: const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.add,
                                    size: 18,
                                    color: ArgonColors.primary,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    "Add Medication",
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: ArgonColors.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ]),
              ),
            ),
            const SizedBox(height: 10),
            RecommendationCard(
              added: widget.added,
            ),
            const SizedBox(height: 10),
            Container(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionHeader("Follow-up & Instructions"),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _buildFollowUpButton(
                              context, "1 week", selectedFollowUp == "1 week"),
                          _buildFollowUpButton(context, "2 weeks",
                              selectedFollowUp == "2 weeks"),
                          _buildFollowUpButton(context, "1 month",
                              selectedFollowUp == "1 month"),
                          _buildFollowUpButton(
                            context,
                            "Custom...",
                            selectedFollowUp == "Custom",
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      _buildSectionHeader("Instructions"),
                      _buildTextBox(
                          widget.instructionController, "Instructions"),
                    ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openMedicationDialog(BuildContext context,
      {Prescriptions? medication, int? index}) {
    final nameController =
        TextEditingController(text: medication?.drugName ?? "");
    final dosageController =
        TextEditingController(text: medication?.dosage ?? "");
    final durationController =
        TextEditingController(text: medication?.duration ?? "");

    Prescriptions? selectedPres = medication;
    String frequency = "";
    String timing = "";
    try {
      frequency = (medication?.frequency?.isNotEmpty ?? false) &&
              (medication?.frequency != "0")
          ? medication!.frequency!
          : "Select frequency";

      timing = (medication?.timing?.isNotEmpty ?? false)
          ? medication!.timing!
          : "Select timing";
    } catch (e) {
      print(e);
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              bottom:
                  MediaQuery.of(context).viewInsets.bottom, // 👈 keyboard fix
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: StatefulBuilder(
                builder: (context, setStateDialog) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// Header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text("Add Medication",
                              style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF333333))),
                          IconButton(
                            icon: const Icon(Icons.close, size: 20),
                            onPressed: () {
                              Navigator.pop(context);
                            },
                          )
                        ],
                      ),

                      Container(
                        color: Colors.white,
                        child: const Divider(
                          thickness: 0.5,
                          color: Color(0xFF999999),
                        ),
                      ),
                      const SizedBox(height: 6),
                      MedicineSearchTextField(
                        label: "Medication Name",
                        hint: "e.g.,Paracetamol 500mg",
                        controller: nameController,
                        medicines: widget.meds!,
                        onSelected: (med) {
                          setStateDialog(() {
                            nameController.text = med.drugName!;
                            selectedPres = med;
                          });
                        },
                      ),

                      /* _dialogTextField("Medication Name", nameController,
                          hint: "e.g.,Paracetamol 500mg"),*/
                      _dialogTextField("Dosage", dosageController,
                          hint: "e.g.,1 tablet"),

                      _dialogDropdown(
                        label: "Frequency",
                        value: frequency,
                        items: const [
                          "Select frequency",
                          "Once daily",
                          "Twice daily",
                          "Three times daily",
                          "Four times daily",
                          "Every 6 hours",
                          "Every 8 hours",
                          "Every 12 hours",
                          "As needed",
                        ],
                        onChanged: (v) => setStateDialog(() => frequency = v),
                      ),

                      _dialogDropdown(
                        label: "Timing",
                        value: timing,
                        items: const [
                          "Select timing",
                          "Before meal",
                          "After meal",
                          "With meal",
                          "Empty stomach",
                          "Morning",
                          "Night",
                          "Bedtime"
                        ],
                        onChanged: (v) => setStateDialog(() => timing = v),
                      ),

                      _dialogDurationTextField(
                          "Duration (Days)", durationController,
                          hint: "e.g.,7"),

                      const SizedBox(height: 16),

                      Container(
                        color: Colors.white,
                        child: const Divider(
                          thickness: 0.5,
                          color: Color(0xFF999999),
                        ),
                      ),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          SecondaryButton(
                            label: "Cancel",
                            width: 140,
                            onPressed: () => Navigator.pop(context),
                          ),
                          const SizedBox(width: 8),
                          PrimaryButton(
                            label: "Save",
                            isNeedIcon: true,
                            width: 140,
                            onPressed: () {
                              if (selectedPres == null) {
                                Utils.showToastMessage(
                                    'Please select medication name');
                                return;
                              }

                              final Prescriptions newMed = Prescriptions(
                                drugId: selectedPres!.drugId,
                                strength: selectedPres!.strength,
                                rOA: selectedPres!.rOA,
                                days: selectedPres!.days,
                                instructions: selectedPres!.instructions,
                                formulation: selectedPres!.formulation,
                                drugName: nameController.text,
                                dosage: dosageController.text,
                                timing: timing == "Select timing" ? "" : timing,
                                frequency: frequency == "Select frequency"
                                    ? ""
                                    : frequency,
                                duration: durationController.text,
                              );

                              setState(() {
                                if (index == null) {
                                  widget.selectedPrescriptionList?.add(newMed);
                                } else {
                                  widget.selectedPrescriptionList?[index] =
                                      newMed;
                                }
                              });
                              Navigator.pop(context);
                            },
                          ),
                        ],
                      ),
                      /*Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,//Color(0xFFF8F9FA),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                              side: BorderSide(
                                color: Colors.grey.shade300, // border color
                                width: 1,
                              ),
                              elevation:
                                  0, // flat look (recommended for cancel)
                            ),
                            onPressed: () => Navigator.pop(context),
                            child: const Text(
                              "Cancel",
                              style: TextStyle(
                                fontSize: 14,
                                color: Color(0xFF666666),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ArgonColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: () {
                              if (selectedPres == null) {
                                Utils.showToastMessage(
                                    'Please select medication name');
                                return;
                              }

                              final Prescriptions newMed = Prescriptions(
                                drugId: selectedPres!.drugId,
                                strength: selectedPres!.strength,
                                rOA: selectedPres!.rOA,
                                days: selectedPres!.days,
                                instructions: selectedPres!.instructions,
                                formulation: selectedPres!.formulation,
                                drugName: nameController.text,
                                dosage: dosageController.text,
                                timing: timing == "Select timing" ? "" : timing,
                                frequency: frequency == "Select frequency"
                                    ? ""
                                    : frequency,
                                duration: durationController.text,
                              );

                              setState(() {
                                if (index == null) {
                                  widget.selectedPrescriptionList?.add(newMed);
                                } else {
                                  widget.selectedPrescriptionList?[index] =
                                      newMed;
                                }
                              });

                              Navigator.pop(context);
                            },
                            child: const Text(
                              "Save Medication",
                              style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),*/
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _dialogDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333))),
          const SizedBox(height: 4),
          DropdownButtonFormField<String>(
            value:
                (value.isEmpty || !items.contains(value)) ? items.first : value,
            items: items
                .map(
                  (e) => DropdownMenuItem(
                    value: e,
                    child: Text(e, style: const TextStyle(fontSize: 12)),
                  ),
                )
                .toList(),
            onChanged: (v) => onChanged(v!),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Colors.blue),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dialogDurationTextField(
    String label,
    TextEditingController controller, {
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 4),
          TextField(
            //readOnly: true,
            controller: controller,
            maxLines: 1,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly, // 🚫 blocks non-numbers
            ],
            style: const TextStyle(fontSize: 12),
            decoration: InputDecoration(
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 16), // 🔹 reduce height
              suffixIconConstraints: const BoxConstraints(
                minHeight: 24,
                minWidth: 24,
              ),
              suffixIcon: Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min, // 🔹 removes extra height

                  children: [
                    InkWell(
                      child: const Icon(
                        Icons.arrow_drop_up_outlined,
                        size: 22,
                        color: Color(0xFF666666),
                      ),
                      onTap: () {
                        setState(() {
                          if (controller.text.isEmpty) {
                            controller.text = "0";
                          }
                          controller.text =
                              (int.parse(controller.text) + 1).toString();
                        });
                      },
                    ),
                    InkWell(
                      child: const Icon(
                        Icons.arrow_drop_down_outlined,
                        size: 22,
                        color: Color(0xFF666666),
                      ),
                      onTap: () {
                        setState(() {
                          if (controller.text.isEmpty) {
                            controller.text = "0";
                          }
                          if (controller.text != "0") {
                            controller.text =
                                (int.parse(controller.text) - 1).toString();
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
              hintText: hint,
              hintStyle: const TextStyle(
                fontSize: 12,
                color: Color(0xFF999999),
              ),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Colors.blue),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dialogTextField(
    String label,
    TextEditingController controller, {
    String? hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: controller,
            style: const TextStyle(fontSize: 12),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(
                fontSize: 12,
                color: Color(0xFF999999),
              ),
              isDense: true,
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(6),
                borderSide: const BorderSide(color: Colors.blue),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget to build Section Headers
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(title,
          style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF333333))),
    );
  }

  Widget _buildTextBox(
    TextEditingController controller,
    String? hint,
  ) {
    return TextField(
      controller: controller,
      maxLines: null,
      minLines: 2,
      style: const TextStyle(
        fontSize: 12,
        color: Color(0xFF333333),
        height: 1.4,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          fontSize: 12,
          color: Color(0xFF999999),
        ),
        filled: true,
        fillColor: const Color(0xFFF8F9FA),
        contentPadding: const EdgeInsets.all(12),

        /// Default border
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(
            color: Colors.grey.shade200,
            width: 1,
          ),
        ),

        /// Blue border on focus
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(
            color: Colors.blue,
            width: 1.2,
          ),
        ),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    );
  }

  // Helper widget for grey bordered text boxes
  /*Widget _buildTextBox(String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Text(
        text,
        style:
            const TextStyle(fontSize: 14, color: Colors.black87, height: 1.4),
      ),
    );
  }*/

  // Helper widget for Diagnosis Chips
  Widget _buildDiagnosisChip(BuildContext context, String label) {
    return Chip(
      label: Text(label,
          style: const TextStyle(fontSize: 12, color: Color(0xFF333333))),
      backgroundColor: const Color(0xFFE3F2FD),
      deleteIcon: const Icon(Icons.close, size: 14, color: ArgonColors.primary),
      onDeleted: () {
        setState(() {
          diagnosisList.remove(label);
        });
      },
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      side: BorderSide.none,
    );
  }

  Widget _buildMedicationItem(int index, Prescriptions med) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  med.drugName ?? "",
                  style: const TextStyle(
                    color: Color(0xFF333333),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${med.dosage ?? ""}  ${med.frequency ?? ""}  ${med.timing ?? ""}",
                  style: const TextStyle(
                    color: Color(0xFF666666),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

          /// ✏️ Edit
          IconButton(
            onPressed: () {
              _openMedicationDialog(
                context,
                medication: widget.selectedPrescriptionList![index],
                index: index,
              );
            },
            icon: Image.asset(
              "assets/img/editIcon.png",
              width: 16,
              height: 16,
              color: ArgonColors.primary, // const Color(0xFF666666),
            ),
          ),

          /// 🗑 Delete
          IconButton(
            onPressed: () {
              setState(() {
                widget.selectedPrescriptionList!.removeAt(index);
              });
            },
            icon: const Icon(
              Icons.delete,
              size: 20,
              color: Colors.red, // Color(0xFF666666),
            ),
          ),
        ],
      ),
    );
  }

  // Helper widget for Medication list items
  /*Widget _buildMedicationItem(String name, String details) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(
                        color: const Color(0xFF333333),
                        fontWeight: FontWeight.bold,
                        fontSize: 14)),
                const SizedBox(height: 4),
                Text(details,
                    style: TextStyle(
                        color: const Color(0xFF666666), fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: Image.asset(
              "assets/img/editIcon.png",
              width: 16,
              height: 16,
              color: const Color(0xFF666666),
            ), */ /*const Icon(Icons.edit, size: 20)),*/ /*
          ),
          IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.delete,
                size: 20,
                color: const Color(0xFF666666),
              )),
        ],
      ),
    );
  }*/

  Widget _buildFollowUpButton(
      BuildContext context, String label, bool isSelected) {
    return GestureDetector(
      onTap: () async {
        if (label == "Custom...") {
          /*final pickedDate = await showDatePicker(
            context: context,
            initialDate: customDate ?? DateTime.now(),
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 365)),
          );*/

          DateTime currentDate = DateTime.now();

          DateTime? pickedDate = await showDatePicker(
            context: context,
            initialDate: customDate,
            firstDate: currentDate,
            lastDate: DateTime(2101),
            builder: (context, child) {
              return Center(
                child: Dialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  insetPadding: const EdgeInsets.all(16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 320,
                      maxHeight: MediaQuery.of(context).size.height *
                          0.6, // ✅ responsive
                    ),
                    child: child!,
                  ),
                ),
              );
            },
          );

          if (pickedDate != null) {
            setState(() {
              customDate = pickedDate;
              widget.followupDateController.text = customDate.toString();
              selectedFollowUp = "Custom";
            });
          }
        } else {
          DateTime updatedDate = appointmentDate;

          if (label == "1 week") {
            updatedDate = appointmentDate.add(const Duration(days: 7));
          } else if (label == "2 weeks") {
            updatedDate = appointmentDate.add(const Duration(days: 14));
          } else if (label == "1 month") {
            updatedDate = _addOneMonth(appointmentDate);
          }

// 2️⃣ Convert back to required format
          String updatedDateString =
              DateFormat('yyyy-MM-dd').format(updatedDate);

          setState(() {
            customDate = updatedDate;
            widget.followupDateController.text = updatedDateString;
            selectedFollowUp = label;
          });
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.blue : Colors.grey.shade300,
          ),
        ),
        child: Text(
          selectedFollowUp == "Custom" && label == "Custom..."
              //(label == "Custom..." && customDate != null)
              ? _formatDate(customDate!)
              : label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black54,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month}/${date.year}";
  }

  DateTime _addOneMonth(DateTime date) {
    final nextMonth = DateTime(date.year, date.month + 1, 1);
    final lastDayOfNextMonth =
        DateTime(nextMonth.year, nextMonth.month + 1, 0).day;

    return DateTime(
      nextMonth.year,
      nextMonth.month,
      date.day > lastDayOfNextMonth ? lastDayOfNextMonth : date.day,
    );
  }

/* // Helper widget for Follow-up choice buttons
  Widget _buildFollowUpButton(String label, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? Colors.blue : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: isSelected ? Colors.blue : Colors.grey.shade300),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black54,
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }*/
}

class DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double radius;
  final List<double> dashPattern;

  DashedRectPainter({
    required this.color,
    this.strokeWidth = 1,
    this.radius = 8,
    this.dashPattern = const [6, 4],
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final rRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rRect);
    _drawDashedPath(canvas, paint, path);
  }

  void _drawDashedPath(Canvas canvas, Paint paint, Path path) {
    for (final metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        final dashLength = dashPattern[0];
        final gapLength = dashPattern[1];
        final nextDistance = distance + dashLength;

        canvas.drawPath(
          metric.extractPath(distance, nextDistance),
          paint,
        );

        distance = nextDistance + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

class MedicineSearchTextField extends StatefulWidget {
  final String label;
  final String? hint;
  final TextEditingController controller;
  final List<Prescriptions> medicines;
  final ValueChanged<Prescriptions> onSelected;

  const MedicineSearchTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.medicines,
    required this.onSelected,
    this.hint,
  });

  @override
  State<MedicineSearchTextField> createState() =>
      _MedicineSearchTextFieldState();
}

class _MedicineSearchTextFieldState extends State<MedicineSearchTextField> {
  final FocusNode focusNode = FocusNode();
  final LayerLink layerLink = LayerLink();
  final GlobalKey fieldKey = GlobalKey();

  OverlayEntry? overlayEntry;
  bool overlayVisible = false;

  List<Prescriptions> filteredList = [];
  String query = "";

  @override
  void initState() {
    super.initState();

    widget.controller.addListener(_onSearchChanged);

    focusNode.addListener(() {
      if (focusNode.hasFocus && widget.controller.text.isNotEmpty) {
        _showOverlay();
      } else {
        _removeOverlay();
      }
    });
  }

  void _onSearchChanged() {
    query = widget.controller.text.toLowerCase();

    if (query.isEmpty) {
      filteredList = [];
      _removeOverlay();
      setState(() {});
      return;
    }

    filteredList = widget.medicines
        .where((m) => (m.genericName ?? "").toLowerCase().contains(query))
        .toList();

    filteredList
        .sort((a, b) => (a.genericName ?? "").compareTo(b.genericName ?? ""));

    setState(() {});

    if (overlayVisible) {
      overlayEntry?.markNeedsBuild(); // 👈 force rebuild
    }

    if (focusNode.hasFocus) _showOverlay();
  }

  void _showOverlay() {
    if (overlayVisible) {
      overlayEntry?.markNeedsBuild();
      return;
    }

    overlayEntry = _createOverlay();

    // 👇 THIS IS THE KEY FIX
    Overlay.of(context, rootOverlay: true).insert(overlayEntry!);

    overlayVisible = true;
  }

  void _removeOverlay() {
    if (!overlayVisible) return;
    overlayEntry?.remove();
    overlayEntry = null;
    overlayVisible = false;
  }

  OverlayEntry _createOverlay() {
    final box = fieldKey.currentContext?.findRenderObject() as RenderBox?;
    final size = box?.size ?? const Size(300, 48);

    return OverlayEntry(
      builder: (_) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: layerLink,
          offset: Offset(0, size.height + 6),
          showWhenUnlinked: false,
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 180),
              child: filteredList.isEmpty
                  ? const SizedBox(
                      height: 50,
                      child: Center(
                        child: Text(
                          "No Results",
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: filteredList.length,
                      itemBuilder: (_, index) {
                        final med = filteredList[index];
                        return ListTile(
                          dense: true,
                          title: Text(
                            med.genericName ?? "",
                            style: const TextStyle(fontSize: 12),
                          ),
                          onTap: () {
                            widget.controller.text = med.genericName ?? "";
                            widget.onSelected(med);
                            _removeOverlay();
                            focusNode.unfocus();
                          },
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 6),

        /// Dialog-style text field
        CompositedTransformTarget(
          link: layerLink,
          child: Container(
            key: fieldKey,
            padding: const EdgeInsets.symmetric(horizontal: 0),
            /*decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),*/
            child: TextField(
              controller: widget.controller,
              focusNode: focusNode,
              style: const TextStyle(fontSize: 12),
              decoration: InputDecoration(
                hintText: widget.hint,
                hintStyle: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF999999),
                ),
                isDense: true,
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(6),
                  borderSide: const BorderSide(color: Colors.blue),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onSearchChanged);
    _removeOverlay();
    focusNode.dispose();
    super.dispose();
  }
}
