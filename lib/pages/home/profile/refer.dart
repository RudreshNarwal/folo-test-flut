import 'package:flutter/material.dart';
import 'package:folomoney/config/images.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:share_plus/share_plus.dart';

class Refer extends StatefulWidget {
  const Refer({super.key});

  @override
  State<Refer> createState() => _ReferState();
}

class _ReferState extends State<Refer> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(leading: BackButton()),
            body: SingleChildScrollView(
                padding: EdgeInsets.all(16),
                child: Column(children: [
                  Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Image.asset(Images.refer, height: 180)),
                  Text('Invite your friends on folo',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, height: 1.83, color: Color(0xff0F172A))),
                  Text('Share this code to refer your friends & family',
                      style: TextStyle(fontSize: 12, height: 1.83, color: Color(0xff475569))),
                  SizedBox(height: 32),
                  FoloButton(
                      onPressed: () {
                        Share.share('Build Credit, Get Rewards & Save more. https://play.google.com/store/apps/details?id=com.folomoney&hl=en_IN&gl=US', subject: 'Discover your financial status in minutes!!');
                      },
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [Image.asset(Images.whatsapp, height: 20), SizedBox(width: 8), Text('Share via WhatsApp')])),
                  // Padding(
                  //     padding: EdgeInsets.all(30),
                  //     child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  //       GestureDetector(onTap: () {}, child: Image.asset(Images.telegram, height: 40)),
                  //       SizedBox(width: 16),
                  //       GestureDetector(onTap: () {}, child: Image.asset(Images.twitter, height: 40))
                  //     ])),
                  SizedBox(height: 30),
                  Image.asset(Images.qr, height: 150)
                ]))));
  }
}
