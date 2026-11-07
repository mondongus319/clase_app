import 'package:flutter/material.dart';
import 'auth_gate.dart';
import 'theme.dart';

class PlanIAApp extends StatelessWidget {
  const PlanIAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlanIA - Generador de Planes de Clase',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      // AuthGate decide si mostrar el login o AppShell según haya o
      // no una sesión activa.
      home: const AuthGate(),
    );
  }
}