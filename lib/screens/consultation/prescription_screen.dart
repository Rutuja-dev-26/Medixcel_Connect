import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:outpatient_department/constants/Theme.dart';
import 'package:outpatient_department/constants/utils.dart';
import '../../Model/ConsultationManual/GetPrescriptionsMedicine.dart';

class PrescriptionScreen extends StatefulWidget {
  final Function(Prescriptions) onAddMedicine;
  final List<Prescriptions>? meds;
  final Function(Prescriptions) onRemove;
  final List<Prescriptions>? selectedPrescriptionList;

  PrescriptionScreen(
      {required this.onAddMedicine,
      required this.meds,
      required this.onRemove,
      required this.selectedPrescriptionList});

  @override
  State<PrescriptionScreen> createState() => _PrescriptionScreenState();
}

class _PrescriptionScreenState extends State<PrescriptionScreen> {
  final TextEditingController _searchController = TextEditingController();

  Prescriptions? selectedMedicine;
  bool isEditMedicine = false;
  final TextEditingController freqCtrl = TextEditingController();
  final TextEditingController doseCtrl = TextEditingController();
  final TextEditingController daysCtrl = TextEditingController();
  final TextEditingController instrCtrl = TextEditingController();
  bool isSelected = false;
  bool isSelectedDrug = false;
  List<Prescriptions> filteredList = [];
  String _searchQuery = "";

  OverlayEntry? overlayEntry;
  final LayerLink layerLink = LayerLink();
  final FocusNode focusNode = FocusNode();
  bool overlayVisible = false;
  final GlobalKey searchKey = GlobalKey();

  final List<Map<String, dynamic>> prescriptionsJson = [
    {
      "drug_id": "3",
      "drug_code": "M000003",
      "drug_name": "ACE- Proxyvon",
      "generic_name": "Acetaminophen",
      "formulation": "Tablet",
      "strength": "Aclofenac(100)+ Paracetamol (500)",
      "dosage": "",
      "drug_for": "",
      "instructions": "",
      "usefull_in_diseases": "Fever & Pain",
      "side_effects": "",
      "category": "B",
      "drug_interaction": "Alcohol, Domperidone, Metaclopramide",
      "contra_indication": "",
      "manufacturer": "Wockhardt",
      "in_stock": "",
      "product_cost": "34",
      "product_price": "0",
      "r_o_a": "Oral",
      "specialisation": "",
      "creation_date": "2024-10-17",
      "creation_time": "14:37:18",
      "creation_user_id": "1",
      "last_update_date": "2024-10-17",
      "last_update_time": "14:37:18",
      "last_update_user_id": "1",
      "share_with_pharmacies": "1",
      "create_product": "0",
      "is_injectable": "0",
      "is_antibiotic": "0",
      "is_anesthesia": "0",
      "clinic_id": "0",
      "is_pain_killer": "0",
      "is_anti_hypertensive": "0",
      "is_ivs": "0",
      "is_diabetic": "0",
      "is_anti_coagulants": "0",
      "drug_batch_no": "-",
      "drug_expiry_date": "0000-00-00",
      "drug_hsn_code": "0",
      "status": "1",
      "medicine_type": "-"
    },
    {
      "drug_id": "384",
      "drug_code": "M000384",
      "drug_name": "Omez",
      "generic_name": "Omeprazole",
      "formulation": "Tablet / Injection",
      "strength": "40 mg",
      "dosage": "",
      "drug_for": "",
      "instructions": "",
      "usefull_in_diseases":
          "Dueodenal & Gastric Ulcer,ZE Syndrome, Reflux Oesophagitis",
      "side_effects": "Skin Rash, Abdominal Colic,Dry mouth, Dizziness",
      "category": "B",
      "drug_interaction": "Diazepam,Digoxin,Phenytoin, Warfarin",
      "contra_indication": "Hypersensitivity, Pregnancy",
      "manufacturer": "Dr. Reddy",
      "in_stock": "",
      "product_cost": "55",
      "product_price": "0",
      "r_o_a": "Oral",
      "specialisation": "GP",
      "creation_date": "2024-10-17",
      "creation_time": "14:37:18",
      "creation_user_id": "1",
      "last_update_date": "2024-10-17",
      "last_update_time": "14:37:18",
      "last_update_user_id": "1",
      "share_with_pharmacies": "1",
      "create_product": "0",
      "is_injectable": "0",
      "is_antibiotic": "0",
      "is_anesthesia": "0",
      "clinic_id": "0",
      "is_pain_killer": "0",
      "is_anti_hypertensive": "0",
      "is_ivs": "0",
      "is_diabetic": "0",
      "is_anti_coagulants": "0",
      "drug_batch_no": "-",
      "drug_expiry_date": "0000-00-00",
      "drug_hsn_code": "0",
      "status": "1",
      "medicine_type": "-"
    },
  ];

