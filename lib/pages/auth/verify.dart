import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/reactive/blocs/user/user_bloc.dart';
import 'package:folomoney/utilities/get_folo.dart';
import 'package:folomoney/utilities/preferences.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:get/get.dart';

import '../../config/keys.dart';
import '../../reactive/blocs/auth/auth_bloc.dart';
import '../../widgets/custom_otp_field.dart';
import '../../widgets/folo_button.dart';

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
        child: BlocConsumer<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserRetrievedState) {
          if (Preferences.getBool(Keys.isRegistered) ?? false) {
            Get.offAllNamed(AppRouter.homePageRoute);
          } else {
            // Check country code to determine signup flow
            final countryCode = Preferences.getString(Keys.countryCode);
            if (countryCode == '+254') {
              // Kenya - use regular signup
              Get.toNamed(AppRouter.signUpPageRoute);
            } else {
              // International - use bridge signup
              Get.toNamed(AppRouter.bridgeSignUpPageRoute);
            }
          }
        }
      },
      builder: (context, userState) => BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is OtpSentState) {
              _startTimer();
            }
            if (state is OtpVerifiedState) {
              BlocProvider.of<UserBloc>(context).add(RetrieveUserEvent());
            }
            if (state is VerifyingOtpErrorState) {
              GetFolo.snackBar(context, content: state.message);
            }
          },
          builder: (context, state) => Scaffold(
              appBar: AppBar(leading: BackButton(color: Colors.black)),
              body: SingleChildScrollView(
                  padding: EdgeInsets.all(Device.margin(context)),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    SizedBox(height: Device.margin(context)),
                    Text('Verify your number', style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xff0F172A))),
                    Text(
                        'A verification code has been send to ***${Preferences.getString(Keys.mobile).substring(Preferences.getString(Keys.mobile).length - 3)}',
                        style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 12, color: Color(0xff94A3B8))),
                    SizedBox(height: 48),
                    FormBuilder(
                        key: _formKey,
                        child: CustomOtpField(
                          name: Keys.otp,
                          fbKey: _formKey,
                          length: 6,
                          textEditingController: _otpController,
                          onSubmitted: () {},
                        )),
                    SizedBox(height: 24),
                    Center(
                        child: TextButton(
                            onPressed: _start > 0
                                ? null
                                : () {
                                    if (state is! SendingOtpState) {
                                      BlocProvider.of<AuthBloc>(context)
                                          .add(SendOtpEvent(mobile: Preferences.getString(Keys.mobile), countryCode: Preferences.getString(Keys.countryCode)));
                                    }
                                  },
                            child: Text(_start > 0 ? 'Resend in $_start secs '.toUpperCase() : 'Resend OTP'.toUpperCase())))
                  ])),
              bottomNavigationBar: Padding(
                padding: EdgeInsets.all(Device.margin(context)),
                child: Container(
                    height: 44,
                    width: double.infinity,
                    child: FilledButton(
                        onPressed: () {
                          if ((state is! VerifyingOtpState || userState is! RetrievingUserState) && _formKey.currentState!.saveAndValidate()) {
                            BlocProvider.of<AuthBloc>(context).add(VerifyOtpEvent(otp: _formKey.currentState!.value[Keys.otp]));
                          }
                        },
                        child: state is VerifyingOtpState || userState is RetrievingUserState ? FoloLoader() : Text('Verify'))),
              ))),
    ));
  }
}
