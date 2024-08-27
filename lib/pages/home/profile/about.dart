import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:folomoney/config/images.dart';
import 'package:folomoney/utilities/helper.dart';

import '../../../layout/device.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(leading: BackButton()),
            body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('About Us', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, height: 1.83, color: Color(0xff0F172A))),
                  SizedBox(height: 32),
                  Text('Together, lets rule your financial well-being.'),
                  SizedBox(height: 8),
                  Text('Folomoney offers personalized digital banking to empower consumers build credit, Spend wisely & Invest more all in one place.'),
                  SizedBox(height: 12),
                  TextButton(
                      onPressed: () {
                        Helper.openUrl(url: 'https://folomoney.com/');
                      },
                      child: Text('https://folomoney.com/')),
                  SizedBox(height: 24),
                  Text('Contact Us', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, height: 1.83, color: Color(0xff0F172A))),
                  SizedBox(height: 8),
                  Text('care@folomoney.com'),
                  SizedBox(height: 16),
                  Row(children: [
                    GestureDetector(
                        onTap: () {
                          Helper.openUrl(url: 'https://www.facebook.com/folomoney');
                        },
                        child: Image.asset(Images.facebook, height: 30, width: 30)),
                    SizedBox(width: Device.margin(context)),
                    GestureDetector(
                        onTap: () {
                          Helper.openUrl(url: 'https://www.instagram.com/folomoney/');
                        },
                        child: Image.asset(Images.instagram, height: 30, width: 30)),
                    SizedBox(width: Device.margin(context)),
                    GestureDetector(
                        onTap: () {
                          Helper.openUrl(url: 'https://www.linkedin.com/company/folomoney/');
                        },
                        child: Image.asset(Images.linkedIn, height: 30, width: 30)),
                    SizedBox(width: Device.margin(context)),
                    GestureDetector(
                        onTap: () {
                          Helper.openUrl(url: 'https://www.tiktok.com/@folomoney?_t=8pDy6EDBy3a&_r=1');
                        },
                        child: Icon(Icons.tiktok, size: 30))
                  ])
                ]))));
  }
}
