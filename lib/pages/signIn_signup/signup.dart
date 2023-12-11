import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/layout/device.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../config/keys.dart';
import '../../widgets/platform_impl/folo_button.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(leading: BackButton()),
            body: SingleChildScrollView(
                padding: EdgeInsets.all(Device.margin(context)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(height: Device.margin(context)),
                  Text('Create account',
                      style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xff0F172A))),
                  Text('Moving toward to boost wallet',
                      style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 12, color: Color(0xff94A3B8))),
                  SizedBox(height: 48),
                  FormBuilder(
                      key: _formKey,
                      child: Column(children: [
                        FormBuilderTextField(
                            name: 'full_name',
                            decoration: InputDecoration(labelText: 'Full Name'),
                            keyboardType: TextInputType.name,
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
                        SizedBox(height: 32),
                        FormBuilderDateTimePicker(
                            name: Keys.dob,
                            inputType: InputType.date,
                            format: DateFormat(Keys.ddMMyyyy),
                            decoration: InputDecoration(
                                labelText: 'Date of Birth',
                                hintText: Keys.ddMMyyyy,
                                suffixIcon: const Icon(Icons.calendar_month, color: Colors.grey))),
                        SizedBox(height: 32),
                        FormBuilderTextField(
                            name: 'nation_id',
                            decoration: InputDecoration(labelText: 'Nation Id'),
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
                        SizedBox(height: 32),
                        FormBuilderTextField(
                            name: 'email',
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(labelText: 'Email ID'),
                            validator:
                            FormBuilderValidators.compose([FormBuilderValidators.required(), FormBuilderValidators.email()]))
                      ]))
                ])),
            bottomNavigationBar: Container(
                padding: EdgeInsets.all(Device.margin(context)),
                width: double.infinity,
                child: FoloButton(onPressed: () {
                  Get.toNamed(AppRouter.verifyPageRoute);
                }, child: Text('Sign Up')))));
  }
}
