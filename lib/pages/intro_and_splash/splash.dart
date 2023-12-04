import 'package:flutter/material.dart';
import 'package:folomoney/config/images.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Center(child: Image.asset(Images.logo, height: 46)),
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
