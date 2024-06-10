import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/config/images.dart';
import 'package:folomoney/config/keys.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/models/plan_response.dart';
import 'package:folomoney/reactive/blocs/payment/payment_bloc.dart';
import 'package:get/get.dart';

import '../../widgets/folo_button.dart';

class PremiumPage extends StatefulWidget {
  const PremiumPage({super.key});

  @override
  State<PremiumPage> createState() => _PremiumPageState();
}

class _PremiumPageState extends State<PremiumPage> {
  PlanResponse? _selectedPlan;
  List<PlanResponse>? _plans;
  final _paymentBloc = PaymentBloc();

  @override
  void initState() {
    _paymentBloc.add(GetPaymentPlansEvent());
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: BlocConsumer<PaymentBloc, PaymentState>(
            bloc: _paymentBloc,
            listener: (context, state) {
              if (state is PaymentPlansReceivedState) {
                _selectedPlan = state.plans.first;
                _plans = state.plans;
              }
              if (state is PaymentInitiatedState) {
                Get.toNamed(AppRouter.paymentStatusPageRoute, parameters: {Keys.transaction_id: state.id.toString()});
              }
            },
            builder: (context, state) {
              return Scaffold(
                  body: SingleChildScrollView(
                      child: Column(children: [
                    Stack(
                        children: [Image.asset(Images.paymentSection, width: double.infinity), BackButton(color: Colors.white)]),
                    if (_plans != null)
                      Padding(
                          padding: EdgeInsets.symmetric(vertical: 20, horizontal: 22),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text('Choose Plan', style: TextStyle(fontSize: 12, color: Color(0xff0F172A), height: 1.83)),
                            ...List.generate(
                                _plans!.length,
                                (index) => _plansCard(
                                    plan: _plans![index],
                                    planTitle: _plans![index].name,
                                    planValue: 'Kshs ${_plans![index].price}/-'))
                          ]))
                    else
                      Center(
                          child: Padding(
                              padding: EdgeInsets.symmetric(vertical: Device.margin(context) * 2), child: Text('Loading...')))
                  ])),
                  bottomNavigationBar: Container(
                      padding: EdgeInsets.all(16),
                      width: double.infinity,
                      child: FoloElevatedButtonWithIconAndGradient(
                          onPressed: () {
                            _paymentBloc.add(InitiatePaymentEvent(
                                data: {"amount": _selectedPlan?.price, "plan": _selectedPlan!.id, "payment_method": 1}));
                          },
                          label: state is InitiatingPaymentState ? null : Text('Pay via Mpesa Xpress'),
                          icon: Icon(Icons.arrow_back_rounded, size: 18))));
            }));
  }

  Widget _plansCard(
          {required PlanResponse plan, required String planTitle, required String planValue, bool showSaveOption = false}) =>
      GestureDetector(
        onTap: () {
          setState(() {
            _selectedPlan = plan;
          });
        },
        child: Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Container(
                padding: EdgeInsets.fromLTRB(0, 16, 16, 16),
                decoration: BoxDecoration(
                    border: Border.all(color: _selectedPlan!.id == plan.id ? Color(0xffE39B10) : Color(0xffE2E8F0)),
                    borderRadius: BorderRadius.circular(8),
                    color: _selectedPlan!.id == plan.id ? Color(0xffFEFAF3) : Colors.transparent),
                child: Row(children: [
                  Radio(
                      value: plan.id,
                      groupValue: _selectedPlan!.id,
                      activeColor: Color(0xffE39B10),
                      onChanged: (value) {
                        setState(() {
                          _selectedPlan = plan;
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
                      if (plan.durationDays != 30)
                        Text('SAVE 30%',
                            style: TextStyle(fontSize: 9, color: kPrimaryLight, height: 1.83, fontWeight: FontWeight.bold))
                    ])
                  ])),
                  SizedBox()
                ]))),
      );
}
