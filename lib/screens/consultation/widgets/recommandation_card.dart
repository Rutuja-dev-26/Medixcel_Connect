import 'package:flutter/material.dart';
import 'package:outpatient_department/constants/utils.dart';
import '../../../constants/Theme.dart';

class RecommandationCard extends StatefulWidget {
  List<String?> added;
  RecommandationCard({super.key, required this.added});

  @override
  State<RecommandationCard> createState() => _RecommandationCardState();
}

class _RecommandationCardState extends State<RecommandationCard> {
  final TextEditingController ctrl = TextEditingController();

  bool showAdd = false; // <-- NEW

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
              'Recommendations',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: ArgonColors.black,
              ),
            ),

            const SizedBox(height: 6),

            /// Search/add field
            TextField(
              controller: ctrl,
              onChanged: (val) {
                setState(() {
                  showAdd = val.trim().isNotEmpty;
                });
              },
              style: TextStyle(fontSize: 12),
              decoration: InputDecoration(
                hintText: 'Add or Search Recommendations',
                hintStyle: TextStyle(fontSize: 12),
                prefixIcon: Icon(Icons.search, size: 18),

                /// Add icon on right
                suffixIcon: showAdd
                    ? IconButton(
                        icon:
                            Icon(Icons.add_circle, color: ArgonColors.primary),
                        onPressed: () {
                          String text = ctrl.text.trim();

                          if (text.isEmpty) return;

                          // Check duplicate (case-insensitive)
                          bool exists = widget.added
                              .map((e) => e?.toLowerCase())
                              .contains(text.toLowerCase());

                          if (exists) {
                            Utils.showToastMessage("Already added");
                            return;
                          }

                          setState(() {
                            widget.added.add(text);
                            ctrl.clear();
                            showAdd = false;
                          });

                          FocusScope.of(context).unfocus();
                        },
                      )
                    : null,

                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: Colors.grey.shade400),
                ),

                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide(color: ArgonColors.primary),
                ),

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                isDense: true,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              ),
            ),

            const SizedBox(height: 6),

            /// Chips
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: widget.added.map((s) => practoChip(s!)).toList(),
            ),

            const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }

  Widget practoChip(String label) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: ArgonColors.green,
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.medical_services_outlined,
              size: 18, color: ArgonColors.green),
          SizedBox(width: 8),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: ArgonColors.green,
              ),
              softWrap: true,
              overflow: TextOverflow.visible,
            ),
          ),
          SizedBox(width: 6),
          GestureDetector(
            onTap: () => setState(() => widget.added.remove(label)),
            child: Icon(Icons.close_rounded, size: 16, color: Colors.green),
          )
        ],
      ),
    );
  }
}
