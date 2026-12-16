import 'package:flutter/material.dart';
import 'store.dart';
import 'photos.dart';
import 'pages/auth_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await app.load();
  loadPhotos();
  runApp(const IvatovAir());
}

class IvatovAir extends StatelessWidget {
  const IvatovAir({super.key});

  ThemeData _theme(Brightness b) {
    final dark = b == Brightness.dark;
    final base = ColorScheme.fromSeed(seedColor: const Color(0xFF2563EB), brightness: b);
    final scheme = base.copyWith(primary: dark ? base.primary : const Color(0xFF2563EB), surface: dark ? const Color(0xFF182238) : Colors.white);
    final bg = dark ? const Color(0xFF0B1120) : const Color(0xFFF1F5FD);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: bg,
      appBarTheme: AppBarTheme(backgroundColor: bg, surfaceTintColor: Colors.transparent, centerTitle: true),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: dark ? const Color(0xFF232F4A) : const Color(0xFFE8EFFC),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
      ),
      filledButtonTheme: FilledButtonThemeData(style: FilledButton.styleFrom(minimumSize: const Size(64, 56), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)))),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: scheme.surface),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (_, __) => MaterialApp(
          title: 'IvatovAir',
          debugShowCheckedModeBanner: false,
          themeMode: app.mode,
          theme: _theme(Brightness.light),
          darkTheme: _theme(Brightness.dark),
          home: const Root(),
        ),
      );
}
