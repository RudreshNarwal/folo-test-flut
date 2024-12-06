import 'package:flutter/material.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/pages/home/dashboard/dashboard.dart';
import 'package:folomoney/pages/home/loan/loan.dart';
import 'package:folomoney/pages/home/profile/profile.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  // 1. Using IndexedStack for better performance:
  // Instead of using _body.elementAt, we now use an IndexedStack.
  // IndexedStack only builds the currently visible widget, 
  // improving performance by avoiding unnecessary widget builds.
  final List<Widget> _pages = [DashboardPage(), Loan(), ProfilePage()];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        // 2. Displaying the widget using IndexedStack:
        body: IndexedStack(
          index: _selectedIndex,
          children: _pages,
        ),
        bottomNavigationBar: BottomNavigationBar(
          items: const <BottomNavigationBarItem>[
            BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Dashboard'),
            BottomNavigationBarItem(icon: Icon(Icons.money), label: 'Quick Boost'),
            BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile')
          ],
          currentIndex: _selectedIndex,
          selectedItemColor: kSecondaryLight,
          unselectedItemColor: Colors.grey,
          showUnselectedLabels: true,
          iconSize: 26,
          selectedFontSize: 12,
          unselectedFontSize: 11,
          type: BottomNavigationBarType.fixed,
          onTap: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
        ),
      ),
    );
  }
}
