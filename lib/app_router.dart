import 'package:flutter/material.dart';
import 'package:folomoney/pages/home/home.dart';
import 'package:folomoney/pages/intro_and_splash/intro.dart';
import 'package:folomoney/pages/intro_and_splash/splash.dart';
import 'package:folomoney/pages/signIn_signup/signin.dart';
import 'package:folomoney/pages/signIn_signup/signup.dart';
import 'package:folomoney/pages/signIn_signup/verify.dart';


class AppRouter {
  AppRouter._();

  static const landingPageRoute = '/';
  static const splashPageRoute = '/splash';
  static const introPageRoute = '/intro';
  static const signInPageRoute = '/sign-in';
  static const signUpPageRoute = '/sign-up';
  static const verifyPageRoute = '/verify';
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
      return _getPageRoute(const SplashScreen(), settings);
    case AppRouter.introPageRoute:
      return _getPageRoute(const IntroPage(), settings);
    case AppRouter.splashPageRoute:
      return _getPageRoute(const SplashScreen(), settings);
    case AppRouter.signInPageRoute:
      return _getPageRoute(const SignIn(), settings);
    case AppRouter.signUpPageRoute:
      return _getPageRoute(const SignUp(), settings);
    case AppRouter.verifyPageRoute:
      return _getPageRoute(const VerifyPage(), settings);
    case AppRouter.homePageRoute:
      return _getPageRoute(const HomePage(), settings);
    default:
      return generateRoute(const RouteSettings(name: AppRouter.introPageRoute));
  }
}

PageRoute _getPageRoute(Widget child, RouteSettings settings) {
  return MaterialPageRoute(builder: (_) => child, settings: RouteSettings(name: settings.name));
}
