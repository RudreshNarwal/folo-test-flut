import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/utilities/preferences.dart';
import 'package:get/get.dart';
import 'package:page_view_dot_indicator/page_view_dot_indicator.dart';

import '../../config/images.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';

class IntroPageArguments {
  IntroPageArguments({required this.image, required this.title, required this.description});

  final String image;
  final String title;
  final String description;
}

class IntroPage extends StatefulWidget {
  const IntroPage({super.key});

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  final PageController _pageController = PageController();
  late int _currentPage;

  @override
  void initState() {
    _currentPage = 0;
    super.initState();
  }

  final _introPages = [
    IntroPageArguments(
        image: Images.intro1,
        title: 'FoloMoney\nYour Money, Your Way',
        description: 'Send money for free, access credit instantly, and manage your bills with ease.'),
    IntroPageArguments(
        image: Images.intro2, title: 'Say Goodbye\nto Transfer Fees!', description: 'Send and receive money instantly with zero transaction charges'),
    IntroPageArguments(
        image: Images.intro3,
        title: 'Quick Boost for\nYour Needs',
        description: 'Access a flexible credit line or get your salary early, right from your phone')
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            body: Container(
      decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: kFoloBlueGradient)),
      child: Column(
        children: [
          _image(introData: _introPages[_currentPage]),
          Spacer(),
          Container(
              margin: EdgeInsets.all(Device.margin(context)),
              padding: EdgeInsets.all(Device.margin(context)),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(30)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
                  SizedBox(
                    height: 140,
                    child: PageView(
                    controller: _pageController,
                    onPageChanged: (int index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    children: [_infoText(introData: _introPages[0], showDtb: true), _infoText(introData: _introPages[1]), _infoText(introData: _introPages[2])]),
                  ),
                Padding(padding: EdgeInsets.symmetric(vertical: Device.margin(context) * 2), child: _buildIndicator),
                FilledButton(
                    onPressed: () async {
                      if (_currentPage == 2) {
                        _skip();
                      } else {
                        _pageController.nextPage(duration: Duration(milliseconds: 400), curve: Curves.easeOutCubic);
                      }
                    },
                    child: Text(_currentPage == 2 ? 'Sign In' : 'Next')),
                SizedBox(height: Device.margin(context))
              ])),
          SizedBox(height: Device.grid(context) * 0.8)
        ],
      ),
    )));
  }

  Widget _image({required IntroPageArguments introData, bool showDtb = false}) => Column(children: [
        Column(children: [
          Padding(
              padding: EdgeInsets.all(Device.margin(context)),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                if (showDtb) Image.asset(Images.dtb, height: 30) else SizedBox(),
                Spacer(),
                  TextButton(
                      onPressed: () {
                        if (_currentPage != 2) {
                          _skip();
                        }
                      },
                      child: Text(_currentPage != 2 ? 'Skip': '', style: TextStyle(color: Colors.white)))
              ])),
          Padding(padding: EdgeInsets.all(Device.margin(context)), child: Image.asset(introData.image, height: 264)),
        ]),
      ]);

  Widget _infoText({required IntroPageArguments introData, bool showDtb = true}) => Column(children: [
        SizedBox(
            width: double.infinity,
            child: Text(introData.title,
                style: TextStyle(height: 1.45, fontWeight: FontWeight.bold, fontSize: 24, color: kSecondaryLight), textAlign: TextAlign.center)),
        SizedBox(height: Device.margin(context)),
        Text(introData.description, style: TextStyle(fontWeight: FontWeight.normal, fontSize: 14, color: kSecondaryLight), textAlign: TextAlign.center),
      ]);

  Widget get _buildIndicator => SizedBox(
        width: Device.grid(context),
        child: PageViewDotIndicator(
          currentItem: _currentPage,
          count: _introPages.length,
          unselectedColor: Color(0xffF6F4F6),
          selectedColor: kPrimaryLight,
          size: const Size(6, 18),
          unselectedSize: const Size(4, 14),
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: EdgeInsets.zero,
          alignment: Alignment.center,
          fadeEdges: false,
          boxShape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(4),
        ),
      );

  Future<void> _skip() async {
    await Preferences.setBool(Keys.introCompleted, true);
    Get.toNamed(AppRouter.signInPageRoute);
  }
}
