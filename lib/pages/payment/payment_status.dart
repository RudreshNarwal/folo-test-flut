import 'package:flutter/material.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:get/get.dart';

class PaymentStatus extends StatefulWidget {
  const PaymentStatus({super.key});

  @override
  State<PaymentStatus> createState() => _PaymentStatusState();
}

class _PaymentStatusState extends State<PaymentStatus> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            body: Column(children: [
      Container(
          width: double.infinity,
          padding: EdgeInsets.all(20),
          color: Color(0xffFEF6F4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(height: 88),
            Icon(Icons.error, color: Color(0xffFFC10D), size: 40),
            SizedBox(height: 20),
            Text('Opps...!!\nYour transaction has been failed',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, height: 1.5, color: Color(0xff0F172A))),
            SizedBox(height: 8),
            Text('No worries, if any amount has been deducted it will back to your account in 7 working days',
                style: TextStyle(fontSize: 12, height: 1.5, color: Color(0xff64748B))),
            SizedBox(height: 30)
          ])),
      SizedBox(height: 40),
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: FoloButton(onPressed: () {
                  Get.offAllNamed(AppRouter.homePageRoute);
                }, child: Text('Retry Payment')),
              )
    ])));
  }
}
