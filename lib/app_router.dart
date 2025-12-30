import 'package:flutter/material.dart';
import 'package:folomoney/config/keys.dart';
import 'package:folomoney/pages/home/dashboard/cs_tips.dart';
import 'package:folomoney/pages/home/dashboard/yuong_credit.dart';
import 'package:folomoney/pages/home/home.dart';
import 'package:folomoney/pages/home/profile/about.dart';
import 'package:folomoney/pages/home/profile/credit_builder.dart';
import 'package:folomoney/pages/home/profile/faq.dart';
import 'package:folomoney/pages/home/profile/payment_history.dart';
import 'package:folomoney/pages/home/profile/profile.dart';
import 'package:folomoney/pages/home/profile/profileDetail.dart';
import 'package:folomoney/pages/home/profile/refer.dart';
import 'package:folomoney/pages/intro_and_splash/intro.dart';
import 'package:folomoney/pages/intro_and_splash/splash.dart';
import 'package:folomoney/pages/auth/signin.dart';
import 'package:folomoney/pages/auth/signup.dart';
import 'package:folomoney/pages/auth/bridge_signup/bridge_signup.dart';
import 'package:folomoney/pages/auth/verify.dart';
import 'package:folomoney/pages/payment/bank/pay_to_bank.dart';
import 'package:folomoney/pages/payment/enter_amount.dart';
import 'package:folomoney/pages/payment/mpin.dart';
import 'package:folomoney/pages/payment/pay_via_phone/pay_via_phone.dart';
import 'package:folomoney/pages/payment/payment_history.dart';
import 'package:folomoney/pages/payment/payment_status.dart';
import 'package:folomoney/pages/payment/otp_verification.dart';
import 'package:folomoney/pages/payment/person/person_history.dart';
import 'package:folomoney/pages/payment/qr/scan_qr_page.dart';
import 'package:folomoney/pages/receiveMoney/receive_money.dart';
import 'package:folomoney/utilities/preferences.dart';
import 'package:folomoney/widgets/no_internet.dart';
import 'package:get/get.dart';

import 'pages/add_money/add_money.dart';
import 'pages/add_money/add_money_status.dart';
import 'pages/add_money/top_up_history.dart';
import 'pages/home/loan/loan.dart';
import 'utilities/helper.dart';

class AppRouter {
  AppRouter._();

  static const landingPageRoute = '/';
  static const splashPageRoute = '/splash';
  static const introPageRoute = '/intro';
  static const signInPageRoute = '/sign-in';
  static const signUpPageRoute = '/sign-up';
  static const bridgeSignUpPageRoute = '/bridge-sign-up';
  static const verifyPageRoute = '/verify';
  static const homePageRoute = '/home';
  static const premiumPageRoute = '/premium';
  static const selectPaymentPageRoute = '/select-payment-method';
  static const paymentStatusPageRoute = '/payment-status';
  static const creditBuilderPageRoute = '/credit-builder';
  static const paymentHistoryPageRoute = '/profile-payment-history';
  static const referPageRoute = '/refer';
  static const faqPageRoute = '/faq';
  static const aboutPageRoute = '/about-us';
  static const profileDetailPageRoute = '/profile-detail';
  static const creditScoreTipsPageRoute = '/credit-score-tips';
  static const noInternetPageRoute = '/no-internet';
  static const youngCreditPageRoute = '/young-credit';
  static const profilePageRoute = '/profile';
  static const receiveMoneyPageRoute = '/receive-money';
  static const addMoneyPageRoute = '/add-money';
  static const addMoneyStatusPageRoute = '/add-money/status';
  static const addMoneyHistoryPageRoute = '/add-money/history';
  static const loanPageRoute = '/loan';
  static const scanQrPageRoute = '/scan-qr';
  static const enterAmountPageRoute = '/enter-amount';
  static const mpinPageRoute = '/enter-mpin';
  static const otpVerificationPageRoute = '/otp-verification';
  static const payViaPhoneRoute = '/pay-via-phone';
  static const payToBankRoute = '/pay-to-bank';
  static const paymentHistoryRoute = '/payment-history';
  static const personHistoryRoute = '/person-history';
  static const globalPaymentsPageRoute = '/global-payments';

