import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/pages/auth/signup/additional_details.dart';
import 'package:folomoney/pages/auth/signup/create_account.dart';
import 'package:folomoney/pages/auth/signup/document_upload.dart';
import 'package:folomoney/pages/auth/signup/user_address.dart';
import 'package:folomoney/reactive/blocs/user/user_bloc.dart';
import 'package:folomoney/widgets/heading_subHeading.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../config/color_schemes.g.dart';
import '../../config/keys.dart';
import '../../models/user.dart';
import '../../utilities/get_folo.dart';
import '../../utilities/helper.dart';
import '../../widgets/custom_fields/country_field.dart';
import '../../widgets/folo_button.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  late List<GlobalKey<FormBuilderState>> _formKey;
  PageController? _pageController;
  int _currentPageIndex = 0;
  List<Widget> _pages = [];
  User? _user;

  @override
  void initState() {
    _pageController = PageController(initialPage: 0);
    try {
      _user = GetFolo.user();
    } catch (e) {
      print('user Details doesn\'t exist');
    }
    _pages = [
      CreateAccount(pageController: _pageController),
      AdditionalDetails(pageController: _pageController),
      DocumentUpload(pageController: _pageController),
      UserAddress(pageController: _pageController)
    ];
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: _onWillPopScope,
        child: SafeArea(
            child: BlocConsumer<UserBloc, UserState>(listener: (context, state) {
          // if (state is UserUpdatedState) {
          //   _pageController?.nextPage(duration: const Duration(milliseconds: 600), curve: Curves.easeOut);
          //   // await Preferences.setBool(Keys.isRegistered, true);
          //   // Get.offAllNamed(AppRouter.homePageRoute);
          // }
        }, builder: (context, state) {
          return Scaffold(
              appBar: AppBar(
                  leading: BackButton(),
                  bottom: PreferredSize(
                      preferredSize: const Size(double.infinity, 2),
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
                        child: LinearProgressIndicator(value: (_currentPageIndex + .5) / (_pages.length)),
                      ))),
              body: _pageView(state: state));
        })));
  }

  Widget _pageView({required UserState state}) {
    return PageView.builder(
        controller: _pageController,
        onPageChanged: (pageIndex) {
          setState(() {
            _currentPageIndex = pageIndex;
          });
        },
        pageSnapping: false,
        allowImplicitScrolling: false,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _pages.length,
        itemBuilder: (context, pageIndex) {
          return _pages[pageIndex];
        });
  }

  Future<bool> _onWillPopScope() async {
    if (_currentPageIndex != 0) {
      _pageController?.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
    } else if (_currentPageIndex == 0) {
      Get.back();
    }
    return false;
  }
}
