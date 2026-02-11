/*
import 'package:flutter/material.dart';
import 'package:get_storage/get_storage.dart';
import 'package:outpatient_department/constants/Theme.dart';

class ActionTabs extends StatefulWidget {
  final int selectedIndex;
  final void Function(int index, String tabName) onChanged;

  const ActionTabs({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
  });

  @override
  State<ActionTabs> createState() => _ActionTabsState();
}

class _ActionTabsState extends State<ActionTabs> {
  final box = GetStorage();

  late List<({String icon, String title})> _tabs;

  @override
  void initState() {
    super.initState();

    final String emrDefault = box.read('selectedOption') ?? "";

    _tabs = emrDefault == "Use AI"
        ? [
            (icon: 'assets/img/mic.png', title: 'Voice RX'),
            (icon: 'assets/img/pencil.png', title: 'Write'),
            (icon: 'assets/img/upload.png', title: 'Upload'),
          ]
        : emrDefault == "Take Photo"
            ? [
                (icon: 'assets/img/upload.png', title: 'Upload'),
                (icon: 'assets/img/pencil.png', title: 'Write'),
                (icon: 'assets/img/mic.png', title: 'Voice RX'),
              ]
            : [
                (icon: 'assets/img/pencil.png', title: 'Write'),
                (icon: 'assets/img/mic.png', title: 'Voice RX'),
                (icon: 'assets/img/upload.png', title: 'Upload'),
              ];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Row(
        children: List.generate(_tabs.length, (index) {
          final isActive = widget.selectedIndex == index;
          final tab = _tabs[index];

          return Expanded(
            child: InkWell(
              onTap: () => widget.onChanged(index,tab.title),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color:
                          isActive ? ArgonColors.primary : Colors.transparent,
                      width: 3,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      tab.icon,
                      width: 16,
                      height: 16,
                      color: isActive
                          ? ArgonColors.primary
                          : const Color(0xFF666666),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      tab.title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isActive
                            ? ArgonColors.primary
                            : const Color(0xFF666666),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
*/
import 'package:flutter/material.dart';

import '../../../constants/Theme.dart';

class ActionTabs extends StatelessWidget {
  final TabController controller;
  final List<({String icon, String title})> tabs;

  const ActionTabs({
    super.key,
    required this.controller,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return Container(
          color: Colors.white,
          child: TabBar(
            controller: controller,
            indicatorColor: ArgonColors.primary,
            indicatorWeight: 3,
            labelColor: ArgonColors.primary,
            unselectedLabelColor: const Color(0xFF666666),
            dividerColor: const Color(0xFF999999),
            dividerHeight: 0.5,
            tabs: List.generate(tabs.length, (index) {
              final isSelected = controller.index == index;

              return Tab(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      tabs[index].icon,
                      width: isSelected ? 18 : 16,
                      height: isSelected ? 18 : 16,
                      color: isSelected
                          ? ArgonColors.primary
                          : const Color(0xFF666666),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      tabs[index].title,
                      style: TextStyle(
                        fontSize: isSelected ? 16 : 14,
                        fontWeight: /* isSelected ?*/
                        FontWeight.bold /*: FontWeight.w500*/,
                        color: isSelected
                            ? ArgonColors.primary
                            : const Color(0xFF666666),
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
