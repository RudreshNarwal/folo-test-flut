import 'package:flutter/material.dart';
import 'package:form_builder_validators/localization/l10n.dart';
import 'package:get/get.dart';

import 'app_router.dart';
import 'config/constants.dart';
import 'config/theme.dart';
import 'utilities/preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Preferences.instance;

  runApp(const FoloApp());
}

class FoloApp extends StatefulWidget {
  const FoloApp({super.key});

  @override
  State<FoloApp> createState() => FoloAppState();
}

class FoloAppState extends State<FoloApp> {
  static final navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: kAppName,
      theme: kLightTheme,
      // darkTheme: kDarkTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: AppRouter.landingPageRoute,
      navigatorKey: navigator,
      localizationsDelegates: const [FormBuilderLocalizations.delegate],
      onGenerateRoute: generateRoute,
    );
  }
}
