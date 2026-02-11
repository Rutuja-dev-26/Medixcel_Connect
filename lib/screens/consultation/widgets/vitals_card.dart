import 'package:flutter/material.dart';


import '../../../constants/Theme.dart';

class VitalsCard extends StatefulWidget {
  @override
  _VitalsCardState createState() => _VitalsCardState();
}

class _VitalsCardState extends State<VitalsCard> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, String> vals = {};
  bool isVitalsExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: Padding(
        padding: EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Vitals',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15.0,
                    color: ArgonColors.black,
                  ),
                ),
                SizedBox(width: 3),
                IconButton(
                  icon: Icon(
                    isVitalsExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: ArgonColors.black,
                  ),
                  onPressed: () {
                    setState(() {
                      isVitalsExpanded = !isVitalsExpanded;
                    });
                  },
                ),
              ],
            ),
            if (isVitalsExpanded) ...[
              SizedBox(height: 8),
              Form(
                key: _formKey,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ['Temp','HR','RR','BP','Wt','BMI','RBS'].map((label) {
                    return SizedBox(
                      width: (MediaQuery.of(context).size.width - 64) / 3,
                      child: TextFormField(
                        decoration: InputDecoration(
                          labelText: label,
                          labelStyle: TextStyle(fontSize: 12),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                        ),
                        onSaved: (v) => vals[label] = v ?? '',
                      ),
                    );
                  }).toList(),
                ),
              ),
              SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton(
                  onPressed: () {
                    _formKey.currentState?.save();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Vitals saved (placeholder)')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ArgonColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(
                      fontWeight: FontWeight.normal,
                      fontSize: 15.0,
                      color: ArgonColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
