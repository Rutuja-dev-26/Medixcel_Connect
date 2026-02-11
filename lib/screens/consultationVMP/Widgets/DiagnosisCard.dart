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

class DiagnoseCard extends StatefulWidget {
  TextEditingController icdController;
  final Function(List<Map<String, String>>) onSelectedChanged;
  List<Map<String, String>> selectedICDItems;

  DiagnoseCard(
      {required this.icdController,
        required this.onSelectedChanged,
        required this.selectedICDItems});

  @override
  _DiagnoseCardState createState() => _DiagnoseCardState();
}

class _DiagnoseCardState extends State<DiagnoseCard> {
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
    return Container(
      color: Colors.white,
      child: Padding(
        padding: const EdgeInsets.all(0.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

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
                            style: const TextStyle(fontSize: 12, color: Color(0xFF333333)),

                        /*style: TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600),*/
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
                        child: Icon(Icons.close, size: 16, color: ArgonColors.primary),
                      )
                    ],
                  ),
                );
              }).toList(),
            ),

          ],
        ),
      ),
    );
  }
}
