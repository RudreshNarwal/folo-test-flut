import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/utilities/helper.dart';
import 'package:get/get.dart';
import 'package:strings/strings.dart';

import '../../../config/colors.dart';
import '../../../config/images.dart';
import '../../../layout/device.dart';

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
    ProfilePageArguments(title: 'Credit Builder', icon: Icons.credit_score, route: ''),
    ProfilePageArguments(title: 'Refer & Earn CASH', icon: Icons.people, route: AppRouter.referPageRoute),
    ProfilePageArguments(title: 'FAQ\'s', icon: Icons.sms, route: AppRouter.faqPageRoute),
    ProfilePageArguments(title: 'About Folo', icon: Icons.live_help, route: AppRouter.aboutPageRoute),
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            // appBar: AppBar(),
            body: _body,
            bottomNavigationBar: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
                child: OutlinedButton(
                    onPressed: () {
                      Helper.logOut();
                    },
                    child: Text('Log Out')))));
  }

  Widget get _body => SingleChildScrollView(
          child: Stack(
        children: [
          Container(
              decoration: BoxDecoration(
                  gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [
                Color(0xFF007BFF), // Bottom color
                Color(0xFF2E3192) // Top color
              ])),
              child: Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: <Widget>[
                // Profile Picture and Greeting
                Padding(
                    padding: EdgeInsets.all(Device.margin(context)),
                    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      BackButton(color: Colors.white),
                      // GestureDetector(
                      //     onTap: () {
                      //       Get.toNamed(AppRouter.profileDetailPageRoute);
                      //     },
                      //     child: Text('Edit Profile', style: TextStyle(color: Colors.white)))
                    ])),
                SizedBox(height: 8),
                // Available Balance
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: ListTile(
                      onTap: () {
                        Get.toNamed(AppRouter.profileDetailPageRoute);
                      },
                      leading: CircleAvatar(radius: 22, backgroundImage: AssetImage(Images.profilePicture)),
                      title: GetFolo.user().firstName.isEmpty
                          ? Text('Welcome!', style: TextStyle(color: Colors.white))
                          : Text('${camelize(GetFolo.user().firstName)} ${camelize(GetFolo.user().lastName)}',
                              style: TextStyle(fontSize: 16, height: 2, color: Colors.white)),
                      subtitle: Text('${GetFolo.user().countryCode.replaceAll('+', '')}${GetFolo.user().mobile}',
                          style: TextStyle(fontSize: 12, height: 1.82, color: Colors.white))),
                ),
                SizedBox(height: 14),
                Container(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    height: 25,
                    decoration:
                        BoxDecoration(color: Colors.white, borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40))))
              ]))),
          Padding(
            padding: EdgeInsets.only(top: Device.grid(context) * 2),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 32),
              child: Column(children: [
                SizedBox(height: 18),
                ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: ListTile(
                              onTap: () {
                                if (_profileData[index].route.isEmpty) {
                                  GetFolo.snackBar(context,
                                      content: 'Your wallet creation is under review. You\'ll have full access to all features once approved');
                                } else {
                                  Get.toNamed(_profileData[index].route);
                                }
                              },
                              leading: Container(
                                  width: 52,
                                  height: 52,
                                  decoration: BoxDecoration(color: kCardBgColor, borderRadius: BorderRadius.circular(15)),
                                  child: Icon(_profileData[index].icon, color: _profileData[index].iconColor)),
                              title: Text(_profileData[index].title),
                              trailing: Icon(Icons.arrow_forward_ios_outlined, color: Color(0xffC5C6CB), size: 18)),
                        ),
                    // separatorBuilder: (context, index) => Divider(indent: 20, endIndent: 20, color: Color(0xffF1F5F9)),
                    itemCount: _profileData.length),
              ]),
            ),
          ),
        ],
      ));
}

class ProfilePageArguments {
  ProfilePageArguments({required this.title, required this.icon, required this.route, this.iconColor = const Color(0xFF0070EA)});

  final String title;
  final IconData icon;
  final String route;
  final Color iconColor;
}
