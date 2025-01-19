import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/pages/home/dashboard/dashboard.dart';
import 'package:folomoney/pages/home/dashboard/dashbord_new.dart';
import 'package:folomoney/pages/home/loan/loan.dart';
import 'package:folomoney/pages/home/profile/profile.dart';

import '../../reactive/providers/app_provider.dart';
import '../../utilities/get_folo.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Widget> _pages = [
    DashboardNewPage(),
    // Loan(),
    // DashboardPage(),
    // ProfilePage(),
  ];
  final _pageController = PageController();

  @override
  Widget build(BuildContext context) {
    final selectedIndex = context.watch<AppProvider>().selectedNavigationRailIndex;
    return SafeArea(
        child: Scaffold(
            body: PageView(
              controller: _pageController,
              children: _pages,
              physics: const NeverScrollableScrollPhysics(), // Disable swipe
            ),
            // floatingActionButton: FloatingActionButton(
            //     onPressed: () {
            //       GetFolo.snackBar(context, content: 'Your wallet creation is under review. You\'ll have full access to all features once approved');
            //     },
            //     child: Icon(Icons.qr_code_scanner, color: Colors.white)),
            // floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
            // bottomNavigationBar: NavigationBarTheme(
            //     data: NavigationBarThemeData(
            //       backgroundColor: Color(0xffF2F8FF), // Set the background color here
            //       indicatorColor: Colors.blueAccent.withOpacity(0.8), // Adjust indicator color if needed
            //     ),
            //     child: NavigationBar(
            //         destinations: [
            //           NavigationDestination(icon: Icon(Icons.home), label: 'Dashboard', selectedIcon: Icon(Icons.home, color: Colors.white)),
            //           NavigationDestination(icon: Icon(Icons.money), label: 'Quick Boost', selectedIcon: Icon(Icons.money, color: Colors.white)),
            //           NavigationDestination(icon: Icon(Icons.speed), label: 'Credit Score', selectedIcon: Icon(Icons.speed, color: Colors.white)),
            //           NavigationDestination(icon: Icon(Icons.person), label: 'Profile', selectedIcon: Icon(Icons.person, color: Colors.white))
            //         ],
            //         selectedIndex: selectedIndex,
            //         onDestinationSelected: (index) {
            //           setState(() {
            //           context.read<AppProvider>().selectedNavigationRailIndex = index;
            //             _pageController.jumpToPage(index); // Navigate using PageController
            //           });
            //         }))
        ));
  }
}
