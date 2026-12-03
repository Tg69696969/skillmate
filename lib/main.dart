import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config.dart';
import 'router.dart';
import 'theme.dart';
import 'features/appearance.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  await loadAppearance();
  runApp(const SkillMateApp());
}

class SkillMateApp extends StatelessWidget {
  const SkillMateApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<ThemeMode>(
      valueListenable: appearanceMode,
      builder: (_, mode, __) => ValueListenableBuilder<Color>(
          valueListenable: appearanceAccent,
          builder: (_, accent, __) => MaterialApp.router(
                title: 'SkillMate',
                debugShowCheckedModeBanner: false,
                theme: buildTheme(Brightness.light, accent),
                darkTheme: buildTheme(Brightness.dark, accent),
                themeMode: mode,
                routerConfig: appRouter,
              )));
}
