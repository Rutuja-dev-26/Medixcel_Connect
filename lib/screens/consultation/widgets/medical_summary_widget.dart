import 'package:flutter/material.dart';
import 'package:outpatient_department/constants/Theme.dart';

import '../../../Model/Appointment/GetAppointmentData.dart';
import '../../../Model/Appointment/GetAppointments.dart';
import '../../appointment/consultation_photo.dart';
import '../../appointment/consultation_voice.dart';
import '../../patient/patient_history_screen.dart';
import '../consultation_manual.dart';

class MedicalSummaryWidget extends StatefulWidget {
  Appointments? appointment;
  bool? showConsultationOption;
  AppointmentData? appointmentData;
  int? consultationtype;
   MedicalSummaryWidget({super.key, this. appointment, this.showConsultationOption, this.consultationtype, this.appointmentData});

  @override
  State<MedicalSummaryWidget> createState() => _MedicalSummaryWidgetState();
}

class _MedicalSummaryWidgetState extends State<MedicalSummaryWidget> {
  bool isExpanded = false;

  final List<String> dummySummary = [
    "Visited 15 days ago for hypertension and high cholesterol.",
    "Complains of headaches and dizziness (6 visits this year).",
    "Takes Amlodipine 5 mg and Atorvastatin 20 mg.",
    "Allergic to penicillin and peanuts.",
    "Has Type 2 Diabetes for 10 years.",
    "Smokes 5 cigarettes/day and drinks alcohol occasionally.",
    "Family history of heart disease and diabetes.",
    "Recent vitals: BP 150/90, BMI 28.",
    "Needs dietary changes and smoking cessation for better health.",
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        if(widget.showConsultationOption??false)
          Align(
            alignment: Alignment.centerRight,
            child: WhatsappBubbleMenuHorizontalRTL(
              mainButtonColor: ArgonColors.primary,
              mainIconColor: Colors.white,
              items: [
                if (widget.consultationtype!=1)
                  WhatsappBubbleItem(
                    icon: Icons.mic,
                    color: Colors.green,
                    onTap: () => consultationScreenOpen(1),
                  ),
                if (widget.consultationtype!=2)
                  WhatsappBubbleItem(
                    icon: Icons.camera_alt,
                    color: Colors.orange,
                    onTap: () => consultationScreenOpen(2),
                  ),
                if (widget.consultationtype!=3)
                  WhatsappBubbleItem(
                    icon: Icons.note_add_sharp,
                    color: Colors.purple,
                    onTap: () => consultationScreenOpen(3),
                  ),
              ],
            ),
          ),
        /// Title Row
      /*  Row(
          crossAxisAlignment: CrossAxisAlignment.center,
        //  mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: toggleExpand,
              child: const Text(
                "Medical Summary",
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            IconButton(
              icon: Icon(
                isExpanded
                    ? Icons.keyboard_arrow_up
                    : Icons.keyboard_arrow_down,
                color: Colors.black,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: toggleExpand,
            ),
        // Push menu to the right
            if(widget.showConsultationOption??false)
            Spacer(),

            if(widget.showConsultationOption??false)
            WhatsappBubbleMenuHorizontalRTL(
              mainButtonColor: ArgonColors.primary,
              mainIconColor: Colors.white,
              items: [
                if (widget.consultationtype!=1)
                WhatsappBubbleItem(
                  icon: Icons.mic,
                  color: Colors.green,
                  onTap: () => consultationScreenOpen(1),
                ),
                if (widget.consultationtype!=2)
                WhatsappBubbleItem(
                  icon: Icons.camera_alt,
                  color: Colors.orange,
                  onTap: () => consultationScreenOpen(2),
                ),
                if (widget.consultationtype!=3)
                 WhatsappBubbleItem(
                          icon: Icons.note_add_sharp,
                          color: Colors.purple,
                          onTap: () => consultationScreenOpen(3),
                        ),
              ],
            ),
          ],
        ),

        /// Expanded Content
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var text in dummySummary) BulletPoint(text: text),

                const SizedBox(height: 4),

                TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 0),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => PatientHistoryScreen(
                              appointment: widget.appointment)),
                    );
                    print("View Full History clicked");
                  },
                  child:   Padding(
                    padding: EdgeInsetsGeometry.symmetric(vertical: 5, ),
                    child: Text(
                      "View Full History",
                      style: TextStyle(
                        color: Colors.blue,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 4),
              ],
            ),
          ),*/
      ],
    );
  }

  void toggleExpand() {
    setState(() => isExpanded = !isExpanded);
  }

  void consultationScreenOpen(int itemID){

    if(itemID==1){
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => VoiceConsultationScreen(
              appointment: widget.appointment!,
              appointmentData: widget.appointmentData,
            )),
      );
    }
    else if (itemID==2){
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
            builder: (context) => ConsultationPhotoScreen(
              appointment: widget.appointment!,
              getAppointmentData: widget.appointmentData,
            )),
      );
    }
    else if(itemID==3){
      Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) =>
                ConsultationManualPage(
                  appointment: widget.appointment!,
                  getAppointmentData: widget.appointmentData,
                ),
          ));
    }



  }
}

