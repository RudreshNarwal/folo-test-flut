import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/widgets/heading_subHeading.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import '../../../config/color_schemes.g.dart';
import '../../../config/keys.dart';
import '../../../layout/device.dart';
import '../../../reactive/blocs/auth/auth_bloc.dart';
import '../../../reactive/blocs/user/user_bloc.dart';
import '../../../utilities/get_folo.dart';
import '../../../widgets/custom_fields/country_field.dart';
import '../../../widgets/folo_button.dart';

class AdditionalDetails extends StatefulWidget {
  const AdditionalDetails({super.key, this.pageController});

  final PageController? pageController;

  @override
  State<AdditionalDetails> createState() => _AdditionalDetailsState();
}

class _AdditionalDetailsState extends State<AdditionalDetails> {
  final _additionalDetailsFormKey = GlobalKey<FormBuilderState>(debugLabel: 'Additional Details  form');

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: _body(),
            bottomNavigationBar: BlocConsumer<UserBloc, UserState>(
                listener: (context, state) {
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
                    child: FoloButton(
                        onPressed: () {
                          if (state is! UpdatingUserState && _additionalDetailsFormKey.currentState!.saveAndValidate()) {
                            final data = {
                              ..._additionalDetailsFormKey.currentState!.value,
                            };
                            BlocProvider.of<UserBloc>(context).add(UpdateUserEvent(data: data));
                          }
                        },
                        child: state is UpdatingUserState ? CircularProgressIndicator(color: Colors.white) : const Text('Next'))))));
  }

  Widget _body() => SingleChildScrollView(
      padding: EdgeInsets.all(Device.margin(context)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(height: Device.margin(context)),
        HeadingSubHeading(heading: 'More About You', subHeading: 'Help us get to know you better'),
        SizedBox(height: 38),
        FormBuilder(
            key: _additionalDetailsFormKey,
            initialValue: {
              Keys.gender: GetFolo.user().gender,
              Keys.maritalStatus: GetFolo.user().maritalStatus,
              Keys.country: GetFolo.user().country,
              Keys.city: GetFolo.user().city,
            },
            child: Column(children: [
              Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                      padding: EdgeInsets.all(Device.margin(context)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Gender', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: lightColorScheme.onSurface)),
                        SizedBox(height: Device.margin(context) * 0.5),
                        FormBuilderChoiceChip(
                            name: Keys.gender,
                            spacing: Device.chipSpacing(context),
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required()]),
                            runSpacing: Device.chipRunSpacing(context),
                            decoration: const InputDecoration(
                                border: OutlineInputBorder(borderSide: BorderSide.none),
                                enabledBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                errorBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                contentPadding: EdgeInsets.fromLTRB(0, 8, 8, 8)),
                            options: const [
                              FormBuilderChipOption(value: 'Male'),
                              FormBuilderChipOption(value: 'Female'),
                            ])
                      ]))),
              SizedBox(height: 16),
              Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                      padding: EdgeInsets.all(Device.margin(context)),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Marital Status', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: lightColorScheme.onSurface)),
                        SizedBox(height: Device.margin(context) * 0.5),
                        FormBuilderChoiceChip(
                            name: Keys.maritalStatus,
                            spacing: Device.chipSpacing(context),
                            validator: FormBuilderValidators.compose([FormBuilderValidators.required()]),
                            runSpacing: Device.chipRunSpacing(context),
                            decoration: const InputDecoration(
                                border: OutlineInputBorder(borderSide: BorderSide.none),
                                enabledBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                focusedBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                errorBorder: OutlineInputBorder(borderSide: BorderSide.none),
                                contentPadding: EdgeInsets.fromLTRB(0, 8, 8, 8)),
                            options: const [
                              FormBuilderChipOption(value: 'Single'),
                              FormBuilderChipOption(value: 'Married'),
                              FormBuilderChipOption(value: 'Divorced'),
                              FormBuilderChipOption(value: 'Widowed'),
                            ])
                      ]))),
              SizedBox(height: 16),
              CountryField(
                  fbKey: _additionalDetailsFormKey,
                  name: Keys.country,
                  labelText: 'Birth Country',
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
              FormBuilderTextField(
                  name: Keys.city,
                  decoration: InputDecoration(labelText: 'Birth City'),
                  keyboardType: TextInputType.name,
                  validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
              SizedBox(height: 16),
            ]))
      ]));
}
