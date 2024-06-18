import 'package:flutter/material.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/images.dart';
import 'package:folomoney/config/keys.dart';
import 'package:folomoney/services/tu_service.dart';
import 'package:folomoney/utilities/helper.dart';
import 'package:folomoney/utilities/preferences.dart';
import 'package:get/get.dart';

import '../../../layout/device.dart';

class YoungCredit extends StatefulWidget {
  const YoungCredit({super.key});

  @override
  State<YoungCredit> createState() => _YoungCreditState();
}

class _YoungCreditState extends State<YoungCredit> {
  @override
  void initState() {
    _initialize();
    super.initState();
  }

  Future<void> _initialize() async {
    if (!(Preferences.getBool(Keys.registeredForTu) ?? false)) {
      await TuService().registerForTU();
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(
                automaticallyImplyLeading: false, actions: [IconButton(icon: Icon(Icons.close), onPressed: Get.back), SizedBox(width: Device.margin(context))]),
            body: SingleChildScrollView(
                padding: EdgeInsets.all(Device.margin(context)),
                child: Column(children: [
                  Padding(padding: EdgeInsets.all(Device.margin(context)), child: Image.asset(Images.youngCredit, height: 172)),
                  SizedBox(height: Device.margin(context) * 2),
                  Text('You seem to be Credit-young', style: TextStyle(fontSize: 15, height: 1.57, fontWeight: FontWeight.bold)),
                  Text('First step is to get a good Credit Product to build score', style: TextStyle(fontSize: 11, height: 1.57, color: Colors.blueGrey)),
                  SizedBox(height: Device.margin(context) * 2),
                  GestureDetector(
                      onTap: () {
                        Get.toNamed(AppRouter.premiumPageRoute);
                      },
                      child: Image.asset(Images.firstBill, width: double.infinity)),
                  SizedBox(height: Device.margin(context) * 3),
                  Text('having credit products already?', style: TextStyle(fontSize: 11, height: 1.57, color: Colors.blueGrey)),
                  TextButton(
                      onPressed: () {
                        Helper.launchEmail('Care@folomoney.com', 'Issue: ', 'Type a detailed message here...');
                      },
                      child: Text('REPORT AN ISSUE'))
                ]))));
  }
}
