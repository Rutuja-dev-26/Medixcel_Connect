import 'package:flutter/material.dart';
import 'package:outpatient_department/constants/Theme.dart';

import 'PrimaryButton.dart';

class PrescriptionActionBar extends StatefulWidget {
  final VoidCallback onSaveDraft;
  final VoidCallback onSaveNext;

  const PrescriptionActionBar({
    super.key,
    required this.onSaveDraft,
    required this.onSaveNext,
  });

  @override
  State<PrescriptionActionBar> createState() => _PrescriptionActionBarState();
}

class _PrescriptionActionBarState extends State<PrescriptionActionBar> {

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Colors.grey.shade300),
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            PrimaryButton(
              label: 'Save & Next',
              width: 180,
              isNeedIcon: true,
              onPressed: widget.onSaveNext,
            ),

            /*Expanded(
              child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black87,
                    side: const BorderSide(color:  Color(0xFFDADCE0)
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  onPressed: widget.onSaveDraft,
                  child: const Text(
                    "Save as Draft",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color:  Color(0xFF333333)
                    ),
                  )),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: ArgonColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                onPressed: widget.onSaveNext,
                child: const Text(
                  "Save & Next",
                  style: TextStyle(
                      fontSize: 14,
                      color: Colors.white,
                      fontWeight: FontWeight.bold),
                ),
              ),
            ),*/

          ],
        ),
      ),
    );
  }
}
