import 'package:flutter/material.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/config/images.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:get/get.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with SingleTickerProviderStateMixin {
  static const _creditFactors = ['Payment History', 'Credit Utilization', 'Credit Inquiry', 'Credit Age'];

  Offset offset = Offset.zero;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _animation = Tween<double>(begin: 0, end: 400.0).animate(_controller);
    _animation.addListener(() {
      setState(() {});
    });
    _controller.forward();
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: PreferredSize(
            preferredSize: Size(double.infinity, 88),
            child: Padding(
                padding: EdgeInsets.symmetric(horizontal: Device.margin(context) * 1.5, vertical: Device.margin(context)),
                child: Row(children: [Image.asset(Images.logo, height: 25)]))),
        body: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                _scoreCard,
                _creditFactorsCard,
                Card(
                    margin: EdgeInsets.symmetric(horizontal: 8),
                    elevation: 0,
                    child: GestureDetector(
                        onTap: () {
                          Get.toNamed(AppRouter.premiumPageRoute);
                        },
                        child: Image.asset(Images.clearance, width: double.infinity)))
              ]))
        ])));
  }

  Widget get _scoreCard => Card(
      margin: EdgeInsets.symmetric(horizontal: 8),
      elevation: 0,
      color: Color(0xffF8FAFC),
      child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
          child: Column(children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                RichText(
                    text: TextSpan(
                        text: 'Dear ',
                        style: TextStyle(fontSize: 12, height: 1.83, color: Color(0xff475569)),
                        children: const <TextSpan>[
                      TextSpan(text: 'Kevin', style: TextStyle(fontWeight: FontWeight.bold)),
                      TextSpan(text: ',')
                    ])),
                Text('your credit score is', style: TextStyle(fontSize: 12, height: 1.83, color: Color(0xff475569)))
              ]),
              Image.asset(Images.tu, height: 26)
            ]),
            Row(children: [
              Text('848-900',
                  style: TextStyle(fontSize: 22, height: 1.45, color: Color(0xff14142B), fontWeight: FontWeight.bold)),
              Text(' | ', style: TextStyle(fontSize: 22, height: 1.45, color: Color(0xff14142B))),
              Text('EXCELLENT', style: TextStyle(fontSize: 12, height: 2, color: Color(0xff1B998B), fontWeight: FontWeight.bold))
            ]),
            SizedBox(height: 28),
            // Slider(
            //     value: _animation.value,
            //     max: 600,
            //     label: _animation.value.toString(),
            //     thumbColor: kSecondaryLight,
            //     activeColor: Colors.transparent,
            //     inactiveColor: Colors.transparent,
            //     onChanged: (double value) {}),
            // LinearProgressIndicator(
            //   backgroundColor: Colors.transparent,
            //   value: _animation.value / 1000,
            //   color: kPrimaryLight,
            //   semanticsLabel: 't',
            //   semanticsValue: 'r',
            // ),
            Image.asset(Images.meter)
          ])));

  Widget get _creditFactorsCard => Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Unlock Credit Factors',
                style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xff0F172A)))),
        Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Text('Factors that effect your credit score',
                style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 11, color: Color(0xff475569)))),
        SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            child: Row(
                children: List.generate(
                    _creditFactors.length,
                    (index) => Card(
                        elevation: 0,
                        color: Color(0xffFFF6E7),
                        child: Container(
                            padding: EdgeInsets.all(12),
                            width: 120,
                            height: 75,
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Icon(Icons.lock_outline, color: Color(0xffE9AF40)),
                              SizedBox(height: 8),
                              Text(
                                _creditFactors[index],
                                style: TextStyle(fontSize: 11, color: Color(0xff0F172A), height: 1.45),
                              )
                            ])))))),
        Container(
            padding: EdgeInsets.symmetric(horizontal: 16),
            width: double.infinity,
            child: FoloElevatedButtonWithIconAndGradient(
                onPressed: () {
                  Get.toNamed(AppRouter.premiumPageRoute);
                },
                label: Text('GET YOUR REPORT'),
                icon: Icon(Icons.arrow_back_rounded, size: 18)))
      ]));
}
