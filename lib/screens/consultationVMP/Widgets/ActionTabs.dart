import 'package:flutter/material.dart';

import '../../../constants/Theme.dart';
/*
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
                        fontWeight: */
/* isSelected ?*/ /*

                            FontWeight.bold */
/*: FontWeight.w500*/ /*
,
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
*/

/*class ActionTabs extends StatelessWidget {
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
          padding: const EdgeInsets.all(6),
          color: Colors.white,
          child: TabBar(
            controller: controller,
            indicator: BoxDecoration(
              color: ArgonColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            indicatorPadding: EdgeInsets.zero,
            labelPadding: EdgeInsets.zero,
            overlayColor: MaterialStateProperty.all(Colors.transparent),
            dividerColor: Colors.transparent,
            tabs: List.generate(tabs.length, (index) {
              final isSelected = controller.index == index;

              return Tab(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? ArgonColors.primary.withOpacity(0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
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
                      const SizedBox(width: 8),
                      Text(
                        tabs[index].title,
                        style: TextStyle(
                          fontSize: isSelected ? 15 : 14,
                          fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                          color: isSelected
                              ? ArgonColors.primary
                              : const Color(0xFF666666),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}*/
/*class ActionTabs extends StatelessWidget {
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
            indicatorWeight: 4,
            labelPadding: EdgeInsets.zero,
            dividerColor: const Color(0xFFE0E0E0),
            tabs: List.generate(tabs.length, (index) {
              final isSelected = controller.index == index;

              return Tab(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Left accent bar (selected only)
                      */ /*AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 3,
                        height: isSelected ? 22 : 0,
                        decoration: BoxDecoration(
                          color: ArgonColors.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      if (isSelected) const SizedBox(width: 6),
*/ /*
                      // Icon
                      Transform.scale(
                        scale: isSelected ? 1.1 : 1.0,
                        child: Image.asset(
                          tabs[index].icon,
                          width: 16,
                          height: 16,
                          color: isSelected
                              ? ArgonColors.primary
                              : const Color(0xFF666666),
                        ),
                      ),

                      const SizedBox(width: 8),

                      // Text
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          fontSize: isSelected ? 15 : 14,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          color: isSelected
                              ? ArgonColors.primary
                              : const Color(0xFF666666),
                        ),
                        child: Text(tabs[index].title),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}*/
/*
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
          height: 52,
          color: Colors.white,
          child: CustomPaint(
            painter: ChromeTabPainter(
              tabCount: tabs.length,
              selectedIndex: controller.index,
              color: ArgonColors.primary,
            ),
            child: TabBar(
              controller: controller,
              indicator: const BoxDecoration(),
              dividerColor: Colors.transparent,
              tabs: List.generate(tabs.length, (index) {
                final isSelected = controller.index == index;

                return Tab(
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          tabs[index].icon,
                          width: 18,
                          height: 18,
                          color: isSelected
                              ? ArgonColors.primary
                              : const Color(0xFF666666),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          tabs[index].title,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? ArgonColors.primary
                                : const Color(0xFF666666),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        );
      },
    );
  }
}

class ChromeTabPainter extends CustomPainter {
  final int tabCount;
  final int selectedIndex;
  final Color color;

  ChromeTabPainter({
    required this.tabCount,
    required this.selectedIndex,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final tabWidth = size.width / tabCount;
    final bottomY = size.height;

    // 1️⃣ Draw bottom line across ALL tabs except selected
    for (int i = 0; i < tabCount; i++) {
      if (i == selectedIndex) continue;

      final startX = i * tabWidth;
      final endX = startX + tabWidth;

      canvas.drawLine(
        Offset(startX, bottomY),
        Offset(endX, bottomY),
        paint,
      );
    }

    // 2️⃣ Draw selected tab: LEFT + TOP + RIGHT
    final selStartX = selectedIndex * tabWidth;
    final selEndX = selStartX + tabWidth;

    // Left
    canvas.drawLine(
      Offset(selStartX, bottomY),
      Offset(selStartX, 0),
      paint,
    );

    // Top
    canvas.drawLine(
      Offset(selStartX, 0),
      Offset(selEndX, 0),
      paint,
    );

    // Right
    canvas.drawLine(
      Offset(selEndX, 0),
      Offset(selEndX, bottomY),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant ChromeTabPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex;
  }
}
*/

