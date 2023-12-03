import 'package:flutter/cupertino.dart';

import '../../config/keys.dart';
import '../../utilities/preferences.dart';

class AppProvider extends ChangeNotifier {
  int? _selectedNavigationRailIndex = 0;

  int? get selectedNavigationRailIndex => _selectedNavigationRailIndex;

  bool get isLoggedIn => Preferences.containsKey(Keys.token) && Preferences.getString(Keys.token).isNotEmpty;

  DateTime get planEndDate => DateTime.now().add(const Duration(days: 14));

  set selectedNavigationRailIndex(int? value) {
    _selectedNavigationRailIndex = value;
    notifyListeners();
  }
}
