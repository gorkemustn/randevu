import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'screens/root_scaffold.dart';
import 'state/appointments_provider.dart';
import 'state/services_provider.dart';
import 'state/working_hours_provider.dart';
import 'theme/app_theme.dart';

class RandevuApp extends StatelessWidget {
  const RandevuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppointmentsProvider()),
        ChangeNotifierProvider(create: (_) => ServicesProvider()..load()),
        ChangeNotifierProvider(create: (_) => WorkingHoursProvider()..load()),
      ],
      child: MaterialApp(
        title: 'Randevu',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.theme(),
        themeMode: ThemeMode.dark,
        locale: const Locale('tr', 'TR'),
        supportedLocales: const [Locale('tr', 'TR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const RootScaffold(),
      ),
    );
  }
}
