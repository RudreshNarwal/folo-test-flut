import 'package:flutter/material.dart';
import 'package:folomoney/pages/intro/intro.dart';
import 'package:folomoney/utilities/helper.dart';


class AppRouter {
  AppRouter._();

  static const landingPageRoute = '/';
  static const introPageRoute = '/intro';
  static const homePageRoute = '/home';

}

Route<dynamic> generateRoute(RouteSettings settings) {
  final uriData = Uri.parse(settings.name ?? '');
  final queryParams = uriData.queryParameters;
  switch (uriData.path) {
    case AppRouter.landingPageRoute:
      // if (!Helper.isAuthenticated()) {
      //   return generateRoute(const RouteSettings(name: AppRouter.homePageRoute));
      // }
      // return _getPageRoute(const IntroPage(), settings);
    case AppRouter.introPageRoute:
      return _getPageRoute(const IntroPage(), settings);
    default:
      return generateRoute(const RouteSettings(name: AppRouter.introPageRoute));
  }
}

PageRoute _getPageRoute(Widget child, RouteSettings settings) {
  return MaterialPageRoute(builder: (_) => child, settings: RouteSettings(name: settings.name));
}