  late List<Prescriptions> prescriptions = [];

  @override
  void initState() {
    super.initState();

    prescriptions =
        prescriptionsJson.map((json) => Prescriptions.fromJson(json)).toList();

    _searchController.addListener(_onSearchChanged);

    focusNode.addListener(() {
      if (focusNode.hasFocus && _searchController.text.isNotEmpty) {
        _showOverlay();
      } else {
        _removeOverlay();
      }
    });

    for (Prescriptions med in widget.selectedPrescriptionList!) {
      if (med.isSelected == true) {
        selectedMedicine = med;
        isEditMedicine = true;
      }
    }

    if (selectedMedicine != null) {
      freqCtrl.text = selectedMedicine!.frequency!;
      instrCtrl.text = selectedMedicine!.instructions!;
      if (durations.contains(selectedMedicine!.days)) {
        selected = selectedMedicine!.days;
        isSelected = true;
        daysCtrl.text = "";
      } else {
        daysCtrl.text = selectedMedicine!.days!;
      }

      doseCtrl.text = selectedMedicine!.dosage!;
    }
  }

  /// -----------------------------------------------------------
  /// SEARCH LOGIC USING widget.meds
  /// -----------------------------------------------------------
  void _onSearchChanged() {
    _searchQuery = _searchController.text.toLowerCase();

    if (_searchQuery.isEmpty) {
      filteredList = [];
      _removeOverlay();
      setState(() {});
      return;
    }

    filteredList = widget.meds!
        .where((medicine) =>
            (medicine.genericName ?? "").toLowerCase().contains(_searchQuery))
        .toList();

    // sorting
    filteredList.sort((a, b) {
      final nameA = (a.genericName ?? "").toLowerCase();
      final nameB = (b.genericName ?? "").toLowerCase();
      final q = _searchQuery;

      if (nameA == q && nameB != q) return -1;
      if (nameB == q && nameA != q) return 1;
      if (nameA.startsWith(q) && !nameB.startsWith(q)) return -1;
      if (nameB.startsWith(q) && !nameA.startsWith(q)) return 1;

      return nameA.compareTo(nameB);
    });

    setState(() {
      filteredList;
    });

    if (focusNode.hasFocus) _showOverlay();
  }

  /// -----------------------------------------------------------
  /// OVERLAY FOR SEARCH SUGGESTIONS
  /// -----------------------------------------------------------
  void _showOverlay() {
    if (overlayVisible) {
      overlayEntry?.markNeedsBuild();
      return;
    }
    overlayEntry = _createOverlay();
    Overlay.of(context).insert(overlayEntry!);
    overlayVisible = true;
  }

  void _removeOverlay() {
    if (!overlayVisible) return;

    overlayEntry?.remove();
    overlayEntry = null;
    overlayVisible = false;
  }

