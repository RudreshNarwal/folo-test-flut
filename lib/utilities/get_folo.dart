import 'dart:convert';

import 'package:flutter/material.dart';

import '../config/keys.dart';
import '../models/user.dart';
import 'preferences.dart';

class GetFolo {
  GetFolo._();

  static User user() {
    final userData = Preferences.getString(Keys.user);
    return User.fromJson(jsonDecode(userData));
  }

  static void snackBar(BuildContext context, {required String content}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(content), behavior: SnackBarBehavior.floating, showCloseIcon: true));
  }
}
