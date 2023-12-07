import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/layout/device.dart';
import 'package:get/get.dart';

import '../../config/keys.dart';
import '../../widgets/custom_otp_field.dart';
import '../../widgets/platform_impl/folo_button.dart';

class VerifyPage extends StatefulWidget {
  const VerifyPage({super.key});

  @override
  State<VerifyPage> createState() => _VerifyPageState();
}

class _VerifyPageState extends State<VerifyPage> {
  GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();
  final _otpController = TextEditingController();
  Timer? _timer;
  late int _start;

  @override
  void initState() {
    _start = 60;
    _startTimer();
    super.initState();
  }

  void _startTimer() {
    _start = 60;
    const oneSec = Duration(seconds: 1);
    _timer = Timer.periodic(oneSec, (timer) {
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
  void dispose() {
    if (_timer != null) {
      _timer!.cancel();
    }
    _timer?.cancel();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(leading: BackButton()),
            body: SingleChildScrollView(
                padding: EdgeInsets.all(Device.margin(context)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(height: Device.margin(context)),
                  Text('Verification code',
                      style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xff0F172A))),
                  Text('A verification code has been send to ***521',
                      style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 12, color: Color(0xff94A3B8))),
                  SizedBox(height: 48),
                  FormBuilder(
                      key: _formKey,
                      child: CustomOtpField(
                        name: Keys.otp,
                        fbKey: _formKey,
                        length: 4,
                        textEditingController: _otpController,
                        onSubmitted: () {},
                      )),
                  SizedBox(height: 24),
                  Center(
                      child: TextButton(
                          onPressed: _start > 0
                              ? null
                              : () {
                                  _startTimer();
                                },
                          child: Text(_start > 0 ? 'Resend in $_start secs '.toUpperCase() : 'Resend OTP'.toUpperCase())))
                ])),
            bottomNavigationBar: Container(
                padding: EdgeInsets.all(Device.margin(context)),
                width: double.infinity,
                child: FoloButton(
                    onPressed: () {
                      Get.toNamed(AppRouter.signUpPageRoute);
                    },
                    child: Text('Submit')))));
  }
}
