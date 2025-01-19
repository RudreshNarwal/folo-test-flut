import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/keys.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/reactive/blocs/auth/auth_bloc.dart';
import 'package:folomoney/utilities/helper.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';

import '../../widgets/folo_button.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            body: SingleChildScrollView(
                padding: EdgeInsets.all(Device.margin(context)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(height: Device.grid(context)),
                  Text('Enter Phone Number', style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xff0F172A))),
                  Text('You will receive an OTP on this number',
                      style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 12, color: Color(0xff94A3B8))),
                  SizedBox(height: 48),
                  FormBuilder(
                      key: _formKey,
                      child: FormBuilderTextField(
                          name: Keys.mobile,
                          decoration:
                              InputDecoration(labelText: 'Mobile Number', prefixText: '+254 ', helperText: 'Phone linked with M-Pesa or any other wallet'),
                          keyboardType: TextInputType.phone,
                          validator: FormBuilderValidators.compose([FormBuilderValidators.required(), FormBuilderValidators.numeric()])))
                ])),
            bottomNavigationBar: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Padding(
                  padding: EdgeInsets.only(left: Device.margin(context)*1.1),
                  child: RichText(
                      text: TextSpan(children: [
                    TextSpan(text: ' By continuing, you agree to our '),
                    TextSpan(
                        text: 'Terms & Conditions.',
                        style: TextStyle(
                          decoration: TextDecoration.underline,
                          color: Colors.blue,
                        ),
                        recognizer: TapGestureRecognizer()
                          ..onTap = () async {
                            Helper.openUrl(url: 'https://folomoney.com/privacy-policy.html');
                          })
                  ], style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 12, color: Color(0xff94A3B8))))),
              Container(
                  padding: EdgeInsets.symmetric(horizontal: Device.margin(context), vertical: Device.margin(context)*0.5),
                  width: double.infinity,
                  child: BlocConsumer<AuthBloc, AuthState>(
                      listener: (context, state) {
                        if (state is OtpSentState) {
                          Get.toNamed(AppRouter.verifyPageRoute);
                        }
                      },
                      builder: (context, state) => FilledButton(
                          onPressed: () {
                            if (_formKey.currentState!.saveAndValidate() && state is! SendingOtpState) {
                              BlocProvider.of<AuthBloc>(context).add(SendOtpEvent(mobile: _formKey.currentState!.value[Keys.mobile]));
                            }
                          },
                          child: state is SendingOtpState ? FoloLoader() : Text('Continue'))))
            ])));
  }
}
