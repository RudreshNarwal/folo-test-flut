import 'package:flutter/material.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/colors.dart';
import 'package:get/get.dart';

class AccountsPage extends StatefulWidget {
  const AccountsPage({super.key});

  @override
  State<AccountsPage> createState() => _AccountsPageState();
}

class _AccountsPageState extends State<AccountsPage> {
  static final _accountsData = [
    AccountsArguments(icon: Icons.credit_card, subTitle: 'Amount: Kshs 1,000,000', title: 'Total Outstanding Loans'),
    AccountsArguments(icon: Icons.credit_card, subTitle: 'Amount: Kshs 1,000,000', title: 'Total Performing Accounts'),
    AccountsArguments(icon: Icons.credit_card, subTitle: 'Amount: Kshs 1,000,000', title: 'Total Non-Performing Accounts'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(automaticallyImplyLeading: false, elevation: 0, title: Text('My Accounts'), centerTitle: true),
        body: Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: ListView.separated(
                itemBuilder: (context, index) => ListTile(
                    onTap: () {
                      Get.toNamed(AppRouter.premiumPageRoute);
                    },
                    leading: Card(
                        elevation: 0,
                        color: Color(0xffF8FAFC),
                        child: Container(height: 45, width: 45, child: Icon(_accountsData[index].icon, color: kPrimaryLight))),
                    title: Text(_accountsData[index].title,
                        style: TextStyle(fontSize: 12, height: 2, color: Color(0xff0F172A), fontWeight: FontWeight.bold)),
                    subtitle: Text(_accountsData[index].subTitle,
                        style: TextStyle(fontSize: 10, height: 1.4, color: Color(0xff475569))),
                    trailing: Icon(Icons.arrow_forward_ios_outlined, color: Color(0xffE2E8F0), size: 18)),
                separatorBuilder: (context, index) => Divider(indent: 24, endIndent: 24, color: Color(0xffF1F5F9)),
                itemCount: _accountsData.length)));
  }
}

class AccountsArguments {
  AccountsArguments({required this.icon, required this.subTitle, required this.title});

  final String title;
  final String subTitle;
  final IconData icon;
}
