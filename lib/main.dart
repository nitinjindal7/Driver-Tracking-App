import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'screens/login.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  runApp(
    EasyLocalization(
      supportedLocales: [Locale('en'), Locale('hi'), Locale('pa')],
      path: 'assets/langs',
      fallbackLocale: Locale('en'),
      child: DriverSaarthiApp(),
    ),
  );
}

class DriverSaarthiApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Driver Saarthi',
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      theme: ThemeData(useMaterial3: true, colorScheme: ColorScheme.fromSeed(seedColor: Colors.orange)),
      home: LoginScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
