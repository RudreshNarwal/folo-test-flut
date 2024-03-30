import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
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
                  Text('Personal Information\'s',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, height: 1.83, color: Color(0xff0F172A))),
                  SizedBox(height: 32),
                  FormBuilder(
                      key: _formKey,
                      child: Column(children: [
                        FormBuilderTextField(
                            readOnly: true,
                            initialValue: 'Kevin Mburu',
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
                            readOnly: true,
                            initialValue: 'JI776853',
                            name: 'nation_id',
                            decoration: InputDecoration(labelText: 'Nation Id'),
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
                        SizedBox(height: 32),
                        FormBuilderTextField(
                            readOnly: true,
                            initialValue: 'kevin@gmail.com',
                            name: 'email',
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(labelText: 'Email ID'),
                            validator:
                                FormBuilderValidators.compose([FormBuilderValidators.required(), FormBuilderValidators.email()])),
                        SizedBox(height: 32),
                        FormBuilderTextField(
                          readOnly: true,
                            initialValue: '78789786788',
                            name: 'mobile_number',
                            decoration: InputDecoration(
                              labelText: 'Mobile Number',
                              prefixText: '+254 ',
                            ),
                            keyboardType: TextInputType.phone,
                            validator:
                            FormBuilderValidators.compose([FormBuilderValidators.required(), FormBuilderValidators.numeric()]))
                      ]))
                ]))));
  }
}