class BulletPoint extends StatelessWidget {
  final String text;

  const BulletPoint({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 5),
          child: Icon(Icons.circle, size: 6, color: Colors.black54),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              height: 1.3,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
class WhatsappBubbleMenuHorizontalRTL extends StatefulWidget {
  final List<WhatsappBubbleItem> items;
  final Color mainButtonColor;
  final Color mainIconColor;

  const WhatsappBubbleMenuHorizontalRTL({
    Key? key,
    required this.items,
    this.mainButtonColor = Colors.teal,
    this.mainIconColor = Colors.white,
  }) : super(key: key);

  @override
  State<WhatsappBubbleMenuHorizontalRTL> createState() =>
      _WhatsappBubbleMenuHorizontalRTLState();
}

class _WhatsappBubbleMenuHorizontalRTLState
    extends State<WhatsappBubbleMenuHorizontalRTL>
    with SingleTickerProviderStateMixin {
  bool isOpen = false;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 200),
    );
  }

  void toggle() {
    if (isOpen) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
    setState(() => isOpen = !isOpen);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // HORIZONTAL MENU ITEMS (appear to the left)
        AnimatedBuilder(
          animation: _controller,
          builder: (_, child) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(widget.items.length, (i) {
                final item = widget.items[i];

                return Transform.translate(
                  offset: Offset(
                    (1 - _controller.value) * 20, // slide from right
                    0,
                  ),
                  child: Opacity(
                    opacity: _controller.value,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 8), // spacing
                      child: buildMenuItem(item, 30),
                    ),
                  ),
                );
              }).reversed.toList(), // reverse to go left from main button
            );
          },
        ),

        // MAIN BUTTON (far right)
        GestureDetector(
          onTap: toggle,
          child: Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: widget.mainButtonColor,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8)],
            ),
            child: Center(
              child: AnimatedBuilder(
                animation: _controller,
                builder: (_, child) {
                  return Icon(
                    isOpen ? Icons.close : Icons.more_horiz, // change only hamburger
                    color: widget.mainIconColor,
                    size: 30 * 0.5,
                  );
                },
              ),
            ),
          ),
        ),

      ],
    );
  }

  Widget buildMenuItem(WhatsappBubbleItem item, double size) {
    return GestureDetector(
      onTap: item.onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: item.color,
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 4)],
        ),
        child: Center(
          child: Icon(
            item.icon,
            size: size * 0.5, // icon scales with button size
            color: Colors.white,
          ),
        ),
      ),
    );
  }

}

class WhatsappBubbleItem {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  WhatsappBubbleItem({
    required this.icon,
    required this.color,
    required this.onTap,
  });
}