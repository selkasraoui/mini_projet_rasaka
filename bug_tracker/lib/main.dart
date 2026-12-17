import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/bug_provider.dart';
import 'screens/dashboard_screen.dart';
import 'widgets/app_style.dart';

void main() {
  runApp(
    // Un seul modèle partagé, placé AU-DESSUS de toute l'application.
    // La cascade ".." appelle loadDemoData() et garde le provider.
    ChangeNotifierProvider(
      create: (_) => BugProvider()..loadDemoData(),
      child: const CoccinelleApp(),
    ),
  );
}

class CoccinelleApp extends StatelessWidget {
  const CoccinelleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Coccinelle',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: AppColors.ladybug),
        scaffoldBackgroundColor: AppColors.cream,
      ),
      home: const DashboardScreen(),
    );
  }
}
