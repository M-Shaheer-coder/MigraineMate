
import 'dart:ui';

import 'package:flutter/material.dart';

import '../../widgets/aurora_background.dart';
import '../../widgets/hover_effect.dart';

import '../dashboard/dashboard_screen.dart';
import '../ai/ai_screen.dart';
import '../calendar/calendar_screen.dart';
import '../emergency/emergency_contact_screen.dart';
import '../reports/pdf_export_screen.dart';
import '../more/more_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  final List<Widget> _pages = const [
    DashboardScreen(),
    AiScreen(),
    CalendarScreen(),
    EmergencyContactScreen(),
    PdfExportScreen(),
    MoreScreen(),
  ];

  final List<NavigationDestination> _destinations = [
    NavigationDestination(
      icon: HoverEffect(
        glowColor: const Color(0xFF39D9E8),
        child: const Icon(Icons.home_outlined),
      ),
      selectedIcon: HoverEffect(
        glowColor: const Color(0xFF39D9E8),
        child: const Icon(
          Icons.home_rounded,
          color: Color(0xFF39D9E8),
        ),
      ),
      label: 'Home',
    ),
    NavigationDestination(
      icon: HoverEffect(
        glowColor: const Color(0xFF9B7BFF),
        child: const Icon(Icons.auto_awesome_outlined),
      ),
      selectedIcon: HoverEffect(
        glowColor: const Color(0xFF9B7BFF),
        child: const Icon(
          Icons.auto_awesome,
          color: Color(0xFF9B7BFF),
        ),
      ),
      label: 'AI',
    ),
    NavigationDestination(
      icon: HoverEffect(
        glowColor: const Color(0xFF39D9E8),
        child: const Icon(Icons.calendar_month_outlined),
      ),
      selectedIcon: HoverEffect(
        glowColor: const Color(0xFF39D9E8),
        child: const Icon(
          Icons.calendar_month_rounded,
          color: Color(0xFF39D9E8),
        ),
      ),
      label: 'Calendar',
    ),
    NavigationDestination(
      icon: HoverEffect(
        glowColor: const Color(0xFFFF70B7),
        child: const Icon(Icons.emergency_outlined),
      ),
      selectedIcon: HoverEffect(
        glowColor: const Color(0xFFFF70B7),
        child: const Icon(
          Icons.emergency,
          color: Color(0xFFFF70B7),
        ),
      ),
      label: 'Emergency',
    ),
    NavigationDestination(
      icon: HoverEffect(
        glowColor: const Color(0xFF9B7BFF),
        child: const Icon(Icons.picture_as_pdf_outlined),
      ),
      selectedIcon: HoverEffect(
        glowColor: const Color(0xFF9B7BFF),
        child: const Icon(
          Icons.picture_as_pdf,
          color: Color(0xFF9B7BFF),
        ),
      ),
      label: 'Reports',
    ),
    NavigationDestination(
      icon: HoverEffect(
        glowColor: const Color(0xFFFF70B7),
        child: const Icon(Icons.grid_view_outlined),
      ),
      selectedIcon: HoverEffect(
        glowColor: const Color(0xFFFF70B7),
        child: const Icon(
          Icons.grid_view_rounded,
          color: Color(0xFFFF70B7),
        ),
      ),
      label: 'More',
    ),
  ];

  void _selectPage(int value) {
    if (value == _index) return;

    setState(() {
      _index = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: AuroraBackground(
        child: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) {
              return FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.025, 0.015),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              );
            },
            child: KeyedSubtree(
              key: ValueKey(_index),
              child: _pages[_index],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 0, 10, 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BackdropFilter(
              filter: ImageFilter.blur(
                sigmaX: 22,
                sigmaY: 22,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFF171D3A)
                      .withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.16),
                    width: 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF050816)
                          .withValues(alpha: 0.35),
                      blurRadius: 24,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: NavigationBar(
                  height: 76,
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  surfaceTintColor: Colors.transparent,
                  indicatorColor:
                      const Color(0xFF39D9E8).withValues(alpha: 0.20),
                  indicatorShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  selectedIndex: _index,
                  labelBehavior:
                      NavigationDestinationLabelBehavior.alwaysShow,
                  onDestinationSelected: _selectPage,
                  destinations: _destinations,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
