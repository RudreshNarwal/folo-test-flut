import 'package:flutter/material.dart';
import 'package:folomoney/app_router.dart';
import 'package:folomoney/config/colors.dart';
import 'package:folomoney/utilities/preferences.dart';
import 'package:get/get.dart';
import 'package:page_view_dot_indicator/page_view_dot_indicator.dart';

import '../../config/images.dart';
import '../../config/keys.dart';
import '../../layout/device.dart';

class IntroPageArguments {
  IntroPageArguments(
      {required this.image, required this.title, required this.description});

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
        title: 'Digital Banking\nPersonalized Services',
        description: 'Send and Receive money from anywhere, anytime'),
    IntroPageArguments(
        image: Images.intro2,
        title: 'Genuine score\nImprovement tips',
        description:
            'We offer more than just Credit Scores.\nKnow your worth and Conquer your financial goals'),
    IntroPageArguments(
        image: Images.intro3,
        title: 'Always\nStay Protected',
        description:
            '100% Safe & Secure\nThe easiest way to save more and borrow for less everyday all in one app')
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
        child: Scaffold(
            body: Container(
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: kFoloBlueGradient)),
              child: PageView(
                  controller: _pageController,
                  onPageChanged: (int index) {
                    setState(() {
                      _currentPage = index;
                    });
                  },
                  children: [
                    _page(introData: _introPages[0], showDtb: true),
                    _page(introData: _introPages[1]),
                    _page(introData: _introPages[2])
                  ]),
            ),
            bottomNavigationBar: Padding(
                padding: EdgeInsets.fromLTRB(24, 16, 24, 24),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildIndicator,
                      FilledButton(
                          style: FilledButton.styleFrom(
                            backgroundColor: kSecondaryLight,
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.grey,
                            disabledForegroundColor: Colors.black,
                            // other arguments
                          ),
                          onPressed: () async {
                            if (_currentPage == 2) {
                              await Preferences.setBool(
                                  Keys.introCompleted, true);
                              Get.toNamed(AppRouter.signInPageRoute);
                            } else {
                              _pageController.nextPage(
                                  duration: Duration(milliseconds: 400),
                                  curve: Curves.easeOutCubic);
                            }
                          },
                          child: Text(_currentPage == 2 ? 'Sign In' : 'Next'))
                    ]))));
  }

  Widget _page({required IntroPageArguments introData, bool showDtb = false}) =>
      Column(children: [
        Container(
            padding: EdgeInsets.all(Device.margin(context)),
            width: double.infinity,
            color: Color(0xffF8FAFC),
            child: Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                Image.asset(showDtb ? Images.dtb : Images.tu,
                    height: 55, width: 110)
              ]),
              SizedBox(height: Device.margin(context)),
              Padding(
                  padding: EdgeInsets.all(Device.margin(context)),
                  child: Image.asset(introData.image, height: 264)),
              SizedBox(height: Device.margin(context) * 2),
            ])),
        Padding(
          padding: EdgeInsets.fromLTRB(24, 40, 48, 48),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(introData.title,
                style: TextStyle(
                    height: 1.45,
                    fontWeight: FontWeight.bold,
                    fontSize: 22,
                    color: Color(0xff0F172A))),
            Text(introData.description,
                style: TextStyle(
                    height: 1.83,
                    fontWeight: FontWeight.normal,
                    fontSize: 12,
                    color: Color(0xff94A3B8)))
          ]),
        )
      ]);

  Widget get _buildIndicator => SizedBox(
        width: Device.grid(context),
        child: PageViewDotIndicator(
          currentItem: _currentPage,
          count: _introPages.length,
          unselectedColor: Color(0xffF6F4F6),
          selectedColor: kSecondaryLight,
          size: const Size(28, 8),
          unselectedSize: const Size(12, 6),
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: EdgeInsets.zero,
          alignment: Alignment.centerLeft,
          fadeEdges: false,
          boxShape: BoxShape.rectangle,
          borderRadius: BorderRadius.circular(4),
        ),
      );
}
