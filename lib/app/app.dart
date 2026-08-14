import 'package:flutter/material.dart';
import 'app_shell.dart';
import 'theme.dart';

class PlanIAApp extends StatelessWidget {
  const PlanIAApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PlanIA - Generador de Planes de Clase',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AppShell(),
    );
  }
}