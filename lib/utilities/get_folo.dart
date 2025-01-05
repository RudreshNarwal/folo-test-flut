import 'dart:convert';

import 'package:flutter/material.dart';

import '../config/keys.dart';
import '../models/user.dart';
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

  static void snackBar(BuildContext context, {required String content}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(content), behavior: SnackBarBehavior.floating, showCloseIcon: true));
  }
}
