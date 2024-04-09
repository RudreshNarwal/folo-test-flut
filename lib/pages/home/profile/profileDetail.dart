import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/utilities/get_tejas.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:intl/intl.dart';

import '../../../config/keys.dart';

class ProfileDetail extends StatefulWidget {
  const ProfileDetail({super.key});

  @override
  State<ProfileDetail> createState() => _ProfileDetailState();
}

class _ProfileDetailState extends State<ProfileDetail> {
  GlobalKey<FormBuilderState> _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            appBar: AppBar(leading: BackButton()),
            body: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Personal Information',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, height: 1.83, color: Color(0xff0F172A))),
                  SizedBox(height: 32),
                  FormBuilder(
                      key: _formKey,
                      initialValue: {
                        Keys.firstName: GetFolo.user().firstName,
                        // Keys.middleName: GetFolo.user().middleName,
                        Keys.lastName: GetFolo.user().lastName,
                        Keys.dob: GetFolo.user().dob,
                        Keys.nationId: GetFolo.user().nationId,
                        Keys.email: GetFolo.user().email,
                        Keys.mobile: GetFolo.user().mobile
                      },
                      child: Column(children: [
                        FormBuilderTextField(
                            readOnly: true,
                            name: Keys.firstName,
                            decoration: InputDecoration(labelText: 'First Name*'),
                            keyboardType: TextInputType.name,
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
                        // SizedBox(height: 32),
                        // FormBuilderTextField(
                        //     readOnly: true,
                        //     name: Keys.middleName,
                        //     decoration: InputDecoration(labelText: 'Middle Name'),
                        //     keyboardType: TextInputType.name,
                        //     validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
                        SizedBox(height: 32),
                        FormBuilderTextField(
                            readOnly: true,
                            name: Keys.lastName,
                            decoration: InputDecoration(labelText: 'Last Name*'),
                            keyboardType: TextInputType.name,
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
                        SizedBox(height: 32),
                        FormBuilderDateTimePicker(
                            name: Keys.dob,
                            inputType: InputType.date,
                            format: DateFormat(Keys.ddMMyyyy),
                            decoration: InputDecoration(
                                labelText: 'Date of Birth*',
                                hintText: Keys.ddMMyyyy,
                                suffixIcon: const Icon(Icons.calendar_month, color: Colors.grey))),
                        SizedBox(height: 32),
                        FormBuilderTextField(
                            readOnly: true,
                            name: Keys.nationId,
                            decoration: InputDecoration(labelText: 'National Id*'),
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
                        SizedBox(height: 32),
                        FormBuilderTextField(
                            readOnly: true,
                            name: Keys.email,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(labelText: 'Email ID*'),
                            validator:
                                FormBuilderValidators.compose([FormBuilderValidators.required(), FormBuilderValidators.email()])),
                        SizedBox(height: 32),
                        FormBuilderTextField(
                          readOnly: true,
                            name: Keys.mobile,
                            decoration: InputDecoration(
                              labelText: 'Mobile Number*',
                              prefixText: '+254 ',
                            ),
                            keyboardType: TextInputType.phone,
                            validator:
                            FormBuilderValidators.compose([FormBuilderValidators.required(), FormBuilderValidators.numeric()]))
                      ]))
                ]))));
  }
}
