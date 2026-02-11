import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../../Controller/consultation_manual_controller.dart';
import '../../../Model/ConsultationManual/GetIcdCode.dart';
import '../../../Model/clinic/select_clinic_response.dart';
import '../../../constants/Constant.dart';
import '../../../constants/Theme.dart';
import '../../../constants/utils.dart';

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import '../../../constants/Theme.dart';
import '../../../constants/Constant.dart';
import '../../../Controller/consultation_manual_controller.dart';
import '../../../Model/ConsultationManual/GetIcdCode.dart';
import '../../../Model/clinic/select_clinic_response.dart';
import '../../../constants/utils.dart';

class DiagnosisCard extends StatefulWidget {
  TextEditingController icdController;
  TextEditingController diagnosisController;

  TextEditingController doctorNotesController;
  final Function(List<Map<String, String>>) onSelectedChanged;
  List<Map<String, String>> selectedICDItems;

  DiagnosisCard(
      {required this.icdController,
      required this.diagnosisController,
      required this.doctorNotesController,
      required this.onSelectedChanged,
      required this.selectedICDItems});

  @override
  _DiagnosisCardState createState() => _DiagnosisCardState();
}

class _DiagnosisCardState extends State<DiagnosisCard> {
  //final TextEditingController ctrl = TextEditingController();
  final FocusNode searchFocus = FocusNode();

  final ConsultationManualController _controller =
      ConsultationManualController();
  final box = GetStorage();

  List<String> added = [];
  List<IcdCodes> _icdCodes = [];
  List<Map<String, String>> filteredData = [];
  List<Map<String, String>> selectedItems = [];

  bool isLoading = false;

  // -------- Overlay ----------
  final LayerLink link = LayerLink();
  OverlayEntry? overlayEntry;
  bool overlayVisible = false;
  final GlobalKey searchKey = GlobalKey();

  @override
  void initState() {
    super.initState();

    setState(() {
      selectedItems = widget.selectedICDItems;

      for (var item in selectedItems) {
        String text = "${item['description']} (${item['code']})";
        added.add(text);
      }
    });
    widget.icdController.addListener(() {
      _runFilter(widget.icdController.text);
    });

    searchFocus.addListener(() {
      if (searchFocus.hasFocus && widget.icdController.text.isNotEmpty) {
        _showOverlay();
      } else {
        _removeOverlay();
      }
    });
  }

  // -------- Fetch ICD Codes --------
  Future<void> _fetchIcdCodes(String keyword) async {
    final input = {"keyword": keyword};

    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
        SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;

    try {
      final response = await _controller.getICDCodes(input, token);

      if (response != null && response.statusCode == 200) {
        final data = GetIcdCode.fromJson(response.data);
        _icdCodes = data.sData?.icdCodes ?? [];
      }
    } catch (_) {}
  }

  // -------- Filter search ----------
  void _runFilter(String q) async {
    if (q.length >= 1) {
      setState(() => isLoading = true);

      await _fetchIcdCodes(q);

      filteredData = _icdCodes.map((e) {
        return {
          "code": e.value ?? "",
          "description": e.description ?? "",
        };
      }).toList();

      /*// Keep selected items in list
      for (var sel in selectedItems) {
        if (!filteredData.any((x) => x["code"] == sel["code"])) {
          filteredData.insert(0, sel);
        }
      }*/

      setState(() => isLoading = false);

      _showOverlay();
    } else {
      filteredData = [];
      _removeOverlay();
    }
  }

  // -------- Overlay UI --------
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
    RenderBox box = searchKey.currentContext?.findRenderObject() as RenderBox;
    final size = box.size;

