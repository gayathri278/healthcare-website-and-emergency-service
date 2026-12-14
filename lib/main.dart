import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'models/models.dart';
import 'screens/care_centre_shell.dart';
import 'screens/login_screen.dart';
import 'screens/patient_shell.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const EAshrayaApp(),
    ),
  );
}

class EAshrayaApp extends StatelessWidget {
  const EAshrayaApp({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AppState>();
    return MaterialApp(
      title: 'eAshraya',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(s.textScale)),
        child: child!,
      ),
      home: switch (s.role) {
        null => const LoginScreen(),
        UserRole.patient => const PatientShell(),
        UserRole.caregiver => const CareCentreShell(),
      },
    );
  }
}
