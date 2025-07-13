import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/config/images.dart';
import 'package:folomoney/layout/device.dart';
import 'package:folomoney/pages/auth/bridge_signup/bridge_document_upload.dart';
import 'package:folomoney/pages/auth/bridge_signup/bridge_additional_details.dart';
import 'package:folomoney/pages/auth/bridge_signup/bridge_address.dart';
import 'package:folomoney/pages/auth/bridge_signup/bridge_welcome.dart';
import 'package:folomoney/reactive/blocs/user/user_bloc.dart';
import 'package:folomoney/utilities/preferences.dart';
import 'package:folomoney/config/keys.dart';
import 'package:folomoney/reactive/blocs/master/master_bloc.dart';
import 'package:folomoney/widgets/heading_subHeading.dart';
import 'package:get/get.dart';

class BridgeSignUp extends StatefulWidget {
  const BridgeSignUp({super.key});

  @override
  State<BridgeSignUp> createState() => _BridgeSignUpState();
}

class _BridgeSignUpState extends State<BridgeSignUp> {
  late PageController _pageController;
  int _currentPageIndex = 0;
  List<Widget> _pages = [];
  Map<String, String> _headingAndSubHeading = {};
  String _countryCode = '';

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _countryCode = Preferences.getString(Keys.countryCode);
    _initializePages();
  }

  void _initializePages() {
    // Determine onboarding flow based on country
    if (_countryCode == '+1') {
      // US flow
      _headingAndSubHeading = {
        'Welcome': 'Let\'s get you set up for international transactions',
        'Social Security': 'Verify your Social Security Number',
        'Driver\'s License': 'Upload your driver\'s license',
        'Personal Details': 'Complete your profile information',
        'Address': 'Verify your residential address'
      };
      _pages = [
        BridgeWelcome(pageController: _pageController, countryCode: _countryCode),
        BridgeDocumentUpload(pageController: _pageController, documentType: 'SOCIAL_SECURITY_NUMBER'),
        BridgeDocumentUpload(pageController: _pageController, documentType: 'DRIVERS_LICENSE', hasFrontBack: true),
        BridgeAdditionalDetails(pageController: _pageController, countryCode: _countryCode),
        BridgeAddress(pageController: _pageController),
      ];
    } else if (_countryCode == '+44') {
      // UK flow
      _headingAndSubHeading = {
        'Welcome': 'Let\'s get you set up for international transactions',
        'Passport': 'Upload your passport for verification',
        'Address Proof': 'Upload proof of address document',
        'Personal Details': 'Complete your profile information',
        'Address': 'Verify your residential address'
      };
      _pages = [
        BridgeWelcome(pageController: _pageController, countryCode: _countryCode),
        BridgeDocumentUpload(pageController: _pageController, documentType: 'PASSPORT'),
        BridgeDocumentUpload(pageController: _pageController, documentType: 'BANK_STATEMENT'),
        BridgeAdditionalDetails(pageController: _pageController, countryCode: _countryCode),
        BridgeAddress(pageController: _pageController),
      ];
    } else {
      // Other countries flow
      _headingAndSubHeading = {
        'Welcome': 'Let\'s get you set up for international transactions',
        'Passport': 'Upload your passport for verification',
        'Personal Details': 'Complete your profile information',
        'Address': 'Verify your residential address'
      };
      _pages = [
        BridgeWelcome(pageController: _pageController, countryCode: _countryCode),
        BridgeDocumentUpload(pageController: _pageController, documentType: 'PASSPORT', hasFrontBack: true),
        BridgeAdditionalDetails(pageController: _pageController, countryCode: _countryCode),
        BridgeAddress(pageController: _pageController),
      ];
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPopScope,
      child: SafeArea(
        child: BlocProvider<MasterBloc>(
          create: (context) => MasterBloc()..add(FetchCountriesEvent()),
          child: BlocConsumer<UserBloc, UserState>(
            listener: (context, state) {},
            builder: (context, state) {
              return Scaffold(
                body: Column(
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 170),
                      child: Stack(
                        children: [
                          Image.asset(
                            Images.signupbg,
                            height: 155,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                          _appbarView(),
                        ],
                      ),
                    ),
                    Flexible(
                      child: _pageView(state: state),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _appbarView() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () {
                    if (_currentPageIndex == 0) {
                      Get.back();
                    } else {
                      _pageController.previousPage(
                        duration: const Duration(milliseconds: 400),
                        curve: Curves.easeInCubic,
                      );
                    }
                  },
                ),
                const SizedBox(width: 16),
                Text(
                  'Step ${_currentPageIndex + 1}/${_pages.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            PreferredSize(
              preferredSize: const Size(double.infinity, 2),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: Device.margin(context)),
                child: LinearProgressIndicator(
                  value: (_currentPageIndex + .8) / (_pages.length),
                ),
              ),
            ),
            SizedBox(height: Device.margin(context) * 2),
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: HeadingSubHeading(
                heading: _headingAndSubHeading.keys.elementAt(_currentPageIndex),
                subHeading: _headingAndSubHeading.values.elementAt(_currentPageIndex),
              ),
            ),
          ],
        ),
      ),
    );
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
      },
    );
  }

  Future<bool> _onWillPopScope() async {
    if (_currentPageIndex != 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      Get.back();
    }
    return false;
  }
} 