import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/pages/auth/signup/additional_details.dart';
import 'package:folomoney/pages/auth/signup/create_account.dart';
import 'package:folomoney/pages/auth/signup/photo_upload.dart';
import 'package:folomoney/pages/auth/signup/upload_national_id.dart';
import 'package:folomoney/pages/auth/signup/user_address.dart';
import 'package:folomoney/reactive/blocs/user/user_bloc.dart';
import 'package:get/get.dart';

import '../../config/images.dart';
import '../../widgets/heading_subHeading.dart';

class SignUp extends StatefulWidget {
  const SignUp({super.key});

  @override
  State<SignUp> createState() => _SignUpState();
}

class _SignUpState extends State<SignUp> {
  late List<GlobalKey<FormBuilderState>> _formKey;
  PageController _pageController = PageController(initialPage: 0);
  int _currentPageIndex = 0;
  List<Widget> _pages = [];
  Map<String, String> _headingAndSubHeading = {
    'Identity Verification': 'Upload a clear photo of National Id',
    'Liveness Check': 'Take a selfie to verify your identity',
    'Account Setup': 'Confirm your email address & Verify your personal details',
    // 'Your Location': 'Where we can reach you'
  };

  @override
  void initState() {
    _pages = [
      UploadNationalId(pageController: _pageController),
      PhotoUpload(pageController: _pageController),
      CreateAccount(pageController: _pageController),
      // AdditionalDetails(pageController: _pageController),
      // UserAddress(pageController: _pageController),
    ];
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
        onWillPop: _onWillPopScope,
        child: SafeArea(
            child: BlocConsumer<UserBloc, UserState>(
                listener: (context, state) {},
                builder: (context, state) {
                  return Scaffold(
                      body: Column(children: [
                    ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: 170),
                        child: Stack(children: [Image.asset(Images.signupbg, height: 155, width: double.infinity, fit: BoxFit.cover), _appbarView()])),
                    Flexible(child: _pageView(state: state))
                  ]));
                })));
  }

  Widget _appbarView() {
    return SafeArea(
        child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    if (_currentPageIndex == 0) {
                      Get.back();
                    } else {
                      _pageController.previousPage(duration: Duration(milliseconds: 400), curve: Curves.easeInCubic);
                    }
                  },
                ),
                const SizedBox(width: 16),
                Text('Step ${_currentPageIndex + 1}/${_pages.length}', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold))
              ]),
              PreferredSize(
                  preferredSize: const Size(double.infinity, 2),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
                    child: LinearProgressIndicator(value: (_currentPageIndex + .8) / (_pages.length)),
                  )),
              SizedBox(height: Device.margin(context) * 2),
              Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: HeadingSubHeading(
                    heading: _headingAndSubHeading.keys.elementAt(_currentPageIndex), subHeading: _headingAndSubHeading.values.elementAt(_currentPageIndex)),
              )
            ])));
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
