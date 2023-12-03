import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

import 'app_router.dart';
import 'config/constants.dart';
import 'config/theme.dart';
import 'reactive/providers/app_provider.dart';
import 'utilities/preferences.dart';
import 'widgets/platform_impl/url_strategy/url_strategy.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  Preferences.instance;

  usePathUrlStrategy();
  runApp(const TejasApp());
}

class TejasApp extends StatefulWidget {
  const TejasApp({super.key});

  @override
  State<TejasApp> createState() => TejasAppState();
}

class TejasAppState extends State<TejasApp> {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
        providers: [
        ],
        child: MultiProvider(
            providers: [
            ],
            child: GetMaterialApp(
              title: kAppName,
              theme: kLightTheme,
              darkTheme: kDarkTheme,
              debugShowCheckedModeBanner: false,
              initialRoute: AppRouter.homePageRoute,
              onGenerateRoute: generateRoute,
              onUnknownRoute: generateRoute,
            )));
  }
}
