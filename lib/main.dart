import 'package:flutter/material.dart';
import 'package:prontaentrega/core/app_theme.dart';
import 'package:prontaentrega/module/auth/pages/home.page.dart';

void main() {
  runApp(const ProntaEntregaApp());
}

class ProntaEntregaApp extends StatelessWidget {
  const ProntaEntregaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ProntaEntrega',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomePage(),
    );
  }
}
