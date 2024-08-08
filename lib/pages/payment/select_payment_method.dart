import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/images.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:get/get.dart';

import '../../config/keys.dart';
import '../../layout/device.dart';
import '../../models/plan_response.dart';
import '../../reactive/blocs/payment/payment_bloc.dart';
import '../../utilities/get_tejas.dart';

class SelectPaymentMethod extends StatefulWidget {
  SelectPaymentMethod({super.key, required this.selectedPlan});

  final PlanResponse selectedPlan;

  @override
  State<SelectPaymentMethod> createState() => _SelectPaymentMethodState();
}

class _SelectPaymentMethodState extends State<SelectPaymentMethod> {
  late int _selectedOption;
  static final _options = ['M-Pesa Express', 'M-Pesa'];
  final _paymentBloc = PaymentBloc();

  @override
  void initState() {
    _selectedOption = 1;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: BlocConsumer<PaymentBloc, PaymentState>(
            bloc: _paymentBloc,
            listener: (context, state) {
              if (state is PaymentInitiatedState) {
                Get.toNamed(AppRouter.paymentStatusPageRoute, parameters: {Keys.transaction_id: state.id.toString()});
              }
            },
            builder: (context, state) {
              return Scaffold(
                  appBar: AppBar(leading: BackButton()),
                  body: _body,
                  bottomNavigationBar: Padding(
                    padding: const EdgeInsets.all(10),
                    child: _selectedOption == 1
                        ? FoloButton(
                            onPressed: () {
                              _paymentBloc
                                  .add(InitiatePaymentEvent(data: {"amount": widget.selectedPlan.price, "plan": widget.selectedPlan.id, "payment_method": 1}));
                            },
                            child: state is InitiatingPaymentState ? Text('Loading...') : Text('Pay Kshs ${widget.selectedPlan.price}/-'))
                        : FoloButton(
                            onPressed: () {
                              GetFolo.snackBar(context, content: 'Our team will verify your payment and update the status within 24 hrs.');
                              Get.offAllNamed(AppRouter.homePageRoute);
                            },
                            child: Text('Goto Dashboard')),
                  ));
            }));
  }

  Widget get _body => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: 20),
        Padding(
          padding: EdgeInsets.only(left: 20.0),
          child: Text('Select Payment Method', style: TextStyle(fontSize: 16, color: Color(0xff0F172A), height: 1.85, fontWeight: FontWeight.bold)),
        ),
        SizedBox(height: 32),
        ...List.generate(
            _options.length,
            (index) => Padding(
                  padding: EdgeInsets.all(Device.margin(context) * 0.5),
                  child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _selectedOption = index + 1;
                        });
                      },
                      child: Row(children: [
                        Radio(
                            value: index + 1,
                            groupValue: _selectedOption,
                            onChanged: (value) {
                              setState(() {
                                _selectedOption = value!;
                              });
                            }),
                        Text(_options.elementAt(index), style: TextStyle(fontSize: 12, height: 1.85, color: Color(0xff0F172A)))
                      ])),
                )),
        SizedBox(height: 24),
        if (_selectedOption == 2) Padding(padding: EdgeInsets.all(Device.margin(context)), child: Image.asset(Images.mpesaText))
      ]);
}
