import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'app/home_shell.dart';
import 'gen/assets.gen.dart';
import 'services/image_cache_manager.dart';
import 'state/font_settings.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const StoreApp());
}

class StoreApp extends StatefulWidget {
  const StoreApp({super.key});

  @override
  State<StoreApp> createState() => _StoreAppState();
}

class _StoreAppState extends State<StoreApp> with WidgetsBindingObserver {
  ThemeMode _themeMode = ThemeMode.light;
  Color _seedColor = const Color(0xff2e806f);
  final FontSettings _fontSettings = FontSettings();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_loadThemeColor());
  }

  Future<void> _loadThemeColor() async {
    try {
      final source = await rootBundle.loadString(Assets.data.themeConfig);
      final config = jsonDecode(source) as Map<String, dynamic>;
      final hex = (config['primary'] as String).replaceFirst('#', '');
      final color = Color(int.parse('ff$hex', radix: 16));
      if (mounted) setState(() => _seedColor = color);
    } on Object catch (_) {}
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _fontSettings.dispose();
    super.dispose();
  }

  @override
  void didHaveMemoryPressure() {
    ImageCacheManager.clear();
  }

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.light
          ? ThemeMode.dark
          : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FontSettingsProvider(
      settings: _fontSettings,
      child: AnimatedBuilder(
        animation: _fontSettings,
        builder: (context, _) => MaterialApp(
          title: 'Store',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(_fontSettings.family, seedColor: _seedColor),
          darkTheme: AppTheme.dark(_fontSettings.family, seedColor: _seedColor),
          themeMode: _themeMode,
          home: HomeShell(onThemeToggle: _toggleTheme),
        ),
      ),
    );
  }
}
