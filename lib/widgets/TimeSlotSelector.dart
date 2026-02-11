import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../constants/Theme.dart';

class TimeSlotSelector extends StatefulWidget {
  final List<String> timeSlots;
  final Function(String) onSelect;
  final String? selectedSlot;
  final DateTime? selectedDate;

  const TimeSlotSelector({
    required this.timeSlots,
    required this.onSelect,
    this.selectedSlot,
    required this.selectedDate,
    Key? key,
  }) : super(key: key);

  @override
  _TimeSlotSelectorState createState() => _TimeSlotSelectorState();
}

class _TimeSlotSelectorState extends State<TimeSlotSelector> {
  int currentPage = 0;
  final int slotsPerPage = 9;

  @override
  void initState() {
    super.initState();
    _setInitialPageToCurrentTime();
  }

  @override
  void didUpdateWidget(covariant TimeSlotSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.timeSlots != widget.timeSlots) {
      _setInitialPageToCurrentTime();
    }
  }

  void _setInitialPageToCurrentTime() {
    if (widget.timeSlots.isEmpty) return;
    DateTime? selectedDate = widget.selectedDate;
    final now = TimeOfDay.now();
    bool found = false;
    int pageIndex = 0;
    int closestPageIndex = 0;
    int smallestDiff = 24 * 60;

    const int slotsPerPage = 9;

    final combinedDateTime = DateTime(
      selectedDate!.year,
      selectedDate.month,
      selectedDate.day,
      now.hour,
      now.minute,
    );

    final nowDateTime = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
      now.hour,
      now.minute,
    );

    if (nowDateTime == combinedDateTime) {
      for (int i = 0; i < widget.timeSlots.length; i += slotsPerPage) {
        final startSlot = widget.timeSlots[i];
        final endSlot = widget
            .timeSlots[min(i + slotsPerPage - 1, widget.timeSlots.length - 1)];

        final startTime = _parseTimeOfDay(startSlot);
        final endTime = _parseTimeOfDay(endSlot);
        if (startTime == null || endTime == null) continue;

        if (_isTimeInRange(now, startTime, endTime)) {
          pageIndex = i ~/ slotsPerPage;
          found = true;
          break;
        }

        final startDiff = _timeDifferenceInMinutes(now, startTime).abs();
        final endDiff = _timeDifferenceInMinutes(now, endTime).abs();
        final diff = min(startDiff, endDiff);

        if (diff < smallestDiff) {
          smallestDiff = diff;
          closestPageIndex = i ~/ slotsPerPage;
        }
      }

      setState(() {
        currentPage = found ? pageIndex : closestPageIndex;
      });
    } else {
      setState(() {
        currentPage = 0; // ✅ Correct assignment
      });
    }
  }

  TimeOfDay? _parseTimeOfDay(String time) {
    try {
      final parts = time.split(":");
      if (parts.length < 2) return null;
      return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    } catch (_) {
      return null;
    }
  }

  bool _isTimeInRange(TimeOfDay now, TimeOfDay start, TimeOfDay end) {
    final nowMinutes = now.hour * 60 + now.minute;
    final startMinutes = start.hour * 60 + start.minute;
    final endMinutes = end.hour * 60 + end.minute;
    return nowMinutes >= startMinutes && nowMinutes <= endMinutes;
  }

  int _timeDifferenceInMinutes(TimeOfDay a, TimeOfDay b) {
    return (a.hour * 60 + a.minute) - (b.hour * 60 + b.minute);
  }

  void nextPage() {
    if ((currentPage + 1) * slotsPerPage < widget.timeSlots.length) {
      setState(() => currentPage++);
    }
  }

  void prevPage() {
    if (currentPage > 0) {
      setState(() => currentPage--);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Prevent invalid page index
    currentPage =
        currentPage.clamp(0, (widget.timeSlots.length - 1) ~/ slotsPerPage);

    final startIndex = currentPage * slotsPerPage;
    final endIndex = min(startIndex + slotsPerPage, widget.timeSlots.length);
    final visibleSlots = widget.timeSlots.sublist(startIndex, endIndex);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (currentPage > 0)
              IconButton(
                icon: const Icon(Icons.arrow_back_ios, size: 18),
                onPressed: prevPage,
              )
            else
              const SizedBox(width: 40),
            Expanded(
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: visibleSlots.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 2.5,
                ),
                itemBuilder: (context, index) {
                  final timeSlot = visibleSlots[index];
                  final isSelected = widget.selectedSlot == timeSlot;

                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                        side: BorderSide(
                          color:
                              isSelected ? ArgonColors.primary : Colors.white,
                          width: 2,
                        ),
                      ),
                    ),
                    onPressed: () => widget.onSelect(timeSlot),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        timeSlot,
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: ArgonColors.black,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            if ((currentPage + 1) * slotsPerPage < widget.timeSlots.length)
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, size: 18),
                onPressed: nextPage,
              )
            else
              const SizedBox(width: 40),
          ],
        ),
      ],
    );
  }
}
