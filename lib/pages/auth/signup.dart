import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/reactive/blocs/user/user_bloc.dart';
import 'package:folomoney/utilities/preferences.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../config/keys.dart';
import '../../widgets/folo_button.dart';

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
                  Text('Create account', style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xff0F172A))),
                  Text('Moving toward to boost wallet', style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 12, color: Color(0xff94A3B8))),
                  SizedBox(height: 38),
                  FormBuilder(
                      key: _formKey,
                      child: Column(children: [
                        FormBuilderTextField(
                            name: Keys.firstName,
                            decoration: InputDecoration(labelText: 'First Name*'),
                            keyboardType: TextInputType.name,
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
                        SizedBox(height: 16),
                        // FormBuilderTextField(name: Keys.middleName, decoration: InputDecoration(labelText: 'Middle Name'), keyboardType: TextInputType.name),
                        // SizedBox(height: 16),
                        FormBuilderTextField(
                            name: Keys.lastName,
                            decoration: InputDecoration(labelText: 'Last Name*'),
                            keyboardType: TextInputType.name,
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
                        SizedBox(height: 16),
                        FormBuilderDateTimePicker(
                            name: Keys.dob,
                            inputType: InputType.date,
                            format: DateFormat('yyyy-MM-dd'),
                            decoration: InputDecoration(
                                labelText: 'Date of Birth*', hintText: 'yyyy-MM-dd', suffixIcon: const Icon(Icons.calendar_month, color: Colors.grey))),
                        SizedBox(height: 16),
                        FormBuilderTextField(
                            name: Keys.nationId,
                            decoration: InputDecoration(labelText: 'National ID*'),
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
                        SizedBox(height: 16),
                        FormBuilderTextField(
                            name: Keys.email,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(labelText: 'Email ID*'),
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required(), FormBuilderValidators.email()]))
                      ]))
                ])),
            bottomNavigationBar: Container(
                padding: EdgeInsets.all(Device.margin(context)),
                width: double.infinity,
                child: BlocConsumer<UserBloc, UserState>(
                    listener: (context, state) async {
                      if (state is UserRegisteredState) {
                        await Preferences.setBool(Keys.isRegistered, true);
                        Get.offAllNamed(AppRouter.homePageRoute);
                      }
                    },
                    builder: (context, state) => FoloButton(
                        onPressed: () {
                          if (state is! RegisteringUserState && _formKey.currentState!.saveAndValidate()) {
                            final data = {..._formKey.currentState!.value, Keys.dob: DateFormat('yyyy-MM-dd').format(_formKey.currentState!.value[Keys.dob])};
                            BlocProvider.of<UserBloc>(context).add(RegisterUserEvent(data: data));
                          }
                        },
                        child: state is RegisteringUserState ? CircularProgressIndicator(color: Colors.white) : Text('Sign Up'))))));
  }
}
