import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../gen/assets.gen.dart';
import '../screens/data_screen.dart';
import '../screens/media_screen.dart';
import '../screens/typography_screen.dart';
import '../screens/vector_screen.dart';
import '../services/device_memory_service.dart';
import '../services/image_cache_manager.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({required this.onThemeToggle, super.key});

  final VoidCallback onThemeToggle;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  bool _precacheStarted = false;
  bool _lowMemory = false;
  bool _splashVisible = true;

  static const _titles = ['Изображения', 'SVG и Lottie', 'Шрифты', 'Данные'];

  @override
  void initState() {
    super.initState();
    unawaited(_loadMemory());
  }

  Future<void> _loadMemory() async {
    final bytes = await const DeviceMemoryService().totalMemoryBytes();
    if (!mounted || bytes == null) return;
    setState(() => _lowMemory = bytes < 3 * 1024 * 1024 * 1024);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precacheStarted) return;
    _precacheStarted = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_warmResources());
    });
  }

  Future<void> _warmResources() async {
    await ImageCacheManager.precacheAll(context);
    if (mounted) setState(() => _splashVisible = false);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const MediaScreen(),
      const VectorScreen(),
      const TypographyScreen(),
      const DataScreen(),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          IconButton(
            tooltip: 'Сменить тему',
            onPressed: widget.onThemeToggle,
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        fit: StackFit.expand,
        children: [
          IndexedStack(index: _index, children: pages),
          if (_splashVisible)
            Positioned.fill(
              child: Material(
                color: Theme.of(context).scaffoldBackgroundColor,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Assets.animations.loading.lottie(
                        width: 72,
                        height: 72,
                        repeat: true,
                      ),
                      const SizedBox(height: 12),
                      const Text('Подготовка ресурсов…'),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.photo_library_outlined),
            selectedIcon: _selectedNavIcon(Icons.photo_library),
            label: 'Фото',
          ),
          NavigationDestination(
            icon: const Icon(Icons.layers_outlined),
            selectedIcon: _selectedNavIcon(Icons.layers),
            label: 'Вектор',
          ),
          NavigationDestination(
            icon: const Icon(Icons.text_fields),
            selectedIcon: _selectedNavIcon(Icons.text_fields),
            label: 'Шрифт',
          ),
          NavigationDestination(
            icon: const Icon(Icons.data_object),
            selectedIcon: _selectedNavIcon(Icons.data_object),
            label: 'Данные',
          ),
        ],
      ),
    );
  }

  Widget _selectedNavIcon(IconData fallback) {
    if (_lowMemory) return Icon(fallback);
    return Assets.animations.tabPulse.lottie(
      width: 26,
      height: 26,
      repeat: false,
    );
  }
}
