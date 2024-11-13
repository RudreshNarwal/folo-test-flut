import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/images.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/models/cr_response.dart';
import 'package:folomoney/reactive/blocs/tu/tu_bloc.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:geekyants_flutter_gauges/geekyants_flutter_gauges.dart';
import 'package:get/get.dart';
import 'package:strings/strings.dart';

import '../../../config/colors.dart';
import '../../../models/user.dart';
import '../../../utilities/credit_info.dart';
import '../../../utilities/preferences.dart';
import '../../../widgets/bottom_sheet.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> with SingleTickerProviderStateMixin {
  static const _creditFactors = ['Outstanding\nLoans', 'Performing\nAccounts', 'Non-Performing\nAccounts'];

  bool hasActiveSubscription = false;
  CrResponse? res;

  Offset offset = Offset.zero;
  late AnimationController _controller;
  late Animation<double> _animation;
  User? _user;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        _user = GetFolo.user();
        if (_user?.gender == null || _user?.address == null || _user!.documents.length <= 1) {
          _completeKycSheet();
        }
      } catch (e) {
        print('user Details doesn\'t exist');
      }
    });
    BlocProvider.of<TuBloc>(context).add(GetCreditScoreEvent());
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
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
    return BlocConsumer<TuBloc, TuState>(
        listener: (context, state) {
          hasActiveSubscription = state is CreditScoreRetrievedState && state.crResponse.hasActiveSubscription;
          res = state is CreditScoreRetrievedState ? state.crResponse : null;
        },
        builder: (context, state) => Scaffold(
            appBar: PreferredSize(
                preferredSize: Size(double.infinity, 88),
                child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: Device.margin(context) * 1.5, vertical: Device.margin(context)),
                    child: Row(children: [Image.asset(hasActiveSubscription ? Images.foloPremium : Images.logo, height: 25)]))),
            body: state is GettingCreditScoreState
                ? Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          _scoreCard(),
                          _creditFactorsCard(),
                          // Card(
                          //     margin: EdgeInsets.symmetric(horizontal: 8),
                          //     elevation: 0,
                          //     child: GestureDetector(
                          //         onTap: () {
                          //           Get.toNamed(AppRouter.youngCreditPageRoute);
                          //         },
                          //         child: Image.asset(Images.clearance, width: double.infinity))),
                          Padding(
                              padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
                              child: GestureDetector(
                                  onTap: () {
                                    Get.toNamed(hasActiveSubscription ? AppRouter.creditScoreTipsPageRoute : AppRouter.youngCreditPageRoute);
                                  },
                                  child: Image.asset(Images.improveCreditScore, width: double.infinity)))
                        ]))
                  ]))));
  }

  Widget _scoreCard() {
    return Card(
        margin: EdgeInsets.symmetric(horizontal: 8),
        elevation: 0,
        color: Color(0xffF8FAFC),
        child: Padding(
            padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  RichText(
                      text: TextSpan(text: 'Dear ', style: TextStyle(fontSize: 12, height: 1.83, color: Color(0xff475569)), children: <TextSpan>[
                    TextSpan(text: camelize(_user?.firstName ?? ''), style: TextStyle(fontWeight: FontWeight.bold)),
                    TextSpan(text: ',')
                  ])),
                  Text('your credit score is', style: TextStyle(fontSize: 12, height: 1.83, color: Color(0xff475569)))
                ]),
                Image.asset(Images.tu, height: 26)
              ]),
              Row(children: [
                if (hasActiveSubscription)
                  Text(res?.gradeResponse?.grade ?? '--', style: TextStyle(fontSize: 18, height: 1.45, color: Color(0xff14142B), fontWeight: FontWeight.bold))
                else
                  Icon(Icons.lock_outline),
                Text(' | ', style: TextStyle(fontSize: 20, height: 1.45, color: Color(0xff14142B))),
                if (hasActiveSubscription)
                  Text(getCreditDetails(res!.gradeResponse?.grade ?? 'YY').slang,
                      style: TextStyle(fontSize: 12, height: 2, color: getCreditDetails(res?.gradeResponse?.grade ?? 'YY').color, fontWeight: FontWeight.bold))
                else
                  TextButton(
                      onPressed: () {
                        Get.toNamed(AppRouter.youngCreditPageRoute);
                      },
                      child: Text('Upgrade'))
              ]),
              SizedBox(height: 8),
              if (hasActiveSubscription)
                Row(children: [
                  Text('Score Range: ',
                      style: TextStyle(fontSize: 12, height: 2, color: getCreditDetails(res?.gradeResponse?.grade ?? 'YY').color, fontWeight: FontWeight.bold)),
                  Text(getCreditDetails(res?.gradeResponse?.grade ?? 'YY').range,
                      style: TextStyle(fontSize: 13, height: 1.45, color: Color(0xff14142B), fontWeight: FontWeight.bold)),
                ]),
              if (hasActiveSubscription && getCreditDetails(res?.gradeResponse?.grade ?? 'YY').score > 0) SizedBox(height: Device.margin(context)),
              if (hasActiveSubscription && getCreditDetails(res?.gradeResponse?.grade ?? 'YY').score > 0) _linearGauge(),
            ])));
  }

  Widget _linearGauge() => LinearGauge(
      gaugeOrientation: GaugeOrientation.horizontal,
      animationDuration: 600,
      enableGaugeAnimation: true,
      start: 0,
      end: 1000,
      linearGaugeBoxDecoration: const LinearGaugeBoxDecoration(
          thickness: 8,
          linearGradient: LinearGradient(colors: [
            Color(0xFF7D1416),
            Color(0xFFD6312D),
            Color(0xFFE0492F),
            Color(0xFFF75F2B),
            Color(0xFFCEC10A),
            Color(0xFCF3F257),
            Color(0xFF2778CD),
            Color(0xFF27A2CD),
            Color(0xFF1F8E3C),
            Color(0xFF138430)
          ])),
      pointers: [
        Pointer(
            value: getCreditDetails(res?.gradeResponse?.grade ?? 'YY').score.toDouble(),
            shape: PointerShape.triangle,
            height: 12,
            width: 15,
            color: Colors.black.withOpacity(0.33),
            labelStyle: const TextStyle(color: Colors.grey, fontSize: 12),
            pointerPosition: PointerPosition.top)
      ],
      extendLinearGauge: 2,
      customLabels: const [
        CustomRulerLabel(text: "0", value: 0),
        CustomRulerLabel(text: "150", value: 150),
        CustomRulerLabel(text: "300", value: 300),
        CustomRulerLabel(text: "500", value: 500),
        CustomRulerLabel(text: "700", value: 700),
        CustomRulerLabel(text: "860", value: 860),
        CustomRulerLabel(text: "999", value: 999)
      ],
      rulers: RulerStyle(
          inverseRulers: false,
          rulerPosition: RulerPosition.bottom,
          labelOffset: 2,
          rulersOffset: 2,
          primaryRulersHeight: 2,
          secondaryRulersHeight: 2,
          textStyle: TextStyle(color: Colors.grey, fontSize: 12)));

  Widget _creditFactorsCard() {
    return Padding(
        padding: EdgeInsets.only(top: 24, bottom: 12),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Personal Credit Accounts', style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xff0F172A)))),
          Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Factors that effect your credit score limits',
                  style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 11, color: Color(0xff475569)))),
          if (hasActiveSubscription)
            Column(
                children: List.generate(_creditFactors.length, (index) {
              final data = res?.tlo_response;
              final _accountsData = [
                AccountsArguments(
                    icon: Icons.credit_card,
                    subTitle: data?.tol == null ? 'Amount: --' : 'Amount: Kshs ${data?.tol.toInt()}',
                    title: 'Total Outstanding Loans',
                    trailingIcon: Icon(Icons.pending_outlined, color: Colors.yellow, size: 18)),
                AccountsArguments(
                    icon: Icons.account_balance,
                    subTitle: data?.tol == null ? 'Amount: --' : 'Amount: Kshs ${data?.totalPa.toInt()}',
                    title: 'Total Performing Accounts',
                    trailingIcon: Icon(Icons.check_circle_outlined, color: Colors.green, size: 18)),
                AccountsArguments(
                    icon: Icons.account_balance,
                    subTitle: data?.tol == null ? 'Amount: --' : 'Amount: Kshs ${data?.totalNpa.toInt()}',
                    title: 'Total Non-Performing Accounts',
                    trailingIcon: Icon(Icons.error_outline, color: Colors.red, size: 18)),
              ];
              return ListTile(
                  leading: Card(
                      elevation: 0,
                      color: Color(0xffF8FAFC),
                      child: Container(height: 45, width: 45, child: Icon(_accountsData[index].icon, color: kPrimaryLight))),
                  title: Text(_accountsData[index].title, style: TextStyle(fontSize: 12, height: 2, color: Color(0xff0F172A), fontWeight: FontWeight.bold)),
                  subtitle: Text(_accountsData[index].subTitle, style: TextStyle(fontSize: 11, height: 1.4, color: Color(0xff475569))),
                  trailing: _accountsData[index].trailingIcon);
            }))
          else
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
                                width: Device.column(context) * 2.4,
                                height: Device.column(context) * 1.9,
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Icon(Icons.lock_outline, color: Color(0xffE9AF40)),
                                  SizedBox(height: 8),
                                  Text(
                                    _creditFactors[index],
                                    style: TextStyle(fontSize: 11, color: Color(0xff0F172A), height: 1.45),
                                  )
                                ])))))),
          if (!hasActiveSubscription)
            Container(
                padding: EdgeInsets.symmetric(horizontal: 16),
                width: double.infinity,
                child: FoloElevatedButtonWithIconAndGradient(
                    onPressed: () {
                      Get.toNamed(AppRouter.youngCreditPageRoute);
                    },
                    label: Text('VIEW YOUR REPORT'),
                    icon: Icon(Icons.arrow_back_rounded, size: 18)))
        ]));
  }

  Future<void> _completeKycSheet() => foloBottomSheet(context, isDismissible: true,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Image.asset(Images.money, height: 200),
        SizedBox(height: Device.margin(context)),
        Text('Get a Quick Loan', style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xff0F172A))),
        Padding(
            padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
            child: Text(
                "Complete your KYC for instant access",
                style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 13, color: Color(0xff94A3B8)),
                textAlign: TextAlign.center)),
        Container(
            padding: EdgeInsets.all(Device.margin(context)),
            width: double.infinity,
            child: FoloButton(
                onPressed: () async {
                  Get.toNamed(AppRouter.signUpPageRoute);
                },
                child: const Text('Proceed')))
      ]));
}

class AccountsArguments {
  AccountsArguments({required this.icon, required this.subTitle, required this.title, required this.trailingIcon});

  final String title;
  final String subTitle;
  final IconData icon;
  final Widget trailingIcon;
}
