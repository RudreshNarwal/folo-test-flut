import 'dart:convert';

import 'package:flutter/material.dart';

import '../config/keys.dart';
import '../models/user.dart';
import '../models/wallet_response.dart';
import 'preferences.dart';

class GetFolo {
  GetFolo._();

  static User user() {
    try {
      final userJson = jsonDecode(Preferences.getString(Keys.user));
      return User.fromJson(userJson);
    } on Exception {
      // if user is not found in storage, kill the current session
      // print('User not in storage');
      throw Exception('Bad user state found in app.');
    }
  }

  static WalletResponse wallet() {
    try {
      final walletJson = jsonDecode(Preferences.getString(Keys.wallet));
      return WalletResponse.fromJson(walletJson);
    } on Exception {
      // if user is not found in storage, kill the current session
      // print('User not in storage');
      throw Exception('Bad user state found in app.');
    }
  }

  static void snackBar(BuildContext context, {required String content}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(content), behavior: SnackBarBehavior.floating, showCloseIcon: true));
  }

  static void errorSnackBar(BuildContext context, {required String content}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(
          children: [Icon(Icons.error_outline, color: Colors.white), SizedBox(width: 8), Expanded(child: Text(content))],
        ),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
        showCloseIcon: true));
  }

  static void successSnackBar(BuildContext context, {required String content}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(
          children: [Icon(Icons.check_circle_outline, color: Colors.white), SizedBox(width: 8), Expanded(child: Text(content))],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        showCloseIcon: true));
  }

  static void loadingSnackBar(BuildContext context, {required String content}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 16),
            Expanded(child: Text(content))
          ],
        ),
        duration: const Duration(seconds: 30),
        backgroundColor: Colors.blue.shade700,
        behavior: SnackBarBehavior.floating,
        showCloseIcon: false));
  }

  static void dismissSnackBar(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }
}
