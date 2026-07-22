import 'package:flutter/material.dart';
import 'router.dart';
import 'theme.dart';

class NewsApp extends StatelessWidget {
  const NewsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final router = buildRouter();
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'News Reader',
      theme: buildTheme(),
      routerConfig: router,
    );
  }
}
