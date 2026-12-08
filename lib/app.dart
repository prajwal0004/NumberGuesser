import 'package:flutter/material.dart';
import 'package:rng/pages/generator_page.dart';

const _beige = Color(0xFFF5ECD7);
const _tan = Color(0xFFE3D2B0);
const _darkBrown = Color(0xFF3E2723);
const _mediumBrown = Color(0xFF5D4037);

const _lightScheme = ColorScheme(
  brightness: Brightness.light,
  primary: _darkBrown,
  onPrimary: _beige,
  secondary: _tan,
  onSecondary: _darkBrown,
  error: Color(0xFF9C3D2E),
  onError: _beige,
  surface: _beige,
  onSurface: _darkBrown,
);

const _darkScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: _beige,
  onPrimary: _darkBrown,
  secondary: _mediumBrown,
  onSecondary: _beige,
  error: Color(0xFFE08E79),
  onError: _darkBrown,
  surface: _darkBrown,
  onSurface: _beige,
);

ThemeData _buildTheme(ColorScheme scheme) {
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(14));
  const size = Size(64, 52);

  return base.copyWith(
    scaffoldBackgroundColor: scheme.surface,
    textTheme: base.textTheme.apply(
      bodyColor: scheme.onSurface,
      displayColor: scheme.onSurface,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scheme.primary,
      foregroundColor: scheme.onPrimary,
      centerTitle: true,
      elevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        minimumSize: size,
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.primary,
        side: BorderSide(color: scheme.primary, width: 2),
        minimumSize: size,
        shape: shape,
      ),
    ),
  );
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Number Generator',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(_lightScheme),
      darkTheme: _buildTheme(_darkScheme),
      themeMode: ThemeMode.system,
      home: const GeneratorPage(),
    );
  }
}