    return OverlayEntry(
      builder: (_) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: link,
          offset: Offset(0, size.height + 6),
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(10),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 200),
              child: isLoading
                  ? SizedBox(
                      height: 60,
                      child: Center(child: CircularProgressIndicator()),
                    )
                  : filteredData.isEmpty
                      ? SizedBox(
                          height: 50,
                          child: Center(
                              child: Text("No results",
                                  style: TextStyle(fontSize: 12))),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.zero,
                          itemCount: filteredData.length,
                          itemBuilder: (_, i) {
                            var item = filteredData[i];
                            return ListTile(
                              dense: true,
                              leading: Icon(Icons.medical_services,
                                  size: 18, color: ArgonColors.primary),
                              title: Text(
                                "${item['description']} (${item['code']})",
                                style: TextStyle(
                                    fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                              onTap: () => _selectDiagnosis(item),
                            );
                          },
                        ),
            ),
          ),
        ),
      ),
    );
  }

  // -------- Select ICD ----------
  void _selectDiagnosis(Map<String, String> item) {
    String text = "${item['description']} (${item['code']})";

    if (added.contains(text)) {
      Utils.showToastMessage("Already added");
      return;
    }

    setState(() {
      added.add(text);
      selectedItems.add(item);
      widget.icdController.clear();
    });

    // RETURN updated list
    widget.onSelectedChanged(selectedItems);

    _removeOverlay();
    FocusScope.of(context).unfocus();
  }

  // -------- UI --------
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Diagnosis",
                style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: ArgonColors.black)),
            SizedBox(height: 8),

            // Search box
            CompositedTransformTarget(
              link: link,
              child: Container(
                key: searchKey,
                child: TextField(
                  controller: widget.icdController,
                  focusNode: searchFocus,
                  style: const TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: "Search ICD-10",
                    prefixIcon: const Icon(Icons.search, size: 15),
                    contentPadding: const EdgeInsets.all(15),
                    enabledBorder: UnderlineInputBorder(
                      borderSide: BorderSide(color: Colors.grey.shade400),
                    ),
                    focusedBorder: const UnderlineInputBorder(
                      borderSide: BorderSide(color: ArgonColors.primary),
                    ),
                  ),
                ),
              ),
            ),

            /* CompositedTransformTarget(
              link: link,
              child: Container(
                key: searchKey,
                child: TextField(
                  controller: widget.icdController,
                  focusNode: searchFocus,
                  style: TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: "Search ICD-10",
                    prefixIcon: Icon(Icons.search, size: 18),
                    contentPadding: EdgeInsets.all(10),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade400),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: ArgonColors.primary),
                    ),
                  ),
                ),
              ),
            ),*/

            SizedBox(height: 10),

            // Chips list
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: added.map((d) {
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      )
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.healing, size: 18, color: ArgonColors.primary),
                      SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          d,
                          style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600),
                          softWrap: true,
                          overflow: TextOverflow.visible,
                        ),
                      ),
                      SizedBox(width: 8),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            added.remove(d);
                            selectedItems.removeWhere((item) =>
                                "${item['description']} (${item['code']})" ==
                                d);
                          });

                          // RETURN updated list
                          widget.onSelectedChanged(selectedItems);
                        },
                        child: Icon(Icons.close, size: 16, color: Colors.grey),
                      )
                    ],
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 10),

            // Notes
            TextField(
              controller: widget.diagnosisController,
              maxLines: 2,
              style: TextStyle(fontSize: 12),
              decoration: InputDecoration(
                hintText: "Diagnosis",
                contentPadding: EdgeInsets.all(10),
                enabledBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                focusedBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: ArgonColors.primary),
                ),
                /*enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: ArgonColors.primary),
                ),*/
              ),
            ),
            SizedBox(height: 10),
            // Notes
            TextField(
              controller: widget.doctorNotesController,
              maxLines: 2,
              style: TextStyle(fontSize: 12),
              decoration: InputDecoration(
                hintText: "Doctor Notes",
                contentPadding: EdgeInsets.all(10),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: ArgonColors.primary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/*
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_storage/get_storage.dart';
import 'package:outpatient_department/constants/utils.dart';
import '../../../Controller/consultation_manual_controller.dart';
import '../../../Model/ConsultationManual/GetIcdCode.dart';
import '../../../Model/clinic/select_clinic_response.dart';
import '../../../constants/Constant.dart';
import '../../../constants/Theme.dart';

class DiagnosisCard extends StatefulWidget {
  @override
  _DiagnosisCardState createState() => _DiagnosisCardState();
}

class _DiagnosisCardState extends State<DiagnosisCard> {
  final TextEditingController ctrl = TextEditingController();

  List<String> added = [
    'Fever of newborn (ICD-10: R50)',
  ];

  List<String> allICD = [
    "Fever of newborn (ICD-10: R50)",
    "Essential Hypertension (ICD-10: I10)",
    "Common Cold (ICD-10: J00)",
    "Acute Bronchitis (ICD-10: J20)",
    "Type 2 Diabetes (ICD-10: E11)",
    "Asthma (ICD-10: J45)"
  ];
  final ConsultationManualController _controller =
  ConsultationManualController();
  final box = GetStorage();
  List<IcdCodes> _icdCodes = [];

  List<String> filtered = [];
  bool _isLoading = true;

  Future<void> _fetchIcdCodes(String keyword) async {
    final input = {"keyword": keyword};
    var clinicResponse = box.read(Constant.clinicTokenResponse);
    SelectClinicResponse selectClinicResponse =
    SelectClinicResponse.fromJson(json.decode(clinicResponse));
    String token = selectClinicResponse.sData!.sAuthToken!;

    try {
      final response = await _controller.getICDCodes(input, token);

      if (response != null && response.statusCode == 200) {
        final data = GetIcdCode.fromJson(response.data);
        setState(() {
          _icdCodes = data.sData?.icdCodes ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  final LayerLink link = LayerLink();
  OverlayEntry? overlayEntry;
  final FocusNode focusNode = FocusNode();
  final GlobalKey searchKey = GlobalKey();
  bool overlayVisible = false;

  @override
  void initState() {
    super.initState();

    ctrl.addListener(_onSearchChanged);

    focusNode.addListener(() {
      if (focusNode.hasFocus && ctrl.text.isNotEmpty) {
        _showOverlay();
      } else {
        _removeOverlay();
      }
    });
  }

  void _onSearchChanged() {
    final q = ctrl.text.toLowerCase();

    setState(() {
      filtered = allICD.where((d) => d.toLowerCase().contains(q)).toList();
    });

    if (q.isEmpty) {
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
    RenderBox box = searchKey.currentContext?.findRenderObject() as RenderBox;
    final size = box.size;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: link,
          offset: Offset(0, size.height + 6),
          showWhenUnlinked: false,
          child: Material(
            elevation: 6,
            borderRadius: BorderRadius.circular(10),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 80),
              child: filtered.isEmpty
                  ? SizedBox(
                height: 50,
                child: Center(child: Text("No results", style: TextStyle(fontSize: 12))),
              )
                  :
              ListView.builder(
                padding: EdgeInsets.zero,   // 👈 removes top white space
                itemCount: filtered.length,
                itemBuilder: (_, i) {
                  return Container(
                    margin: EdgeInsets.symmetric(vertical: 2, horizontal: 6),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(6),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black12,
                          blurRadius: 2,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                    child: ListTile(
                      dense: true,
                      visualDensity: VisualDensity(vertical: -4),
                      contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                      leading: Container(
                        width: 4,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.teal,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      title: Text(
                        filtered[i],
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () => _selectDiagnosis(filtered[i]),
                    ),
                  );
                },
              )


              */
/*ListView.builder(
                itemCount: filtered.length,
                padding: EdgeInsets.zero,
                itemBuilder: (_, i) {
                  return InkWell(
                    onTap: () => _selectDiagnosis(filtered[i]),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      child: Text(
                        filtered[i],
                        style: TextStyle(fontSize: 11),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  );
                },
              )*/ /*
,
            ),
          ),
        ),
      ),
    );
  }

  void _selectDiagnosis(String text) {
    // duplicate
    bool exists = added.map((e) => e.toLowerCase()).contains(text.toLowerCase());

    if (exists) {
      Utils.showToastMessage("Already added");
    //  Fluttertoast.showToast(msg: "Already added");
      return;
    }

    setState(() {
      added.add(text);
      ctrl.clear();
    });

    _removeOverlay();
    FocusScope.of(context).unfocus();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Diagnosis",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: ArgonColors.black)),
            SizedBox(height: 6),

            /// Search bar with dropdown
            CompositedTransformTarget(
              link: link,
              child: Container(
                key: searchKey,
                child: TextField(
                  onChanged: (value) async {
                    setState(() {
                      isLoading = true;
                    });
                    if (value.length >= 3) {
                      await _fetchIcdCodes(value).then((_) {
                        filteredData = _icdCodes.map((icdCode) {
                          return {
                            "code": icdCode.value ?? "",
                            "description": icdCode.description ?? "",
                          };
                        }).toList();
                      });

                      // ✅ FIX: keep previously selected items visible in result
                      for (var selected in selectedItems) {
                        if (!filteredData.any(
                                (e) => e["code"] == selected["code"])) {
                          filteredData.insert(0, selected);
                        }
                      }
                    } else {
                      filteredData = [];
                    }
                    setState(() {
                      isLoading = false;
                    });
                  },
                  controller: ctrl,
                  focusNode: focusNode,
                  style: TextStyle(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: 'Search ICD-10 or type diagnosis',
                    prefixIcon: Icon(Icons.search, size: 18),
                    contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: Colors.grey.shade400),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(color: ArgonColors.primary),
                    ),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ),
            ),

            SizedBox(height: 10),

            /// Chips list
            Wrap(
              spacing: 10,
              runSpacing: 8,
              children: added.map((d) {
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.healing, size: 18, color: ArgonColors.primary),
                      SizedBox(width: 8),
                      Text(d, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                      SizedBox(width: 10),
                      GestureDetector(
                        onTap: () => setState(() => added.remove(d)),
                        child: Icon(Icons.close, size: 16, color: Colors.grey),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),

            SizedBox(height: 10),

            /// Notes field
            TextField(
              maxLines: 2,
              style: TextStyle(fontSize: 12),
              decoration: InputDecoration(
                hintText: 'Doctor Notes',
                contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: ArgonColors.primary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
*/
