import 'package:flutter/material.dart';
import '../Core/router/app_router.dart';
import '../Core/theme/app_theme.dart';

class CormexB2BApp extends StatelessWidget {
  const CormexB2BApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'CormeX B2B',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: appRouter,
      );
}
