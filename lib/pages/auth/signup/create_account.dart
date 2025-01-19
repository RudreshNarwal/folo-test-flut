import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/widgets/heading_subHeading.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:intl/intl.dart';

import '../../../config/keys.dart';
import '../../../layout/device.dart';
import '../../../models/user.dart';
import '../../../reactive/blocs/user/user_bloc.dart';
import '../../../utilities/get_folo.dart';
import '../../../widgets/folo_button.dart';

class CreateAccount extends StatefulWidget {
  const CreateAccount({super.key, this.pageController});

  final PageController? pageController;

  @override
  State<CreateAccount> createState() => _CreateAccountState();
}

class _CreateAccountState extends State<CreateAccount> {
  final _createAccountFormKey = GlobalKey<FormBuilderState>(debugLabel: 'Create account form');
  User? _user;

  @override
  void initState() {
    try {
      _user = GetFolo.user();
    } catch (e) {
      print('user Details doesn\'t exist');
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: _body(),
            bottomNavigationBar: BlocConsumer<UserBloc, UserState>(
                listener: (context, state) {
                  if (state is UserRegisteredState) {
                    _user = GetFolo.user();
                    widget.pageController?.nextPage(duration: const Duration(milliseconds: 200), curve: Curves.easeIn);
                  }
                  if (state is UserUpdatedState) {
                    widget.pageController?.nextPage(duration: const Duration(milliseconds: 200), curve: Curves.easeIn);
                  }
                  if (state is UpdatingUserErrorState) {
                    GetFolo.snackBar(context, content: state.message);
                  }
                },
                builder: (context, state) => Container(
                    padding: EdgeInsets.all(Device.margin(context)),
                    width: double.infinity,
                    child: FilledButton(
                        onPressed: () {
                          if ((state is! UpdatingUserState || state is! RegisteringUserState) && _createAccountFormKey.currentState!.saveAndValidate()) {
                            final data = {
                              ..._createAccountFormKey.currentState!.value,
                            };
                            if (_user != null) {
                              BlocProvider.of<UserBloc>(context).add(UpdateUserEvent(data: data));
                            } else {
                              BlocProvider.of<UserBloc>(context).add(RegisterUserEvent(data: data));
                            }
                          }
                        },
                        child: state is UpdatingUserState || state is RegisteringUserState
                            ? FoloLoader()
                            : const Text('Next'))))));
  }

  Widget _body() => SingleChildScrollView(
      padding: EdgeInsets.all(Device.margin(context)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: Device.margin(context)),
        HeadingSubHeading(heading: 'Create account', subHeading: 'Moving toward to boost wallet'),
        SizedBox(height: 38),
        FormBuilder(
            key: _createAccountFormKey,
            initialValue: {
              if (_user != null) ...{
                Keys.firstName: GetFolo.user().firstName,
                Keys.middleName: GetFolo.user().middleName,
                Keys.lastName: GetFolo.user().lastName,
                Keys.dob: GetFolo.user().dob,
                Keys.nationId: GetFolo.user().nationId,
                Keys.email: GetFolo.user().email,
              }
            },
            child: Column(children: [
              FormBuilderTextField(
                  name: Keys.firstName,
                  decoration: InputDecoration(labelText: 'First Name'),
                  keyboardType: TextInputType.name,
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
              // FormBuilderTextField(name: Keys.middleName, decoration: InputDecoration(labelText: 'Middle Name'), keyboardType: TextInputType.name),
              // SizedBox(height: 16),
              FormBuilderTextField(
                  name: Keys.lastName,
                  decoration: InputDecoration(labelText: 'Last Name'),
                  keyboardType: TextInputType.name,
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
              FormBuilderDateTimePicker(
                  name: Keys.dob,
                  inputType: InputType.date,
                  format: DateFormat('yyyy-MM-dd'),
                  decoration:
                      InputDecoration(labelText: 'Date of Birth', hintText: 'yyyy-MM-dd', suffixIcon: const Icon(Icons.calendar_month, color: Colors.grey)),
                  valueTransformer: (value) {
                    if (value is DateTime) {
                      return DateFormat('yyyy-MM-dd').format(value);
                    }
                    return value;
                  }),
              // FormBuilderDateTimePicker(
              //     name: Keys.dob,
              //     inputType: InputType.date,
              //     format: DateFormat('yyyy-MM-dd'),
              //     decoration:
              //         InputDecoration(labelText: 'Date of Birth', hintText: 'yyyy-MM-dd', suffixIcon: const Icon(Icons.calendar_month, color: Colors.grey))),
              SizedBox(height: 16),
              FormBuilderTextField(
                  name: Keys.nationId,
                  decoration: InputDecoration(labelText: 'National ID'),
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
              FormBuilderTextField(
                  name: Keys.email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(labelText: 'Email ID'),
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required(), FormBuilderValidators.email()]))
            ]))
      ]));
}
