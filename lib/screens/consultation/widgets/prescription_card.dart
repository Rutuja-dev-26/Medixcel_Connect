import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../Model/ConsultationManual/GetPrescriptionsMedicine.dart';
import '../../../constants/Theme.dart';
import 'package:flutter/material.dart';
import '../../../constants/Theme.dart';

class PrescriptionCard extends StatefulWidget {
  final Function(bool) onPrescriptionButtonClick;
  final List<Prescriptions> meds;
  final Function(Prescriptions) onRemove;
  final Function(Prescriptions, bool) onEditPrescriptionButtonClick;

  PrescriptionCard(
      {required this.meds,
      required this.onPrescriptionButtonClick,
      required this.onRemove,
      required this.onEditPrescriptionButtonClick});

  @override
  _PrescriptionCardState createState() => _PrescriptionCardState();
}

class _PrescriptionCardState extends State<PrescriptionCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 5),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// ------------------- Title Row --------------------
            Row(
              children: [
                Text(
                  'Prescription',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: ArgonColors.black,
                  ),
                ),
                Spacer(),
                ElevatedButton.icon(
                  onPressed: () {
                    widget.onPrescriptionButtonClick(true);
                  },
                  icon: const Icon(
                    Icons.add,
                    size: 14, // smaller icon for compact look
                  ),
                  label: const Text(
                    'Add New ',
                    style: TextStyle(fontSize: 10),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ArgonColors.primary,
                    foregroundColor: Colors.white,

                    // ✅ Equal padding on all sides
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),

                    // ✅ Reduce icon–text gap
                   // iconPadding: const EdgeInsets.only(right: 4),

                    minimumSize: const Size(0, 0), // remove default min height
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                /* ElevatedButton.icon(
                  icon: Icon(Icons.add),
                  onPressed: () {
                    widget.onPrescriptionButtonClick(true);
                  },
                  style: ElevatedButton.styleFrom(
                    //minimumSize: Size(double.infinity, 52),
                    backgroundColor: ArgonColors.primary,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  *//*style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size(0, 28),
                    foregroundColor: ArgonColors.primary,
                      backgroundColor: ArgonColors.primary,
                    side: BorderSide(color: ArgonColors.primary),
                  ),*//*
                  label: const Text(
                    'Add New',
                    style: TextStyle(fontSize: 10, color: Colors.white),
                  ),
                ),*/
              ],
            ),

            SizedBox(height: 6),

            /// ------------------- Medicine List --------------------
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
                      /// --- Medicine Icon ---
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.medication,
                          color: ArgonColors.primary,
                          size: 15,
                        ),
                      ),
                      SizedBox(width: 12),

                      /// --- Name & Details ---
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              m.drugName ?? "",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 8),
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8, // horizontal space between items
                              runSpacing: 4, // vertical space between lines
                              children: [
                                /// Dosage
                                if (m.dosage != null &&
                                    m.dosage!.isNotEmpty) ...[
                                  Image.asset(
                                    'assets/img/capsules.png',
                                    width: 13,
                                    height: 13,
                                    color: Colors.black87,
                                  ),
                                  Text(
                                    m.dosage!,
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.black87),
                                  ),
                                ],

                                /// Days
                                if (m.days != null &&
                                    m.days.toString().isNotEmpty) ...[
                                  Image.asset(
                                    'assets/img/time-management.png',
                                    width: 13,
                                    height: 13,
                                    color: Colors.black87,
                                  ),
                                  Text(
                                    "${m.days}",
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.black87),
                                  ),
                                ],

                                /// Start Date
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      'assets/img/calendar.png',
                                      width: 13,
                                      height: 13,
                                      color: Colors.black87,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      "Started: ${DateFormat('dd MMM yyyy').format(DateTime.now())}",
                                      style: TextStyle(
                                          fontSize: 12, color: Colors.black87),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            /*Row(
                              children: [
                                /// Dosage
                                if (m.dosage != null &&
                                    m.dosage!.isNotEmpty) ...[
                                  Image.asset(
                                    'assets/img/capsules.png',
                                    width: 16,
                                    height: 16,
                                    color: Colors.black87, // remove this if your PNG already has color
                                  ),

                                  SizedBox(width: 4),
                                  Text(
                                    m.dosage!,
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.black87),
                                  ),
                                  SizedBox(width: 8),
                                ],


                                /// Days
                                if (m.days != null &&
                                    m.days.toString().isNotEmpty) ...[
                                  Icon(Icons.schedule,
                                      size: 16, color: Colors.black87),
                                  SizedBox(width: 4),
                                  Text(
                                    "${m.days}",
                                    style: TextStyle(
                                        fontSize: 12, color: Colors.black87),
                                  ),
                                ],

                                SizedBox(width: 8),

                                Icon(Icons.calendar_today_rounded, size: 16, color: Colors.black87),
                                SizedBox(width: 4),
                                Text(
                                  "Started: ${DateFormat('dd MMM yyyy').format(DateTime.now())}",
                                  style: const TextStyle(
                                      fontSize: 12, color: Colors.black87),
                                ),

                              ],
                            ),*/

                            /*Text(
                              "${[
                                m.dosage,
                                m.frequency,
                                (m.instructions != null && m.instructions!.isNotEmpty) ? m.instructions : 'Before Meal',
                                (m.days != null && m.days!.toString().isNotEmpty) ? "${m.days} days" : null
                              ].where((e) => e != null && e.toString().isNotEmpty).join(' • ')}",
                              //"${m.dosage ?? ''} • ${m.frequency ?? ''} • ${(m.instructions != null && m.instructions!.isNotEmpty) ? m.instructions: 'Before Meal'} • ${m.days ?? ''} days",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black54,
                              ),
                            ),*/
                            Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  InkWell(
                                    onTap: () {
                                      widget.onEditPrescriptionButtonClick(
                                          m, true);
                                    },
                                    child: Row(
                                      children: [
                                        Image.asset(
                                          'assets/img/edit.png',
                                          width: 16,
                                          height: 16,
                                          color: Colors.grey,
                                        ),
                                        /* Icon(Icons.edit,
                                            color: Colors.grey, size: 18),*/
                                        SizedBox(width: 4),
                                        Text(
                                          "Edit",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  SizedBox(width: 16),
                                  InkWell(
                                    onTap: () {
                                      widget.onRemove(m);
                                      setState(() {
                                        widget.meds.remove(m);
                                      });
                                    },
                                    child: Row(
                                      children: [
                                        Image.asset(
                                          'assets/img/bin.png',
                                          width: 14,
                                          height: 14,
                                          color: Colors.grey,
                                        ),
                                        /* Icon(Icons.delete,
                                            color: Colors.grey, size: 18),
                                      */
                                        SizedBox(width: 4),
                                        Text(
                                          "Remove",
                                          style: TextStyle(
                                            color: Colors.grey,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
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

/*
class PrescriptionCard extends StatefulWidget {
  final Function(bool) onPrescriptionButtonClick;
  final List<Map<String, String>> meds;
  final Function(Map<String, String>) onRemove;

  PrescriptionCard({
    required this.meds,
    required this.onPrescriptionButtonClick,
    required this.onRemove,
  });
  @override
  _PrescriptionCardState createState() => _PrescriptionCardState();
}

class _PrescriptionCardState extends State<PrescriptionCard> {
  */
/*List<Map<String, String>> meds = [
    {
      "name": "Amoxicillin 650mg",
      "dose": "1 tablet",
      "freq": "Morning",
      "instruction": "After food",
      "days": "7"
    },
    {
      "name": "Paracetamol Syrup",
      "dose": "10ml",
      "freq": "3 times daily",
      "instruction": "After meals",
      "days": "5"
    },
    {
      "name": "Chlorhexidine Mouthwash",
      "dose": "15ml",
      "freq": "Twice daily",
      "instruction": "After brushing",
      "days": "14"
    },
  ];*/ /*


  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// Title Row
            Row(
              children: [
                Text(
                  'Prescription',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: ArgonColors.black,
                  ),
                ),
                Spacer(),
                OutlinedButton(
                  onPressed: () {
                    widget.onPrescriptionButtonClick(true);
                    */
/* setState(() {
                      meds.add( {
                        "name": "Amoxicillin 650mg",
                        "dose": "1 tablet",
                        "freq": "Morning",
                        "instruction": "After food",
                        "days": "7"
                      });
                   });*/ /*

                  },
                  style: OutlinedButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size(0, 28),
                    foregroundColor: ArgonColors.primary,
                    side: BorderSide(color: ArgonColors.primary),
                  ),
                  child: const Text(
                    '+ Add New Medicine',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),

            //const SizedBox(height: 6),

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
                          setState(() => widget.meds.remove(m));
                        },
                        child: Icon(Icons.remove_circle,
                            color: Colors.red, size: 15),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),

            // const SizedBox(height: 4),
          ],
        ),
      ),
    );
  }
}
*/
