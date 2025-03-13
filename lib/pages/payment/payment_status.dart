import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/models/transaction_response_old.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/widgets/folo_button.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../layout/device.dart';
import '../../reactive/blocs/payment/payment_bloc.dart';

class PaymentStatus extends StatefulWidget {
  const PaymentStatus({super.key, required this.transactionId});

  final int transactionId;

  @override
  State<PaymentStatus> createState() => _PaymentStatusState();
}

class _PaymentStatusState extends State<PaymentStatus> {
  late Timer _timer;
  int _start = 110;
  final _paymentBloc = PaymentBloc();
  bool _isLoading = true;
  int _retryCount = 0;

  @override
  void initState() {
    startTimer();
    _paymentBloc.add(GetPaymentStatusEvent(id: widget.transactionId));
    super.initState();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get timerText {
    int minutes = _start ~/ 60;
    int seconds = _start % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  void startTimer() {
    const oneSec = Duration(seconds: 1);
    _timer = Timer.periodic(oneSec, (Timer timer) {
      if (_start == 0) {
        setState(() {
          timer.cancel();
        });
      } else {
        setState(() {
          _start--;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: () async {
          return false;
        },
        child: SafeArea(
            child: Scaffold(
                body: BlocConsumer<PaymentBloc, PaymentState>(
                    bloc: _paymentBloc,
                    listener: (context, state) async {
                      if (state is PaymentStatusReceivedState) {
                        if ((state.transaction.status == 'Initiated' || state.transaction.status == 'Pending') && _retryCount < 9) {
                          await Future.delayed(Duration(seconds: 8));
                          _paymentBloc.add(GetPaymentStatusEvent(id: widget.transactionId));
                        } else {
                          _isLoading = false;
                        }
                      }
                    },
                    builder: (context, state) {
                      if (!_isLoading && state is PaymentStatusReceivedState) {
                        return Column(children: [
                          Container(
                              width: double.infinity,
                              padding: EdgeInsets.all(20),
                              color: _getBackground(status: state.transaction.status),
                              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                SizedBox(height: 88),
                                _getIcon(status: state.transaction.status),
                                SizedBox(height: 20),
                                Text(_getHeading(status: state.transaction.status),
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, height: 1.5, color: Color(0xff0F172A))),
                                SizedBox(height: 8),
                                Text(_getSubHeading(status: state.transaction.status), style: TextStyle(fontSize: 12, height: 1.5, color: Color(0xff64748B))),
                                SizedBox(height: 30)
                              ])),
                          SizedBox(height: 40),
                          _getActionable(status: state.transaction.status, response: state.transaction)
                        ]);
                      }
                      return Column(crossAxisAlignment: CrossAxisAlignment.center, mainAxisAlignment: MainAxisAlignment.center, children: [
                        CircularProgressIndicator(),
                        SizedBox(height: Device.margin(context), width: double.infinity),
                        Text('M-Pesa Processing payment...', style: Theme.of(context).textTheme.bodyMedium),
                        SizedBox(height: Device.margin(context) * 0.7),
                        Text('Remaining Time: ' + timerText, style: Theme.of(context).textTheme.bodySmall),
                        SizedBox(height: Device.margin(context)),
                        Padding(
                            padding: EdgeInsets.all(Device.margin(context) * 1.4),
                            child: Text(
                                'Note: We have sent a notification on your number (${GetFolo.user().mobile}). Please enter your Mpesa Pin on your mobile to proceed.',
                                style: TextStyle(fontSize: 12, height: 1.5, color: Color(0xff64748B)))),
                      ]);
                    }))));
  }

  Color _getBackground({required String status}) {
    if (status == 'Failed') {
      return Color(0xffFEF6F4);
    } else if (status == 'Successful') {
      return Color(0xfff4fefa);
    } else {
      return Color(0xfffefef4);
    }
  }

  Widget _getIcon({required String status}) {
    if (status == 'Failed') {
      return Icon(Icons.error, color: Color(0xffff0d62), size: 40);
    } else if (status == 'Successful') {
      return Icon(Icons.verified_outlined, color: kPrimaryLight, size: 40);
    } else {
      return Icon(Icons.pending, color: Color(0xffFFC10D), size: 40);
    }
  }

  String _getHeading({required String status}) {
    if (status == 'Failed') {
      return 'Opps...!!\nYour transaction has failed';
    } else if (status == 'Successful') {
      return 'Payment Successful!!';
    } else {
      return 'Payment Pending!!';
    }
  }

  String _getSubHeading({required String status}) {
    if (status == 'Failed') {
      return 'No worries, if any amount has been deducted it will back to your account in 7 working days';
    } else if (status == 'Successful') {
      return 'You\'re Folo Premium Member now.';
    } else {
      return 'No worries, if any amount has been deducted we will update payment status shortly';
    }
  }

  Widget _getActionable({required String status, required TransactionResponseOld response}) {
    if (status == 'Failed') {
      return Padding(
          padding: const EdgeInsets.all(16.0),
          child: FoloButton(
              onPressed: () {
                Get.back();
              },
              child: Text('Retry Payment')));
    } else if (status == 'Successful') {
      return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Card(
                margin: EdgeInsets.zero,
                elevation: 0,
                color: Color(0xffF8FAFC),
                child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(response.type, style: TextStyle(fontSize: 14, height: 1.437, fontWeight: FontWeight.w700)),
                      SizedBox(height: 4),
                      Text('Activation date: ${DateFormat('yyyy-MM-dd – kk:mm').format(response.createdOn)}',
                          style: TextStyle(color: Colors.grey, fontSize: 11, height: 1.34)),
                      SizedBox(height: 12),
                      Row(children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Amount Paid', style: TextStyle(color: Colors.grey, fontSize: 11, height: 1.34)),
                          SizedBox(height: 4),
                          Text('${response.amount} Kes', style: TextStyle(fontSize: 12, height: 1.34))
                        ]),
                        SizedBox(width: Device.grid(context)),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Txn id', style: TextStyle(color: Colors.grey, fontSize: 11, height: 1.34)),
                          SizedBox(height: 4),
                          Text(response.pkid.toString(), style: TextStyle(fontSize: 12, height: 1.34))
                        ])
                      ])
                    ]))),
            SizedBox(height: 8),
            FoloButton(
                onPressed: () {
                  Get.offAllNamed(AppRouter.homePageRoute);
                },
                child: Text('Go to Dashboard'))
          ]));
    } else {
      return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Card(
                margin: EdgeInsets.zero,
                elevation: 0,
                color: Color(0xffF8FAFC),
                child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(response.type, style: TextStyle(fontSize: 14, height: 1.437, fontWeight: FontWeight.w700)),
                      SizedBox(height: 4),
                      Text('Activation date: To Be Fetched', style: TextStyle(color: Colors.grey, fontSize: 11, height: 1.34)),
                      SizedBox(height: 12),
                      Row(children: [
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Amount Paid', style: TextStyle(color: Colors.grey, fontSize: 11, height: 1.34)),
                          SizedBox(height: 4),
                          Text('${response.amount} Kes', style: TextStyle(fontSize: 12, height: 1.34))
                        ]),
                        SizedBox(width: Device.grid(context)),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text('Txn id', style: TextStyle(color: Colors.grey, fontSize: 11, height: 1.34)),
                          SizedBox(height: 4),
                          Text(response.pkid.toString(), style: TextStyle(fontSize: 12, height: 1.34))
                        ])
                      ])
                    ]))),
            SizedBox(height: 8),
            FoloButton(
                onPressed: () {
                  Get.offAllNamed(AppRouter.homePageRoute);
                },
                child: Text('Go to Dashboard'))
          ]));
    }
  }
}
