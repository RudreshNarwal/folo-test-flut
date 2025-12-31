import 'package:flutter/material.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/pages/home/dashboard/dashbord_new.dart';
import 'package:folomoney/pages/home/discover/discover.dart';
import 'package:folomoney/pages/global_payments/global_payments.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Widget> _pages = [
    DashboardNewPage(),
    GlobalPaymentsPage(),
    DiscoverPage(),
  ];
  final _pageController = PageController();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Scaffold(
        body: PageView(
            controller: _pageController,
            children: _pages,
            physics: const NeverScrollableScrollPhysics(),
            onPageChanged: (index) {
              setState(() {
                _selectedIndex = index;
              });
            }),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(color: Colors.white, boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -4))
          ]),
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              backgroundColor: Colors.white,
              indicatorColor: kPrimaryLight.withOpacity(0.1),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: kPrimaryLight);
                }
                return TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurfaceVariant);
              }),
            ),
            child: NavigationBar(
              elevation: 0,
              height: 70,
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) {
                setState(() {
                  _selectedIndex = index;
                  _pageController.jumpToPage(index);
                });
              },
              destinations: [
                NavigationDestination(
                    icon: Icon(Icons.home_outlined,
                        color: colorScheme.onSurfaceVariant),
                    selectedIcon:
                        Icon(Icons.home_rounded, color: kPrimaryLight),
                    label: 'Home'),
                NavigationDestination(
                    icon: Icon(Icons.public_outlined,
                        color: colorScheme.onSurfaceVariant),
                    selectedIcon:
                        Icon(Icons.public_rounded, color: kPrimaryLight),
                    label: 'Global'),
                NavigationDestination(
                    icon: Icon(Icons.explore_outlined,
                        color: colorScheme.onSurfaceVariant),
                    selectedIcon:
                        Icon(Icons.explore_rounded, color: kPrimaryLight),
                    label: 'Discover')
              ],
            ),
          ),
        ),
      ),
    );
  }
}