  static String getSignupRoute() {
    final countryCode = Preferences.getString(Keys.countryCode);
    if (countryCode == '+254') {
      return signUpPageRoute; // Kenya - regular signup
    } else {
      return bridgeSignUpPageRoute; // International - bridge signup
    }
  }

  static void navigateToSignup() {
    Get.toNamed(getSignupRoute());
  }
}

Route<dynamic> generateRoute(RouteSettings settings) {
  final uriData = Uri.parse(settings.name ?? '');
  final queryParams = uriData.queryParameters;
  switch (uriData.path) {
    case AppRouter.landingPageRoute:
      if (Helper.isAuthenticated()) {
        if (Preferences.getBool(Keys.isRegistered) ?? false) {
          return generateRoute(
              const RouteSettings(name: AppRouter.homePageRoute));
        }
        // Country-based routing for signup
        return generateRoute(RouteSettings(name: AppRouter.getSignupRoute()));
      }
      if (Preferences.getBool(Keys.introCompleted) ?? false) {
        return generateRoute(
            const RouteSettings(name: AppRouter.signInPageRoute));
      }
      return _getPageRoute(const IntroPage(), settings);
    case AppRouter.introPageRoute:
      return _getPageRoute(const IntroPage(), settings);
    case AppRouter.splashPageRoute:
      return _getPageRoute(const SplashScreen(), settings);
    case AppRouter.signInPageRoute:
      return _getPageRoute(const SignIn(), settings);
    case AppRouter.signUpPageRoute:
      return _getPageRoute(const SignUp(), settings);
    case AppRouter.bridgeSignUpPageRoute:
      return _getPageRoute(const BridgeSignUp(), settings);
    case AppRouter.verifyPageRoute:
      return _getPageRoute(const VerifyPage(), settings);
    case AppRouter.homePageRoute:
      return _getPageRoute(const HomePage(), settings);
    case AppRouter.creditBuilderPageRoute:
      return _getPageRoute(const CreditBuilderPage(), settings);
    case AppRouter.paymentHistoryPageRoute:
      return _getPageRoute(const ProfilePaymentHistory(), settings);
    case AppRouter.referPageRoute:
      return _getPageRoute(const Refer(), settings);
    case AppRouter.faqPageRoute:
      return _getPageRoute(const Faq(), settings);
    case AppRouter.aboutPageRoute:
      return _getPageRoute(const AboutPage(), settings);
    case AppRouter.noInternetPageRoute:
      return _getPageRoute(const NoInternetScreen(), settings);
    case AppRouter.creditScoreTipsPageRoute:
      return _getPageRoute(const CsTips(), settings);
    case AppRouter.profileDetailPageRoute:
      return _getPageRoute(const ProfileDetail(), settings);
    case AppRouter.youngCreditPageRoute:
      return _getPageRoute(const YoungCredit(), settings);
    case AppRouter.profilePageRoute:
      return _getPageRoute(const ProfilePage(), settings);
    case AppRouter.receiveMoneyPageRoute:
      return _getPageRoute(ReceiveMoneyPage(), settings);
    case AppRouter.addMoneyPageRoute:
      return _getPageRoute(AddMoneyPage(), settings);
    case AppRouter.addMoneyStatusPageRoute:
      final paymentId = queryParams[Keys.paymentId];
      final walletId = queryParams[Keys.walletId];
      return _getPageRoute(
          AddMoneyStatusPage(
              paymentId: Helper.toInt(paymentId),
              walletId: Helper.toInt(walletId)),
          settings);
    case AppRouter.paymentStatusPageRoute:
      final transactionId = queryParams[Keys.transaction_id];
      final amount = queryParams[Keys.amount];
      final currency = queryParams[Keys.currency];
      return _getPageRoute(
        PaymentStatusPage(
          transactionId: transactionId!,
          amount: amount,
          currency: currency,
        ),
        settings,
      );
    case AppRouter.loanPageRoute:
      return _getPageRoute(Loan(), settings);
    case AppRouter.scanQrPageRoute:
      return _getPageRoute(ScanQrPage(), settings);
    case AppRouter.enterAmountPageRoute:
      final walletId = queryParams[Keys.walletId];
      final name = queryParams[Keys.name];
      final phoneNumber = queryParams[Keys.phoneNumber];
      final beneficiaryId = queryParams[Keys.beneficiaryId];
      final bankName = queryParams[Keys.bankNameParam];
      final paymentType = queryParams[Keys.paymentType];
      return _getPageRoute(
        EnterAmountPage(
          walletId: walletId != null ? Helper.toInt(walletId) : null,
          personName: name,
          phoneNumber: phoneNumber,
          beneficiaryId:
              beneficiaryId != null ? Helper.toInt(beneficiaryId) : null,
          bankName: bankName,
          paymentType: paymentType,
        ),
        settings,
      );
    case AppRouter.mpinPageRoute:
      final amount = queryParams[Keys.amount] ?? '';
      final name = queryParams[Keys.name] ?? '';
      final accountNumber = queryParams[Keys.accountNumber] ?? '';
      final recipientPhone = queryParams[Keys.recipientPhone] ?? '';
      final paymentOption = queryParams[Keys.paymentOption] ?? '';
      final description = queryParams[Keys.description] ?? '';
      final toWalletId = queryParams[Keys.toWalletId] ?? '';
      final beneficiaryId = queryParams[Keys.beneficiaryId] ?? '';
      final bankName = queryParams[Keys.bankNameParam] ?? '';
      final paymentType = queryParams[Keys.paymentType] ?? '';
      return _getPageRoute(
          MpinPage(
            amount: amount,
            recipientName: name,
            sourceAccountMasked: accountNumber,
            paymentOption: paymentOption,
            description: description,
            toWalletId: toWalletId,
            recipientPhone: recipientPhone,
            beneficiaryId: beneficiaryId,
            bankName: bankName,
            paymentType: paymentType,
          ),
          settings);
    case AppRouter.addMoneyHistoryPageRoute:
      return _getPageRoute(const TopUpHistoryPage(), settings);
    case AppRouter.payViaPhoneRoute:
      return _getPageRoute(const PayByPhonePage(), settings);
    case AppRouter.payToBankRoute:
      return _getPageRoute(const PayToBankPage(), settings);
    case AppRouter.paymentHistoryRoute:
      return _getPageRoute(const PaymentHistoryPage(), settings);
    case AppRouter.personHistoryRoute:
      final name = queryParams['personName'];
      final number = queryParams['phoneNumber'];
      return _getPageRoute(
          PersonHistoryPage(personName: name!, phoneNumber: number!), settings);
    case AppRouter.otpVerificationPageRoute:
      final intentId = queryParams[Keys.intentId]!;
      final transactionId = queryParams[Keys.transaction_id]!;
      final transferType = queryParams[Keys.transferType]!;
      final recipientName = queryParams[Keys.recipientName] ?? '';
      final amount = queryParams[Keys.amount] ?? '';
      final originalParams = queryParams[Keys.originalParams] ?? '{}';
      return _getPageRoute(
        OtpVerificationPage(
          intentId: intentId,
          transactionId: transactionId,
          transferType: transferType,
          recipientName: recipientName,
          amount: amount,
          originalParams: originalParams,
        ),
        settings,
      );
    default:
      return generateRoute(const RouteSettings(name: AppRouter.introPageRoute));
  }
}

PageRoute _getPageRoute(Widget child, RouteSettings settings) {
  return MaterialPageRoute(
      builder: (_) => child, settings: RouteSettings(name: settings.name));
}
