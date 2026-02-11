import 'package:flutter/material.dart';

import '../../../constants/Theme.dart';

class ComplaintsCard extends StatelessWidget {
  bool isVitalsFilled = false;
  final GlobalKey<ScaffoldState> scaffoldKey;
  final Function(bool) onVitalButtonClick;
  TextEditingController complaintsController;

  ComplaintsCard(
      {required this.isVitalsFilled,
      required this.scaffoldKey,
      required this.onVitalButtonClick,
      required this.complaintsController});

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),

      // Reduce outer padding
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// TITLE + BUTTON
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Complaints',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15.0,
                      color: ArgonColors.black,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    onVitalButtonClick(true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isVitalsFilled
                        ? ArgonColors.green
                        : ArgonColors.primary,

                    // ✅ SAME compact padding on all sides
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),

                    minimumSize: const Size(0, 0), // remove default height
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Vitals',
                    style: TextStyle(
                      fontSize: 10, // ✅ SAME font size
                      fontWeight: FontWeight.normal,
                      color: Colors.white,
                    ),
                  ),
                ),

                /*ElevatedButton(
                  onPressed: () {
                    onVitalButtonClick(true);
                  },
                  child: Text(
                    'Vitals',
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      fontSize: 13.0,
                      color: Colors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(70, 32),
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    backgroundColor:isVitalsFilled ?ArgonColors.green:
                    ArgonColors.primary,
                  ),
                ),*/
              ],
            ),

            const SizedBox(height: 6),

            /// COMPLAINTS INPUT
            TextField(
              controller: complaintsController,
              maxLines: 2,
              style: TextStyle(fontSize: 12),
              decoration: InputDecoration(
                // hintText: 'Patient reports headache and fatigue...',
                hintStyle: TextStyle(fontSize: 12),

                // Smaller padding inside the input box
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                // Change border color when NOT focused
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: Colors.grey.shade400, // change your color here
                    width: 1.0,
                  ),
                ),

                // Change border color when focused (typing)
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: ArgonColors.primary, // focused border color here
                    width: 1.0,
                  ),
                ),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),

                isDense: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
