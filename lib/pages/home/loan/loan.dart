import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/config/lottie.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';

import '../../../config/images.dart';
import '../../../config/keys.dart';
import '../../../layout/device.dart';

class Loan extends StatefulWidget {
  const Loan({super.key});

  @override
  State<Loan> createState() => _LoanState();
}

class _LoanState extends State<Loan> {
  static const _details = [
    {Keys.icon: Icons.description_outlined, Keys.title: '100% Digital Process', Keys.subTitle: 'No collateral or income proof required'},
    {Keys.icon: Icons.calendar_month_outlined, Keys.title: 'Upto 60 months repayments', Keys.subTitle: 'Pick a plan best suited for you'},
    {Keys.icon: Icons.whatshot, Keys.title: '24x7 Support', Keys.subTitle: 'Quality support, just a WhatsApp away.'}
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
          decoration: BoxDecoration(
              gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [
            Color(0xFF007BFF), // Bottom color
            Color(0xFF2E3192) // Top color
          ])),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Image.asset(Images.loanAgreement, height: 181),
            SizedBox(height: Device.margin(context)),
            Text('Your spot on the waitlist', style: TextStyle(fontSize: 16, color: Colors.white)),
            Text('681,645', style: TextStyle(fontSize: 28, color: Colors.white, fontWeight: FontWeight.bold)),
            Padding(
                padding: EdgeInsets.all(Device.margin(context)),
                child: Text('Folo Quick Boost is now live. Keep an eye out, we’ll update your spot on the waitlist',
                    textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Colors.white))),
            OutlinedButton(style: Theme.of(context).elevatedButtonTheme.style?.copyWith(
                foregroundColor: MaterialStateProperty.all(Colors.white)), onPressed: (){Get.back();}, child: Text('Back'))
          ])),
    );
  }

  void _showSuccessDialog() {
    showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              content: Column(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.check_circle, color: Colors.green, size: 30),
                SizedBox(height: 16),
                Text("You're in waitlist", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text("13${GetFolo.user().pkid}", style: TextStyle(fontSize: 24, color: kSecondaryLight)),
                SizedBox(height: 24),
                TextButton(
                    onPressed: () {
                      Get.back();
                    },
                    child: Text('CLOSE', style: TextStyle(fontSize: 18)))
              ]));
        });
  }
}
