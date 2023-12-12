import 'package:flutter/material.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/config/images.dart';
import 'package:get/get.dart';

import '../../app_router.dart';
import '../../widgets/folo_button.dart';

class PremiumPage extends StatefulWidget {
  const PremiumPage({super.key});

  @override
  State<PremiumPage> createState() => _PremiumPageState();
}

class _PremiumPageState extends State<PremiumPage> {
  late int _selectedOption;

  @override
  void initState() {
    _selectedOption = 1;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            body: SingleChildScrollView(
                child: Column(children: [
              Stack(children: [Image.asset(Images.paymentSection, width: double.infinity), BackButton(color: Colors.white)]),
              Padding(
                  padding: EdgeInsets.symmetric(vertical: 20, horizontal: 22),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Choose Plan', style: TextStyle(fontSize: 12, color: Color(0xff0F172A), height: 1.83)),
                    _plansCard(value: 1, planTitle: '3 Months Membership', planValue: '2450 Ksh/mo'),
                    _plansCard(value: 2, planTitle: '1 Month Membership', planValue: '350 Ksh/mo', showSaveOption: false)
                  ]))
            ])),
            bottomNavigationBar: Container(
                padding: EdgeInsets.all(16),
                width: double.infinity,
                child: FoloElevatedButtonWithIconAndGradient(
                    onPressed: () {
                      Get.toNamed(AppRouter.selectPaymentPageRoute);
                    },
                    label: Text('Activate Now'),
                    icon: Icon(Icons.arrow_back_rounded, size: 18)))));
  }

  Widget _plansCard({required int value, required String planTitle, required String planValue, bool showSaveOption = false}) =>
      GestureDetector(
        onTap: () {
          setState(() {
            _selectedOption = value;
          });
        },
        child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Container(
                padding: EdgeInsets.fromLTRB(0, 16, 16, 16),
                decoration: BoxDecoration(
                    border: Border.all(color: _selectedOption == value ? Color(0xffE39B10) : Color(0xffE2E8F0)),
                    borderRadius: BorderRadius.circular(8),
                    color: _selectedOption == value ? Color(0xffFEFAF3) : Colors.transparent),
                child: Row(children: [
                  Radio(
                      value: value,
                      groupValue: _selectedOption,
                      activeColor: Color(0xffE39B10),
                      onChanged: (value) {
                        setState(() {
                          _selectedOption = value!;
                        });
                      }),
                  Flexible(
                      child: Column(children: [
                    SizedBox(width: double.infinity),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text(planTitle,
                          style: TextStyle(fontSize: 12, color: Color(0xff0F172A), height: 1.83, fontWeight: FontWeight.bold)),
                      Text(planValue,
                          style: TextStyle(fontSize: 12, color: Color(0xff0F172A), height: 1.83, fontWeight: FontWeight.bold))
                    ]),
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                      Text('All features', style: TextStyle(fontSize: 12, color: Color(0xff475569), height: 1.83)),
                      Text('SAVE 30%',
                          style: TextStyle(fontSize: 9, color: kPrimaryLight, height: 1.83, fontWeight: FontWeight.bold))
                    ])
                  ])),
                  SizedBox()
                ]))),
      );
}
