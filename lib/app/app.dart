import 'package:flutter/material.dart';
import 'app_shell.dart';
import 'theme.dart';

class AyudaProfesApp extends StatelessWidget {
  const AyudaProfesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AyudaProfes',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const AppShell(),
    );
  }
}