/*

class SelectedTabPainter extends CustomPainter {
  final Color color;

  SelectedTabPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // LEFT
    canvas.drawLine(
      Offset(0, size.height),
      Offset(0, 0),
      paint,
    );

    // TOP
    canvas.drawLine(
      Offset(0, 0),
      Offset(size.width, 0),
      paint,
    );

    // RIGHT
    canvas.drawLine(
      Offset(size.width, 0),
      Offset(size.width, size.height),
      paint,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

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
          height: 52,
          color: Colors.white,
          child: TabBar(
            controller: controller,
            indicator: const BoxDecoration(),
            dividerColor: Colors.transparent,
            tabs: List.generate(tabs.length, (index) {
              final isSelected = controller.index == index;
              return Tab(
                child: SizedBox.expand(
                  child: CustomPaint(
                    painter: isSelected
                        ? SelectedTabPainter(
                            color: ArgonColors.primary,
                          )
                        : null, // ✅ paint ONLY selected
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Image.asset(
                            tabs[index].icon,
                            width: 18,
                            height: 18,
                            color: isSelected
                                ? ArgonColors.primary
                                : const Color(0xFF666666),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            tabs[index].title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? ArgonColors.primary
                                  : const Color(0xFF666666),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
*/

/*class ActionTabs extends StatelessWidget {
  final TabController controller;
  final List<({String icon, String title})> tabs;

  const ActionTabs({
    super.key,
    required this.controller,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    return TabBar(
      controller: controller,
      indicatorSize: TabBarIndicatorSize.tab, // 🔥 FULL TAB AREA
      indicator: BoxDecoration(
        color: ArgonColors.primary, // selected fill
      ),
      dividerColor: const Color(0xFFE0E0E0),
      labelColor: Colors.white,
      unselectedLabelColor: const Color(0xFF666666),
      tabs: List.generate(tabs.length, (index) {
        return Tab(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                tabs[index].icon,
                width: 18,
                height: 18,
                color: controller.index == index
                    ? Colors.white
                    : const Color(0xFF666666),
              ),
              const SizedBox(width: 8),
              Text(
                tabs[index].title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}*/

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
    return Material(
      color: Colors.blue.shade50, //Colors.white,
      borderRadius: BorderRadius.circular(12), // 🔥 outer rounding
      elevation: 2, // 🔥 Material surface
      child: TabBar(
        controller: controller,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: ArgonColors.primary,
          borderRadius: BorderRadius.circular(12), // 🔥 outer rounding
        ),
        overlayColor: MaterialStateProperty.all(
          ArgonColors.primary.withOpacity(0.08), // ripple overlay
        ),
        labelColor: Colors.white,
        unselectedLabelColor: const Color(0xFF666666),
        dividerColor: Colors.transparent,
        tabs: List.generate(tabs.length, (index) {
          final isSelected = controller.index == index;

          return Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: isSelected ? 1.1 : 1.0, // subtle pop
                  duration: const Duration(milliseconds: 200),
                  child: Image.asset(
                    tabs[index].icon,
                    width: 18,
                    height: 18,
                    color: isSelected ? Colors.white : const Color(0xFF666666),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  tabs[index].title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}

/*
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
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.grey[200], // same outer bg
            borderRadius: BorderRadius.circular(10),
          ),
          child: TabBar(
            controller: controller,
            indicator: const BoxDecoration(), // remove default
            dividerColor: Colors.transparent,
            overlayColor: MaterialStateProperty.all(Colors.transparent),
            labelPadding: EdgeInsets.zero,
            tabs: List.generate(tabs.length, (index) {
              final isSelected = controller.index == index;

              return Tab(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.all(4),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.white : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: isSelected
                        ? [
                      const BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                      )
                    ]
                        : [],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        tabs[index].icon,
                        width: 16,
                        height: 16,
                        color: isSelected
                            ? ArgonColors.primary
                            : Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tabs[index].title,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ? ArgonColors.primary
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
*/

/*class ActionTabs extends StatelessWidget {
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
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color:Colors.blue.shade50,// Colors.grey[200], // same outer bg
            borderRadius: BorderRadius.circular(10),
          ),
          child: TabBar(
            controller: controller,
            indicator: const BoxDecoration(), // remove default
            dividerColor: Colors.transparent,
            overlayColor: MaterialStateProperty.all(Colors.transparent),
            labelPadding: EdgeInsets.zero,
            tabs: List.generate(tabs.length, (index) {
              final isSelected = controller.index == index;

              return Tab(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.all(4),
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected ? ArgonColors.primary//Colors.white
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: isSelected
                        ? [
                      const BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                      )
                    ]
                        : [],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        tabs[index].icon,
                        width: 16,
                        height: 16,
                        color: isSelected
                            ? Colors.white//ArgonColors.primary
                            : Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        tabs[index].title,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isSelected
                              ?Colors.white//s ArgonColors.primary
                              : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}*/
