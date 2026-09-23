import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/listings/presentation/pages/home_page.dart';

void main() => runApp(const ProviderScope(child: ImmoTogoApp()));

class ImmoTogoApp extends StatelessWidget {
  const ImmoTogoApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Immo Togo',
    theme: AppTheme.light,
    home: const HomePage(),
  );
}
