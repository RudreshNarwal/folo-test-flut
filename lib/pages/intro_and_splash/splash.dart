import 'dart:async';

import 'package:flutter/material.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/images.dart';
import 'package:get/get.dart';

import '../../layout/device.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(Duration(seconds: 2), () => Get.offNamed(AppRouter.introPageRoute));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: Device.grid(context)*1.5),
            Center(child: Image.asset(Images.logo, height: 46)),
            Padding(
              padding: EdgeInsets.all(Device.margin(context)*2),
              child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [Image.asset(Images.tu, height: 35)]),
            )
          ]
        ),
        bottomNavigationBar: Padding(
            padding: EdgeInsets.all(32),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text('“Keeping credit utilization under 40%, helps you increase your credit score”',
                  style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 12, color: Color(0xff94A3B8))),
              SizedBox(height: 32),
              LinearProgressIndicator(),
              SizedBox(height: 32)
            ])));
  }
}
