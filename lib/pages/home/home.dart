import 'package:flutter/material.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/pages/home/accounts/accounts.dart';
import 'package:folomoney/pages/home/dashboard/dashboard.dart';
import 'package:folomoney/pages/home/profile/profile.dart';
import 'package:folomoney/widgets/work_in_progress.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  List<Widget> _body = [DashboardPage(), AccountsPage(), WorkInProgress(), ProfilePage()];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            body: _body.elementAt(_selectedIndex),
            bottomNavigationBar: BottomNavigationBar(
                items: const <BottomNavigationBarItem>[
                  BottomNavigationBarItem(icon: Icon(Icons.pie_chart), label: 'Dashboard'),
                  BottomNavigationBarItem(icon: Icon(Icons.insert_chart), label: 'Accounts'),
                  BottomNavigationBarItem(icon: Icon(Icons.verified), label: 'Offers'),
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
                })));
  }
}
