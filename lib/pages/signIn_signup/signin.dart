import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/layout/device.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';

import '../../widgets/platform_impl/folo_button.dart';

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
                  Text('Sign In',
                      style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xff0F172A))),
                  Text('Create an account with the new phone number',
                      style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 12, color: Color(0xff94A3B8))),
                  SizedBox(height: 48),
                  FormBuilder(
                      key: _formKey,
                      child: FormBuilderTextField(
                          name: 'mobile_number',
                          decoration: InputDecoration(
                            labelText: 'Mobile Number',
                            prefixText: '+254 ',
                          ),
                          keyboardType: TextInputType.phone,
                          validator:
                              FormBuilderValidators.compose([FormBuilderValidators.required(), FormBuilderValidators.numeric()])))
                ])),
            bottomNavigationBar: Container(
                padding: EdgeInsets.all(Device.margin(context)),
                width: double.infinity,
                child: FoloButton(
                    onPressed: () {
                      Get.toNamed(AppRouter.signUpPageRoute);
                    },
                    child: Text('Continue')))));
  }
}