  OverlayEntry _createOverlay() {
    RenderBox? box = searchKey.currentContext?.findRenderObject() as RenderBox?;
    final size = box?.size ?? const Size(350, 50);

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 8),
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 160),
              child: filteredList.isEmpty
                  ? SizedBox(
                      height: 50,
                      child: Center(
                        child:
                            Text("No Results", style: TextStyle(fontSize: 12)),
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
                            setState(() {
                              selectedMedicine = med;
                              _searchController.text = med.genericName!;
                              isSelectedDrug = false;
                            });
                            _removeOverlay();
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

  /// -----------------------------------------------------------
  /// ADD MEDICINE TO LIST
  /// -----------------------------------------------------------
  void addToList() {
    if (selectedMedicine == null) {
      Utils.showToastMessage("Please select a medicine");
      return;
    }
    /*if (selectedMedicine == null ||
        freqCtrl.text.isEmpty ||
        doseCtrl.text.isEmpty ||
        daysCtrl.text.isEmpty) return;*/

    Prescriptions p = Prescriptions(
        drugId: selectedMedicine!.drugId,
        strength: selectedMedicine!.strength,
        rOA: selectedMedicine!.rOA,
        drugName: selectedMedicine!.drugName,
        dosage: doseCtrl.text,
        frequency: freqCtrl.text,
        instructions: instrCtrl.text,
        days: daysCtrl.text.isNotEmpty ? daysCtrl.text : selected,
        formulation: selectedMedicine!.formulation,
        isSelected: isEditMedicine ? true : false);

    widget.onAddMedicine(p);

    selectedMedicine = null;
    _searchController.clear();
    freqCtrl.clear();
    doseCtrl.clear();
    daysCtrl.clear();
    instrCtrl.clear();

    setState(() {});
  }

  /// -----------------------------------------------------------
  /// INPUT BOX WIDGET
  /// -----------------------------------------------------------
  Widget inputBox(String title, TextEditingController ctrl, String hinttext) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          const SizedBox(height: 6),
          if (title == "Duration")
            Wrap(
                spacing: 10,
                children: durations.map((value) {
                  isSelected = selected == value;

                  return ChoiceChip(
                    label: Text(value,
                        style: const TextStyle(
                            fontWeight: FontWeight.normal, fontSize: 12)),
                    selected: isSelected,
                    selectedColor: Colors.blue.shade100,
                    side: BorderSide(
                      color: isSelected ? Colors.blue : Colors.grey, // <---
                      width: 1,
                    ),
                    onSelected: (_) {
                      setState(() {
                        isSelected = true;
                        selected = value;
                        daysCtrl.text = ""; // 👉 Insert in text field
                      });
                    },
                  );
                }).toList()),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: ArgonColors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                )
              ],
            ),
            child: TextField(
              onChanged: (value) {
                if (title == "Duration" && value.isNotEmpty) {
                  setState(() {
                    isSelected = false;
                    selected = "";
                  });

                }
              },
              controller: ctrl,
              maxLines: (title == "Instruction") ? 3 : 1,
              style: TextStyle(fontSize: 12),
              decoration: InputDecoration(
                  hintText: hinttext,
                  hintStyle: TextStyle(
                    color: Colors.grey, // 👈 gray color
                  ),
                  border: InputBorder.none),
            ),
          ),
        ],
      ),
    );
  }

  final List<String> durations = [
    "3 days",
    "5 days",
    "7 days",
    "10 days",
    "2 weeks",
  ];

  String? selected;

  /// -----------------------------------------------------------
  /// UI BUILD
  /// -----------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Scaffold(
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 15),
                Text(isEditMedicine ? "Update Medicine" : "Add New Medicine",
                    style:
                        TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                const SizedBox(height: 10),

                Divider(),

                if (!isEditMedicine) ...[
                  const SizedBox(height: 10),

                  /// --- SEARCH BAR ---
                  CompositedTransformTarget(
                    link: layerLink,
                    child: Container(
                      key: searchKey,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: const [
                          BoxShadow(
                              color: Colors.black12,
                              blurRadius: 6,
                              offset: Offset(0, 3)),
                        ],
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              focusNode: focusNode,
                              style: const TextStyle(fontSize: 12),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: "Search medicine…",
                                hintStyle: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                          const Icon(Icons.search,
                              color: Colors.blue, size: 20),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(
                    height: 10,
                  ),
                  Text("Suggested Medicines",
                      style:
                          TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),

                  const SizedBox(height: 8),

                  Wrap(
                    spacing: 10,
                    children: prescriptions.map((prescription) {
                      isSelectedDrug =
                          selectedMedicine?.drugId == prescription.drugId;

                      return ChoiceChip(
                        label: Text(
                          prescription.drugName ?? "",
                          style: const TextStyle(
                            fontWeight: FontWeight.normal,
                            fontSize: 12,
                          ),
                        ),
                        selected: isSelectedDrug,
                        selectedColor: Colors.blue.shade100,
                        side: BorderSide(
                          color: isSelectedDrug ? Colors.blue : Colors.grey,
                          width: 1,
                        ),
                        onSelected: (_) {
                          setState(() {
                            selectedMedicine = prescription;
                            doseCtrl.clear();
                            instrCtrl.clear();
                            freqCtrl.clear();
                            daysCtrl.clear();
                            _searchController.text = "";
                          });
                        },
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 10),

                /// SELECTED MEDICINE DETAILS
                if (selectedMedicine != null)
                  Container(
                    padding: const EdgeInsets.all(0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      // borderRadius: BorderRadius.circular(14),
                      /* boxShadow: const [
                        BoxShadow(
                            color: Colors.black12,
                            blurRadius: 6,
                            offset: Offset(0, 3)),
                      ],*/
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /*Text(selectedMedicine!.drugName ?? "",
                            style: const TextStyle(
                                color: ArgonColors.black,
                                fontWeight: FontWeight.bold,
                                fontSize: 12)),
                        const SizedBox(height: 16),*/
                        if (isEditMedicine) ...[
                          Text(selectedMedicine!.drugName ?? "",
                              style: TextStyle(
                                  fontWeight: FontWeight.w600, fontSize: 12)),
                          const SizedBox(height: 10),
                        ],
                        inputBox("Dosage", doseCtrl, "e.g. 500"),
                        const SizedBox(height: 10),
                        inputBox("Frequency", freqCtrl, ""),
                        const SizedBox(height: 10),
                        inputBox(
                            "Duration", daysCtrl, "Or enter custom duration"),
                        const SizedBox(height: 10),
                        inputBox("Instruction", instrCtrl,
                            "Additional instructions for the patient"),
                        const SizedBox(height: 16),
                        /* Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ArgonColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: addToList,
                            child: const Text("Add to Prescription",
                                style: TextStyle(
                                    fontSize: 12,
                                    color: ArgonColors.white,
                                    fontWeight: FontWeight.bold)),
                          ),
                        )*/
                      ],
                    ),
                  ),

                const SizedBox(height: 20),
/*
                const Text("Added Prescriptions",
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 10),

                /// LIST OF ADDED MEDS
                Column(
                  children: widget.selectedPrescriptionList!.map((m) {
                    return Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          )
                        ],
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(Icons.medication,
                                color: ArgonColors.primary, size: 18),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m.drugName ?? "",
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600)),
                                const SizedBox(height: 4),
                                Text(
                                  "${m.dosage} • ${m.frequency} • ${m.instructions} • ${m.days} days",
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                          InkWell(
                            onTap: () => widget.onRemove(m),
                            child: const Icon(Icons.remove_circle,
                                color: Colors.red, size: 15),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),*/
              ],
            ),
          ),
        ),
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
              onPressed: () {
                print("");
                addToList();
              },
              child: Text(
                isEditMedicine ? "Update Prescription" : "Add to Prescription",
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
class PrescriptionScreen extends StatefulWidget {
  final Function(Map<String, String>) onAddMedicine;
  final List<Map<String, String>> meds;
  final Function(Map<String, String>) onRemove;

  PrescriptionScreen({
    required this.onAddMedicine,
    required this.meds,
    required this.onRemove,
  });

  @override
  State<PrescriptionScreen> createState() => _PrescriptionScreenState();
}

class _PrescriptionScreenState extends State<PrescriptionScreen> {
  final TextEditingController _searchController = TextEditingController();

  // Selected prescription data
  String? selectedMedicine;
  final TextEditingController freqCtrl = TextEditingController();
  final TextEditingController doseCtrl = TextEditingController();
  final TextEditingController daysCtrl = TextEditingController();
  final TextEditingController instrCtrl = TextEditingController();

  // Final added list
  //List<Map<String, String>> meds = [];

  // Medicine search list
  List<String> allMedicines = [
    "Paracetamol 650",
    "Amoxicillin 500",
    "Cetirizine 10mg",
    "Azithromycin 250",
    "Ibuprofen 400",
    "Pantoprazole 40mg",
    "ORS Powder",
  ];
  List<String> filtered = [];

  OverlayEntry? overlayEntry;
  final LayerLink layerLink = LayerLink();
  final FocusNode focusNode = FocusNode();
  bool overlayVisible = false;
  final GlobalKey searchKey = GlobalKey();

  @override
  void initState() {
    super.initState();

    _searchController.addListener(_onSearchChanged);

    focusNode.addListener(() {
      if (focusNode.hasFocus && _searchController.text.isNotEmpty) {
        _showOverlay();
      } else {
        _removeOverlay();
      }
    });
  }

  void _onSearchChanged() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      filtered =
          allMedicines.where((m) => m.toLowerCase().contains(query)).toList();
    });

    if (query.isEmpty) {
      _removeOverlay();
    } else if (focusNode.hasFocus) {
      _showOverlay();
    }
  }

  void _showOverlay() {
    if (overlayVisible) {
      overlayEntry?.markNeedsBuild();
      return;
    }
    overlayEntry = _createOverlay();
    Overlay.of(context).insert(overlayEntry!);
    overlayVisible = true;
  }

  void _removeOverlay() {
    if (!overlayVisible) return;

    overlayEntry?.remove();
    overlayEntry = null;
    overlayVisible = false;
  }

  OverlayEntry _createOverlay() {
    RenderBox? box = searchKey.currentContext?.findRenderObject() as RenderBox?;

    final size = box?.size ?? const Size(350, 50);

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: layerLink,
          showWhenUnlinked: false,
          offset: Offset(0, size.height + 8),
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(12),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 100),
              child: filtered.isEmpty
                  ? const SizedBox(
                      height: 50,
                      child: Center(
                        child:
                            Text("No Results", style: TextStyle(fontSize: 12)),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: filtered.length,
                      itemBuilder: (_, index) {
                        return ListTile(
                          dense: true,
                          title: Text(
                            filtered[index],
                            style: TextStyle(fontSize: 12),
                          ),
                          onTap: () {
                            setState(() {
                              selectedMedicine = filtered[index];
                              _searchController.text = filtered[index];
                            });
                            _removeOverlay();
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

  void addToList() {
    if (selectedMedicine == null ||
        freqCtrl.text.isEmpty ||
        doseCtrl.text.isEmpty ||
        daysCtrl.text.isEmpty) return;

    setState(() {
      */
/* meds.add({
        "medicine": selectedMedicine!,
        "frequency": freqCtrl.text,
        "dose": doseCtrl.text,
        "days": daysCtrl.text,
        "instruction": instrCtrl.text,
      });*/ /*

      */
/*  widget.meds.add( {
        "name": selectedMedicine!,
        "dose": doseCtrl.text,
        "freq": freqCtrl.text,
        "instruction": instrCtrl.text,
        "days": daysCtrl.text
      });
*/ /*

      widget.onAddMedicine({
        "name": selectedMedicine!,
        "dose": doseCtrl.text,
        "freq": freqCtrl.text,
        "instruction": instrCtrl.text,
        "days": daysCtrl.text
      });

      selectedMedicine = null;
      _searchController.clear();
      freqCtrl.clear();
      doseCtrl.clear();
      daysCtrl.clear();
      instrCtrl.clear();
    });
  }

  Widget inputBox(String title, TextEditingController ctrl,
      {bool small = false}) {
    return Expanded(
      flex: small ? 1 : 2,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
          SizedBox(height: 6),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12),
            //height: 45,
            decoration: BoxDecoration(
              color: ArgonColors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12.withOpacity(0.05),
                  blurRadius: 8,
                  offset: Offset(0, 3),
                )
              ],
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: TextField(
              controller: ctrl,
              style: TextStyle(fontSize: 12),
              decoration: InputDecoration(border: InputBorder.none),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Scaffold(
        body: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 15),
                  Text("Medicine",
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),

                  /// SEARCH BAR
                  CompositedTransformTarget(
                    link: layerLink,
                    child: Container(
                      key: searchKey,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black12,
                              blurRadius: 6,
                              offset: Offset(0, 3)),
                        ],
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              focusNode: focusNode,
                              style: TextStyle(fontSize: 12),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                hintText: "Search medicine…",
                                hintStyle: TextStyle(fontSize: 12),
                              ),
                            ),
                          ),
                          Icon(Icons.search, color: Colors.blue, size: 20),
                        ],
                      ),
                    ),
                  ),

                  SizedBox(height: 20),

                  /// SELECTED MEDICINE UI
                  if (selectedMedicine != null)
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black12,
                              blurRadius: 6,
                              offset: Offset(0, 3)),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            selectedMedicine!,
                            style: TextStyle(
                                color: ArgonColors.green,
                                fontWeight: FontWeight.bold,
                                fontSize: 12),
                          ),
                          SizedBox(height: 16),
                          Row(
                            children: [
                              inputBox("Frequency", freqCtrl */
/*, small: true*/ /*
),
                              SizedBox(width: 12),
                              inputBox("Dose", doseCtrl),
                            ],
                          ),
                          SizedBox(height: 12),
                          Row(
                            children: [
                              inputBox("Days", daysCtrl */
/*, small: true*/ /*
),
                              SizedBox(width: 12),
                              inputBox("Instruction", instrCtrl),
                            ],
                          ),
                          SizedBox(height: 16),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: ArgonColors.white,
                                //padding: EdgeInsets.symmetric(vertical: 12),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                // elevation: 1.5,
                              ),
                              onPressed: addToList,
                              child: Text("Add Medicine",
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: ArgonColors.primary,
                                      fontWeight: FontWeight.bold)),
                            ),
                          )
                        ],
                      ),
                    ),

                  SizedBox(height: 20),

                  /// LIST TITLE
                  Text("Added Prescriptions",
                      style:
                          TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),

                  SizedBox(height: 10),

                  /// ADDED LIST
                  Column(
                    children: widget.meds.map((m) {
                      return Container(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            )
                          ],
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            /// --- Left side icon ---
                            Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: Colors.blue.shade50,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(Icons.medication,
                                  color: ArgonColors.primary, size: 18),
                            ),
                            SizedBox(width: 12),

                            /// --- Name & Details ---
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m['name'] ?? "",
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "${m['dose']} • ${m['freq']} • ${m['instruction']} • ${m['days']} days",
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.black54),
                                  ),
                                ],
                              ),
                            ),

                            /// --- Remove Button ---
                            InkWell(
                              onTap: () {
                                //setState(() => widget.meds.remove(m));
                                widget.onRemove(m);
                                // medicineList.removeAt(index);
                              },
                              child: Icon(Icons.remove_circle,
                                  color: Colors.red, size: 15),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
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