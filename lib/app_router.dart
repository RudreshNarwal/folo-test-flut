import 'package:flutter/material.dart';
import 'package:folomoney/pages/home.dart';
import 'package:folomoney/utilities/helper.dart';


class AppRouter {
  AppRouter._();

  static const homePageRoute = '/';

}

Route<dynamic> generateRoute(RouteSettings settings) {
  final uriData = Uri.parse(settings.name ?? '');
  final queryParams = uriData.queryParameters;
  switch (uriData.path) {
    case AppRouter.homePageRoute:
      if (!Helper.isAuthenticated()) {
        return generateRoute(const RouteSettings(name: AppRouter.homePageRoute));
      }
      return _getPageRoute(const HomePage(), settings);

    default:
      return generateRoute(const RouteSettings(name: AppRouter.homePageRoute));
  }
}

PageRoute _getPageRoute(Widget child, RouteSettings settings) {
  return MaterialPageRoute(builder: (_) => child, settings: RouteSettings(name: settings.name));
}
