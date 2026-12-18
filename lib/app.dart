import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'presentation/viewmodels/auth_viewmodel.dart';

class SmartTrailsApp extends StatefulWidget {
  const SmartTrailsApp({super.key});
  @override
  State<SmartTrailsApp> createState() => _SmartTrailsAppState();
}

class _SmartTrailsAppState extends State<SmartTrailsApp> {
  late final GoRouter _router = crearRouter(context.read<AuthViewModel>());

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      routerConfig: _router,
    );
  }
}
