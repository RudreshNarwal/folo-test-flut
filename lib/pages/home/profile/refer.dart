import 'package:flutter/material.dart';
import 'package:folomoney/config/images.dart';
import 'package:folomoney/utilities/get_tejas.dart';
import 'package:folomoney/utilities/helper.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

import '../../../config/keys.dart';
import '../../../utilities/preferences.dart';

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
                  Text('Invite your friends and family on folo',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, height: 1.43, color: Color(0xff0F172A))),
                  Text('Give Ksh10, get upto Ksh30', style: TextStyle(fontWeight: FontWeight.normal, fontSize: 16, height: 1.4, color: Color(0xff0F172A))),
                  SizedBox(height: 8),
                  Text('Earn Ksh10 for the first 2 referrals, Ksh20 for next 4, then Ksh 30 each upto a maximum of Ksh400',
                      style: TextStyle(fontSize: 12, height: 1.83, color: Color(0xff475569)), textAlign: TextAlign.center),
                  SizedBox(height: 16),
                  Text('${GetFolo.user().firstName.toUpperCase()}${Preferences.getString(Keys.mobile).substring(Preferences.getString(Keys.mobile).length - 3)}', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, height: 1.43, color: Color(0xff0F172A))),
                  SizedBox(height: 27),
                  FoloButton(
                      onPressed: () {
                        Share.share('Build Credit, Get Rewards & Save more. https://onelink.to/63pp9y', subject: 'Discover your financial status in minutes!!');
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
