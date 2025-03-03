import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/reactive/blocs/wallet/wallet_bloc.dart';
import 'package:folomoney/widgets/heading_subHeading.dart';
import 'package:folomoney/widgets/loader.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../app_router.dart';
import '../../../config/color_schemes.g.dart';
import '../../../config/images.dart';
import '../../../config/keys.dart';
import '../../../layout/device.dart';
import '../../../models/user.dart';
import '../../../reactive/blocs/user/user_bloc.dart';
import '../../../utilities/get_folo.dart';
import '../../../utilities/preferences.dart';
import '../../../widgets/bottom_sheet.dart';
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
  late WalletBloc _walletBloc;

  @override
  void initState() {
    try {
      _user = GetFolo.user();
    } catch (e) {
      print('user Details doesn\'t exist');
    }
    _walletBloc = WalletBloc();
    super.initState();
  }

  @override
  void dispose() {
    _walletBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            resizeToAvoidBottomInset: false,
            body: _body(),
            bottomNavigationBar: BlocConsumer(
                bloc: _walletBloc,
                listener: (context, walletState) {
                  if (walletState is WalletCreatedState) {
                    _completedSheet();
                  }
                  if (walletState is CreatingWalletErrorState) {
                    _errorSheet(msg: walletState.message);
                  }
                },
                builder: (context, walletState) {
                  return BlocConsumer<UserBloc, UserState>(
                      listener: (context, state) {
                        if (state is UserRegisteredState) {
                          _user = GetFolo.user();
                          BlocProvider.of<UserBloc>(context).add(RegisterUserWithDtbEvent());
                          // widget.pageController?.nextPage(duration: const Duration(milliseconds: 200), curve: Curves.easeIn);
                        }
                        if (state is UserUpdatedState) {
                          BlocProvider.of<UserBloc>(context).add(RegisterUserWithDtbEvent());
                          // widget.pageController?.nextPage(duration: const Duration(milliseconds: 200), curve: Curves.easeIn);
                        }
                        if (state is UpdatingUserErrorState) {
                          GetFolo.snackBar(context, content: state.message);
                        }
                        if (state is RetrievingUserErrorState) {
                          GetFolo.snackBar(context, content: state.message);
                        }
                        if (state is UserRegisteredWithDtbState) {
                          _walletBloc.add(CreateWalletEvent());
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
                                if ((state is! UpdatingUserState ||
                                        state is! RegisteringUserState ||
                                        state is! RegisteringUserWithDtbState ||
                                        walletState is! CreatingWalletState) &&
                                    _createAccountFormKey.currentState!.saveAndValidate()) {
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
                              child: state is UpdatingUserState ||
                                      state is RegisteringUserState ||
                                      state is RegisteringUserWithDtbState ||
                                      walletState is CreatingWalletState
                                  ? FoloLoader()
                                  : const Text('Next'))));
                })));
  }

  Widget _body() => SingleChildScrollView(
      padding: EdgeInsets.all(Device.margin(context)),
      child: FormBuilder(
          key: _createAccountFormKey,
          initialValue: {
            if (_user != null) ...{
              Keys.firstName: GetFolo.user().firstName,
              Keys.middleName: GetFolo.user().middleName,
              Keys.lastName: GetFolo.user().lastName,
              Keys.dob: GetFolo.user().dob,
              Keys.nationId: GetFolo.user().nationId,
              Keys.email: GetFolo.user().email,
              Keys.gender: GetFolo.user().gender,
              Keys.districtOfBirth: GetFolo.user().districtOfBirth
            }
          },
          child: Column(children: [
            FormBuilderTextField(
                name: Keys.email,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(labelText: 'Email ID'),
                validator: FormBuilderValidators.compose([FormBuilderValidators.required(), FormBuilderValidators.email()])),
            SizedBox(height: 16),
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
                name: Keys.districtOfBirth,
                decoration: InputDecoration(labelText: 'District of Birth'),
                keyboardType: TextInputType.text,
                validator: FormBuilderValidators.compose([FormBuilderValidators.required()])),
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

  // Future<void> _errorSheet({required String msg}) => foloBottomSheet(context,
  //     isDismissible: true,
  //     child: Column(mainAxisSize: MainAxisSize.min, children: [
  //       Icon(Icons.error, size: 200, color: lightColorScheme.error),
  //       SizedBox(height: Device.margin(context)),
  //       Text('Error', style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xff0F172A))),
  //       Padding(
  //           padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
  //           child: Text(
  //               "$msg",
  //               style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 13, color: Color(0xff94A3B8)),
  //               textAlign: TextAlign.center)),
  //       Container(
  //           padding: EdgeInsets.all(Device.margin(context)),
  //           width: double.infinity,
  //           child: FilledButton(
  //               onPressed: () {
  //                 Get.back();
  //               },
  //               child: const Text('Retry')))
  //     ]));

  Future<void> _errorSheet({required String msg}) => foloBottomSheet(context,
      isDismissible: true,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Image.asset(Images.almostCompleted, height: 200),
        SizedBox(height: Device.margin(context)),
        Text('Unlock Full Access Soon!', style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xff0F172A))),
        Padding(
            padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
            child: Text("You're almost there! Your application is being reviewed. Your wallet will be activated in 24-48 hours",
                style: TextStyle(height: 1.83, fontWeight: FontWeight.normal, fontSize: 13, color: Color(0xff94A3B8)), textAlign: TextAlign.center)),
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
}
