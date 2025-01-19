import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/widgets/bottom_sheet.dart';
import 'package:folomoney/widgets/heading_subHeading.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import '../../../app_router.dart';
import '../../../config/color_schemes.g.dart';
import '../../../config/images.dart';
import '../../../config/keys.dart';
import '../../../layout/device.dart';
import '../../../reactive/blocs/user/user_bloc.dart';
import '../../../utilities/get_folo.dart';
import '../../../utilities/preferences.dart';
import '../../../widgets/custom_fields/country_field.dart';
import '../../../widgets/folo_button.dart';

class UserAddress extends StatefulWidget {
  const UserAddress({super.key, this.pageController});

  final PageController? pageController;

  @override
  State<UserAddress> createState() => _UserAddressState();
}

class _UserAddressState extends State<UserAddress> {
  final _addressDetailsFormKey = GlobalKey<FormBuilderState>(debugLabel: 'Address Details  form');

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: _body(),
            bottomNavigationBar: BlocConsumer<UserBloc, UserState>(
                listener: (context, state) {
                  if (state is UserUpdatedState) {
                    BlocProvider.of<UserBloc>(context).add(RegisterUserWithDtbEvent());
                  }
                  if (state is UpdatingUserErrorState) {
                    GetFolo.snackBar(context, content: state.message);
                  }
                  if (state is UserRegisteredWithDtbState) {
                    _completedSheet();
                  }
                  if (state is RegisteringUserWithDtbErrorState) {
                    _errorSheet(msg: state.message);
                  }
                },
                builder: (context, state) => Container(
                    padding: EdgeInsets.all(Device.margin(context)),
                    width: double.infinity,
                    child: FilledButton(
                        onPressed: () {
                          if ((state is! UpdatingUserState || state is! RegisteringUserWithDtbState) && _addressDetailsFormKey.currentState!.saveAndValidate()) {
                            final data = {
                              'address': {..._addressDetailsFormKey.currentState!.value},
                            };
                            BlocProvider.of<UserBloc>(context).add(UpdateUserEvent(data: data));
                          }
                        },
                        child: state is UpdatingUserState || state is RegisteringUserState
                            ? FoloLoader()
                            : const Text('Next'))))));
  }

  Widget _body() => SingleChildScrollView(
      padding: EdgeInsets.all(Device.margin(context)),
      child: FormBuilder(
          key: _addressDetailsFormKey,
          initialValue: {
            Keys.addressType: GetFolo.user().address?.addressType,
            Keys.line1: GetFolo.user().address?.line1,
            Keys.line2: GetFolo.user().address?.line2,
            Keys.country: GetFolo.user().address?.country,
            Keys.city: GetFolo.user().address?.city,
            Keys.state: GetFolo.user().address?.state,
            Keys.code: GetFolo.user().address?.code,
          },
          child: Column(children: [
            Card(
                margin: EdgeInsets.zero,
                child: Padding(
                    padding: EdgeInsets.all(Device.margin(context)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Address Type', style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: lightColorScheme.onSurface)),
                      SizedBox(height: Device.margin(context) * 0.5),
                      FormBuilderChoiceChip(
                          name: Keys.addressType,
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
                            FormBuilderChipOption(value: 'PRIMARY', child: Text('Primary')),
                            FormBuilderChipOption(value: 'PHYSICAL', child: Text('Physical')),
                            FormBuilderChipOption(value: 'POSTAL', child: Text('Postal')),
                            FormBuilderChipOption(value: 'HEADQUARTERS', child: Text('Headquarters')),
                            FormBuilderChipOption(value: 'OPERATING', child: Text('Operating')),
                            FormBuilderChipOption(value: 'BRANCH', child: Text('Branch')),
                            FormBuilderChipOption(value: 'REGISTERED', child: Text('Registered')),
                          ])
                    ]))),
            SizedBox(height: 16),
            FormBuilderTextField(
                name: Keys.line1,
                decoration: InputDecoration(labelText: 'Address Line 1'),
                keyboardType: TextInputType.name,
                validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
            SizedBox(height: 16),
            FormBuilderTextField(name: Keys.line2, decoration: InputDecoration(labelText: 'Address Line 2'), keyboardType: TextInputType.name),
            SizedBox(height: 16),
            CountryField(
                fbKey: _addressDetailsFormKey,
                name: Keys.country,
                labelText: 'Country',
                validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
            SizedBox(height: 16),
            FormBuilderTextField(
                name: Keys.state,
                decoration: InputDecoration(labelText: 'State'),
                keyboardType: TextInputType.name,
                validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
            SizedBox(height: 16),
            FormBuilderTextField(
                name: Keys.city,
                decoration: InputDecoration(labelText: 'City'),
                keyboardType: TextInputType.name,
                validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
            SizedBox(height: 16),
            FormBuilderTextField(
                name: Keys.code,
                decoration: InputDecoration(labelText: 'Code'),
                keyboardType: TextInputType.numberWithOptions(),
                validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
            SizedBox(height: 16),
          ])));

  Future<void> _completedSheet() => foloBottomSheet(context,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Image.asset(Images.almostCompleted, height: 200),
        SizedBox(height: Device.margin(context)),
        Text('Unlock Full Access Soon!', style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xff0F172A))),
        Padding(
            padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
            child: Text(
                "You're almost there! Your application is being reviewed. Get ready to experience all the benefits of (Quick Boost and Wallet) within 15 days.",
                style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 13, color: Color(0xff94A3B8)),
                textAlign: TextAlign.center)),
        Container(
            padding: EdgeInsets.all(Device.margin(context)),
            width: double.infinity,
            child: FilledButton(
                onPressed: () async {
                  await Preferences.setBool(Keys.isRegistered, true);
                  Get.offAllNamed(AppRouter.homePageRoute);
                },
                child: const Text('Explore App')))
      ]));

  Future<void> _errorSheet({required String msg}) => foloBottomSheet(context,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.error, size: 200, color: lightColorScheme.error),
        SizedBox(height: Device.margin(context)),
        Text('Error', style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xff0F172A))),
        Padding(
            padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
            child: Text(
                "$msg",
                style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 13, color: Color(0xff94A3B8)),
                textAlign: TextAlign.center)),
        Container(
            padding: EdgeInsets.all(Device.margin(context)),
            width: double.infinity,
            child: FilledButton(
                onPressed: () {
                  Get.back();
                },
                child: const Text('Retry')))
      ]));
}
