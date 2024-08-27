import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/config/lottie.dart';
import 'package:folomoney/utilities/get_tejas.dart';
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
    return ListView(padding: EdgeInsets.all(Device.margin(context)), children: [
      Stack(children: [
        Center(child: Lottie.asset(LottieLocal.instantLoan, height: 170)),
        Row(mainAxisAlignment: MainAxisAlignment.end, children: [Image.asset(Images.dtb, height: 48, width: 95)])
      ]),
      SizedBox(height: Device.margin(context) * 0.7),
      Center(
          child: RichText(
              text: TextSpan(children: [
        TextSpan(text: 'Get '),
        TextSpan(text: 'Instant Loan\n', style: TextStyle(color: kPrimaryDark)),
        TextSpan(text: 'upto Ksh'),
        TextSpan(text: ' 500,000', style: TextStyle(color: kPrimaryDark)),
      ], style: Theme.of(context).textTheme.headlineSmall))),
      SizedBox(height: Device.margin(context)),
      Divider(endIndent: 20, indent: 20),
      SizedBox(height: Device.margin(context)),
      Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
        Column(children: [
          Text(
            'Monthly Repayments upto',
          ),
          Text('60 months', style: TextStyle(fontSize: 16, color: kPrimaryLight))
        ]),
        Column(children: [Text('Foreclosure Fee'), Text('Zero', style: TextStyle(fontSize: 16, color: kPrimaryLight))])
      ]),
      SizedBox(height: Device.margin(context) * 1.5),
      Divider(endIndent: 20, indent: 20),
      SizedBox(height: Device.margin(context)),
      ...List.generate(
          _details.length,
          (index) => Card(
                  child: ListTile(
                leading: Icon(_details[index][Keys.icon] as IconData, color: kPrimaryLight),
                title: Text(_details[index][Keys.title] as String, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                subtitle: Text(_details[index][Keys.subTitle] as String, style: Theme.of(context).textTheme.bodySmall),
              ))),
      SizedBox(height: Device.column(context)),
      FoloElevatedButtonWithGradient(
          onPressed: () {
            final db = FirebaseFirestore.instance;
            final user = GetFolo.user().toJson();
            db.collection("users").add(user).then((DocumentReference doc) => _showSuccessDialog());
          },
          child: Text('Check your Personalised Offers'))
    ]);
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
