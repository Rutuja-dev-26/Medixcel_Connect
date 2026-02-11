import 'package:flutter/material.dart';


import '../../../constants/Theme.dart';

class FollowUpCard extends StatefulWidget {
  TextEditingController followupInstructionController;
  TextEditingController followupDateController;

   FollowUpCard({super.key,required this.followupInstructionController,required this.followupDateController});

  @override
  State<FollowUpCard> createState() => _FollowUpCardState();
}

class _FollowUpCardState extends State<FollowUpCard> {

  Future<void> _selectDate(BuildContext context) async {
    DateTime currentDate = DateTime.now();
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: currentDate,
      firstDate: currentDate,
      lastDate: DateTime(2101),
    );

    if (pickedDate != null) {
      setState(() {
        widget.followupDateController.text =
        "${pickedDate.day}-${pickedDate.month}-${pickedDate.year}";
      });
    }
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

            /// Title
            Text(
              'Follow-up',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: ArgonColors.black,
              ),
            ),

            const SizedBox(height: 6),

            /// Date Picker Field
            TextField(
              controller: widget.followupDateController,
              style: TextStyle(fontSize: 12),
              readOnly: true,
              onTap: () => _selectDate(context),
              decoration: InputDecoration(
                hintText: 'Select Date',
                hintStyle: TextStyle(fontSize: 12),
                prefixIcon: Icon(Icons.calendar_today, size: 18),
                // Change border color when NOT focused
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: Colors.grey.shade400,   // change your color here
                    width: 1.0,
                  ),
                ),

                // Change border color when focused (typing)
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: ArgonColors.primary,   // focused border color here
                    width: 1.0,
                  ),
                ),
                isDense: true,
                contentPadding:
                EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),

            const SizedBox(height: 6),

            /// Instructions (compact)
            TextField(
              controller: widget.followupInstructionController,
              maxLines: 3,
              style: TextStyle(fontSize: 12),
              decoration: InputDecoration(
                hintText: 'Instructions',
                hintStyle: TextStyle(fontSize: 12),
                // Change border color when NOT focused
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: Colors.grey.shade400,   // change your color here
                    width: 1.0,
                  ),
                ),

                // Change border color when focused (typing)
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(
                    color: ArgonColors.primary,   // focused border color here
                    width: 1.0,
                  ),
                ),
                isDense: true,
                contentPadding:
                EdgeInsets.symmetric(vertical: 8, horizontal: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),

            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}
