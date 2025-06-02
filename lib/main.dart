import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:folomoney/reactive/blocs/auth/auth_bloc.dart';
import 'package:folomoney/reactive/blocs/payment/payment_bloc.dart';
import 'package:folomoney/reactive/blocs/tu/tu_bloc.dart';
import 'package:folomoney/reactive/blocs/user/user_bloc.dart';
import 'package:folomoney/reactive/blocs/wallet/wallet_bloc.dart';
import 'package:folomoney/reactive/blocs/person/person_bloc.dart';
import 'package:folomoney/reactive/blocs/bank/bank_bloc.dart';
// import 'package:folomoney/utilities/connection_handler.dart';
import 'package:form_builder_validators/localization/l10n.dart';
import 'package:get/get.dart';
import 'package:keyboard_dismisser/keyboard_dismisser.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';

import 'app_router.dart';
import 'config/constants.dart';
import 'config/theme.dart';
import 'reactive/providers/app_provider.dart';
import 'utilities/preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await Preferences.instance;
  // initNoInternetListener(); // Initializing connectivity singleton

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
    return MultiBlocProvider(
        providers: [
          BlocProvider<AuthBloc>(create: (context) => AuthBloc()),
          BlocProvider<UserBloc>(create: (context) => UserBloc()),
          BlocProvider<TuBloc>(create: (context) => TuBloc()),
          BlocProvider<PaymentBloc>(create: (context) => PaymentBloc()),
          BlocProvider<WalletBloc>(create: (context) => WalletBloc()),
          BlocProvider<PersonBloc>(create: (context) => PersonBloc()),
          BlocProvider<BankBloc>(create: (context) => BankBloc()),
        ],
        child: MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (context) => AppProvider()),
          ],
          child: KeyboardDismisser(
              child: GetMaterialApp(
            title: kAppName,
            theme: kLightTheme,
            // darkTheme: kDarkTheme,
            debugShowCheckedModeBanner: false,
            initialRoute: AppRouter.landingPageRoute,
            navigatorKey: navigator,
            localizationsDelegates: const [FormBuilderLocalizations.delegate],
            onGenerateRoute: generateRoute,
          )),
        ));
  }
}
