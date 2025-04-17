import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:folomoney/app_router.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/constants.dart';
import '../config/keys.dart';
import 'age_calculator.dart';
import 'preferences.dart';

class Helper {
  Helper._();

  static String get databaseFileName => '$kAppName.db';

  static Future<String> getDatabasePath() async {
    final databaseDirectory = await getApplicationSupportDirectory();
    return join(databaseDirectory.path, databaseFileName);
  }

  static Future<void> openUrl({required String url}) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      throw 'Could not launch $url';
    }
  }

  static String enumToString(dynamic string) {
    return string.toString().split('.').last;
  }

  static dynamic stringToEnum(String enumeration, String string) {
    return null;
  }

  // static Future<Map<String, dynamic>?> deviceInfo() async {
  //   final deviceInfo = DeviceInfoPlugin();
  //   Map<String, dynamic>? device;
  //   if (kIsWeb) {
  //     final webDeviceData = await deviceInfo.webBrowserInfo;
  //     device = {
  //       'browserName': describeEnum(webDeviceData.browserName),
  //       'appCodeName': webDeviceData.appCodeName,
  //       'appName': webDeviceData.appName,
  //       'appVersion': webDeviceData.appVersion,
  //       'deviceMemory': webDeviceData.deviceMemory,
  //       'language': webDeviceData.language,
  //       'languages': webDeviceData.languages,
  //       'platform': webDeviceData.platform,
  //       'product': webDeviceData.product,
  //       'productSub': webDeviceData.productSub,
  //       'userAgent': webDeviceData.userAgent,
  //       'vendor': webDeviceData.vendor,
  //       'vendorSub': webDeviceData.vendorSub,
  //       'hardwareConcurrency': webDeviceData.hardwareConcurrency,
  //       'maxTouchPoints': webDeviceData.maxTouchPoints,
  //     };
  //   } else if (Platform.isAndroid) {
  //     final androidDeviceInfo = await deviceInfo.androidInfo;
  //     device = {
  //       'isPhysicalDevice': androidDeviceInfo.isPhysicalDevice,
  //       'device': androidDeviceInfo.device,
  //       'androidId': androidDeviceInfo.id,
  //       'board': androidDeviceInfo.board,
  //       'bootloader': androidDeviceInfo.bootloader,
  //       'brand': androidDeviceInfo.brand,
  //       'display': androidDeviceInfo.display,
  //       'fingerprint': androidDeviceInfo.fingerprint,
  //       'hardware': androidDeviceInfo.hardware,
  //       'host': androidDeviceInfo.host,
  //       'id': androidDeviceInfo.id,
  //       'manufacturer': androidDeviceInfo.manufacturer,
  //       'model': androidDeviceInfo.model,
  //       'product': androidDeviceInfo.product,
  //       'type': androidDeviceInfo.type,
  //       'release': androidDeviceInfo.version.release,
  //       'baseOS': androidDeviceInfo.version.baseOS,
  //       'codename': androidDeviceInfo.version.codename,
  //       'incremental': androidDeviceInfo.version.incremental
  //     };
  //   } else if (Platform.isIOS) {
  //     final iosDeviceInfo = await deviceInfo.iosInfo;
  //     device = {
  //       'model': iosDeviceInfo.model,
  //       'isPhysicalDevice': iosDeviceInfo.isPhysicalDevice,
  //       'systemVersion': iosDeviceInfo.systemVersion,
  //       'systemName': iosDeviceInfo.systemName,
  //       'identifierForVendor': iosDeviceInfo.identifierForVendor,
  //       'name': iosDeviceInfo.name,
  //       'localizedModel': iosDeviceInfo.localizedModel,
  //       'version': iosDeviceInfo.utsname.version,
  //       'release': iosDeviceInfo.utsname.release,
  //       'nodename': iosDeviceInfo.utsname.nodename,
  //       'machine': iosDeviceInfo.utsname.machine,
  //       'sysname': iosDeviceInfo.utsname.sysname,
  //     };
  //   }
  //   return device;
  // }

  static String getInitials(String? userName) =>
      userName!.isNotEmpty ? userName.trim().replaceAll(RegExp(r'\s+'), ' ').split(' ').map((l) => l[0]).take(2).join().toUpperCase() : '';

  static int calculateAge({required DateTime dob}) {
    final years = AgeCalculator.age(dob, today: DateTime.now()).years;
    return years;
  }

  static String? toStr(value) {
    if (value == null) {
      return null;
    }
    return value.toString();
  }

  static double toDouble(value) {
    if (value == null) {
      return 0;
    }
    if (value.runtimeType == double) {
      return value;
    }
    if (value.runtimeType == String) {
      return double.parse(value);
    }
    return value.toDouble();
  }

  static int toInt(value) {
    if (value == null) {
      return 0;
    }
    if (value.runtimeType == String) {
      if (value.contains('.')) {
        return double.parse(value).toInt();
      }
      return int.parse(value);
    }
    if (value.runtimeType == double) {
      return value.toInt();
    }
    return value;
  }

  static String getPlatform() {
    if (kIsWeb) {
      return Keys.web;
    } else if (Platform.isAndroid) {
      return Keys.android;
    } else {
      return Keys.iOS;
    }
  }

  static String displayAmount(dynamic amount, {bool showKesSymbol = false}) {
    final _amount = double.tryParse(amount.toString());
    if (_amount == null) {
      return '';
    }
    return NumberFormat.currency(
        locale: 'en_KE',
        decimalDigits: 2,
        symbol: showKesSymbol ? 'KES ' : ''
    ).format(_amount);
  }

  static String snakeCaseToDisplay(String value) {
    return value.replaceAll('_', ' ');
  }

  static Future<void> launchWhatsapp({required String msg, required String mobile}) async {
    var whatsappAndroid = 'https://wa.me/932527263098';
    if (await canLaunchUrl(Uri.parse(whatsappAndroid))) {
      await launchUrl(Uri.parse(whatsappAndroid));
    }
  }

  static Future<void> launchEmail(String to, String subject, String body) async {
    final Uri emailLaunchUri = Uri(
      scheme: 'mailto',
      path: to,
      queryParameters: {
        'subject': subject,
        'body': body,
      },
    );
    if (await canLaunchUrl(emailLaunchUri)) {
      await launchUrl(emailLaunchUri);
    } else {
    }
  }

  static Future<void> logOut() async {
    await Preferences.clear();
    await Preferences.setBool(Keys.introCompleted, true);
    Get.offAllNamed(AppRouter.landingPageRoute);
  }

  static bool isAuthenticated() {
    return Preferences.containsKey(Keys.token) && Preferences.getString(Keys.token) != '';
  }


}

extension Iterables<E> on Iterable<E> {
  Map<K, List<E>> groupBy<K>(K Function(E) keyFunction) =>
      fold(<K, List<E>>{}, (map, element) => map..putIfAbsent(keyFunction(element), () => <E>[]).add(element));
}
