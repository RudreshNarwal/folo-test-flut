import 'package:flutter/material.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/utilities/helper.dart';
import 'package:get/get.dart';
import 'package:strings/strings.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  static final _profileData = [
    // ProfilePageArguments(
    //     title: 'Credit Builder', icon: Icons.credit_score, route: AppRouter.creditBuilderPageRoute, iconColor: Color(0xffE39B10)),
    // ProfilePageArguments(title: 'Payments History', icon: Icons.history, route: AppRouter.paymentHistoryPageRoute),
    ProfilePageArguments(title: 'Refer & Earn CASH', icon: Icons.people, route: AppRouter.referPageRoute),
    ProfilePageArguments(title: 'FAQ\'s', icon: Icons.sms, route: AppRouter.faqPageRoute),
    ProfilePageArguments(title: 'About Folo', icon: Icons.live_help, route: AppRouter.aboutPageRoute),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
          appBar: AppBar(),
            body: _body,
            bottomNavigationBar: Padding(
                padding:  EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
                child: OutlinedButton(
                    onPressed: () {
                      Helper.logOut();
                    },
                    child: Text('Log Out')))));
  }

  Widget get _body => SingleChildScrollView(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 32),
      child: Column(children: [
        Card(
            elevation: 0,
            color: Color(0xffF8FAFC),
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 26.0, horizontal: 8.0),
              child: ListTile(
                  onTap: () {
                    Get.toNamed(AppRouter.profileDetailPageRoute);
                  },
                  leading: Icon(Icons.account_circle, color: Color(0xff727280), size: 50),
                  title: Text('${camelize(GetFolo.user().firstName)} ${camelize(GetFolo.user().lastName)}',
                      style: TextStyle(fontSize: 12, height: 2, color: Color(0xff0F172A))),
                  subtitle: Text('${GetFolo.user().countryCode.replaceAll('+', '')}${GetFolo.user().mobile}',
                      style: TextStyle(fontSize: 12, height: 1.82, color: Color(0xff727280))),
                  trailing: Icon(Icons.arrow_forward_ios_outlined, color: Color(0xffB3A4BA), size: 18)),
            )),
        SizedBox(height: 32),
        ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) => ListTile(
                onTap: () {
                  Get.toNamed(_profileData[index].route);
                },
                leading: Icon(_profileData[index].icon, color: _profileData[index].iconColor),
                title: Text(_profileData[index].title),
                trailing: Icon(Icons.arrow_forward_ios_outlined, color: Color(0xffB3A4BA), size: 18)),
            separatorBuilder: (context, index) => Divider(indent: 20, endIndent: 20, color: Color(0xffF1F5F9)),
            itemCount: _profileData.length),
      ]));
}

class ProfilePageArguments {
  ProfilePageArguments({required this.title, required this.icon, required this.route, this.iconColor = const Color(0xffB3A4BA)});

  final String title;
  final IconData icon;
  final String route;
  final Color iconColor;
}
