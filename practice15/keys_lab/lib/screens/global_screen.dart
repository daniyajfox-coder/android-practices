import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

class GlobalScreen extends StatefulWidget {
  const GlobalScreen({super.key});

  @override
  State<GlobalScreen> createState() => _GlobalScreenState();
}

class _GlobalScreenState extends State<GlobalScreen> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _formKey = GlobalKey<FormState>();
  final _stackKey = GlobalKey();
  final _coachTargetKey = GlobalKey();
  final _menuTargetKey = GlobalKey();
  final _captureKey = GlobalKey();
  final _cartKey = GlobalKey();
  final _productKey = GlobalKey();
  final _playerKey = GlobalKey<_MiniPlayerState>();
  final _heightKey = GlobalKey();
  final _tooltipTargetKey = GlobalKey();
  final _nameKey = GlobalKey();
  final _emailKey = GlobalKey();
  final _phoneKey = GlobalKey();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  Rect? _coachRect;
  Offset? _tooltipPoint;
  Offset? _flyStart;
  Offset? _flyEnd;
  Key _flyKey = UniqueKey();
  GlobalKey? _firstInvalidKey;
  String _geometryText = 'Координаты ещё не измерены';
  String _captureText = 'Изображение ещё не создано';
  String _heightText = 'Высота не измерена';
  bool _showCoach = false;
  bool _showTooltip = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  RenderBox? _boxFor(GlobalKey key) {
    final renderObject = key.currentContext?.findRenderObject();
    return renderObject is RenderBox ? renderObject : null;
  }

  void _measureTarget() {
    final box = _boxFor(_coachTargetKey);
    if (box == null) return;
    final offset = box.localToGlobal(Offset.zero);
    setState(() {
      _geometryText =
          'X: ${offset.dx.toStringAsFixed(1)}, Y: ${offset.dy.toStringAsFixed(1)} · ${box.size.width.toStringAsFixed(0)} × ${box.size.height.toStringAsFixed(0)}';
    });
  }

  void _showSpotlight() {
    final target = _boxFor(_coachTargetKey);
    final stack = _boxFor(_stackKey);
    if (target == null || stack == null) return;
    final global = target.localToGlobal(Offset.zero);
    final local = stack.globalToLocal(global);
    setState(() {
      _coachRect = local & target.size;
      _showCoach = true;
    });
  }

  void _validateForm() {
    _firstInvalidKey = null;
    final valid = _formKey.currentState?.validate() ?? false;
    if (!valid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final context = _firstInvalidKey?.currentContext;
        if (context != null)
          Scrollable.ensureVisible(
            context,
            duration: const Duration(milliseconds: 300),
            alignment: 0.2,
          );
      });
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Форма проверена')));
    }
  }

  Future<void> _captureWidget() async {
    final renderObject = _captureKey.currentContext?.findRenderObject();
    if (renderObject is! RenderRepaintBoundary) return;
    final image = await renderObject.toImage(pixelRatio: 2);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    if (!mounted) return;
    setState(
      () => _captureText = 'PNG в памяти: ${bytes?.lengthInBytes ?? 0} байт',
    );
  }

  void _showContextMenu() {
    final box = _boxFor(_menuTargetKey);
    if (box == null) return;
    final offset = box.localToGlobal(Offset.zero);
    final rect = offset & box.size;
    showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        rect,
        Offset.zero & MediaQuery.sizeOf(context),
      ),
      items: const [
        PopupMenuItem(value: 'edit', child: Text('Изменить')),
        PopupMenuItem(value: 'share', child: Text('Поделиться')),
      ],
    );
  }

  void _startFly() {
    final source = _boxFor(_productKey);
    final target = _boxFor(_cartKey);
    final stack = _boxFor(_stackKey);
    if (source == null || target == null || stack == null) return;
    final start = stack.globalToLocal(
      source.localToGlobal(source.size.center(Offset.zero)),
    );
    final end = stack.globalToLocal(
      target.localToGlobal(target.size.center(Offset.zero)),
    );
    setState(() {
      _flyStart = start;
      _flyEnd = end;
      _flyKey = UniqueKey();
    });
  }

  void _showDynamicTooltip() {
    final target = _boxFor(_tooltipTargetKey);
    final stack = _boxFor(_stackKey);
    if (target == null || stack == null) return;
    final global = target.localToGlobal(Offset.zero);
    final local = stack.globalToLocal(global);
    setState(() {
      _tooltipPoint = Offset(
        local.dx + target.size.width / 2,
        local.dy + target.size.height + 4,
      );
      _showTooltip = true;
    });
  }

  void _measureHeight() {
    final box = _boxFor(_heightKey);
    if (box != null)
      setState(
        () => _heightText = 'Высота: ${box.size.height.toStringAsFixed(1)} px',
      );
  }

  Widget _section(String title, Widget child) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            child,
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      key: _stackKey,
      children: [
        Scaffold(
          key: _scaffoldKey,
          appBar: AppBar(
            title: const Text('GlobalKey и геометрия'),
            actions: [
              IconButton(
                key: _cartKey,
                tooltip: 'Корзина',
                onPressed: () =>
                    ScaffoldMessenger.of(context)
                        .showSnackBar(const SnackBar(content: Text('Корзина'))),
                icon: const Icon(Icons.shopping_cart_outlined),
              ),
            ],
          ),
          drawer: Drawer(
            child: SafeArea(
              child: ListView(
                children: const [ListTile(title: Text('Внешняя команда'))],
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _section(
                '21. Spotlight-подсказка и координаты кнопки',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ElevatedButton(
                      key: _coachTargetKey,
                      onPressed: () {
                        setState(() => _showCoach = false);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Товар добавлен в корзину'),
                          ),
                        );
                      },
                      child: const Text('Добавить в корзину'),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: _measureTarget,
                          child: const Text('Измерить'),
                        ),
                        TextButton(
                          onPressed: _showSpotlight,
                          child: const Text('Показать подсказку'),
                        ),
                        TextButton(
                          onPressed: () => setState(() => _showCoach = false),
                          child: const Text('Скрыть'),
                        ),
                      ],
                    ),
                    Text(_geometryText),
                  ],
                ),
              ),
              _section(
                '22–23. Многошаговая форма и переход к ошибке',
                Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        key: _nameKey,
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Шаг 1 · Имя',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            _firstInvalidKey ??= _nameKey;
                            return 'Введите имя';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        key: _emailKey,
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Шаг 2 · Электронная почта',
                        ),
                        validator: (value) {
                          if (value == null || !value.contains('@')) {
                            _firstInvalidKey ??= _emailKey;
                            return 'Введите корректную почту';
                          }
                          return null;
                        },
                      ),
                      TextFormField(
                        key: _phoneKey,
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Шаг 3 · Телефон',
                        ),
                        validator: (value) {
                          if (value == null || value.trim().length < 5) {
                            _firstInvalidKey ??= _phoneKey;
                            return 'Введите телефон';
                          }
                          return null;
                        },
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton(
                          onPressed: _validateForm,
                          child: const Text('Проверить форму'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _section(
                '24. Контекстное меню у элемента',
                ElevatedButton(
                  key: _menuTargetKey,
                  onPressed: _showContextMenu,
                  child: const Text('Открыть меню'),
                ),
              ),
              _section(
                '25. Снимок виджета в PNG',
                Column(
                  children: [
                    RepaintBoundary(
                      key: _captureKey,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.indigo.shade100,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Column(
                          children: [
                            Icon(Icons.badge, size: 34),
                            Text('Визитная карточка'),
                          ],
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _captureWidget,
                      child: const Text('Создать PNG'),
                    ),
                    Text(_captureText),
                  ],
                ),
              ),
              _section(
                '26. ScaffoldState через GlobalKey',
                FilledButton(
                  onPressed: () => _scaffoldKey.currentState?.openDrawer(),
                  child: const Text('Открыть Drawer извне'),
                ),
              ),
              _section(
                '27. Перелёт товара в корзину',
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      key: _productKey,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.shopping_bag),
                    ),
                    FilledButton(
                      onPressed: _startFly,
                      child: const Text('Переместить'),
                    ),
                  ],
                ),
              ),
              _section(
                '28. Управление состоянием плеера через GlobalKey',
                Column(
                  children: [
                    MiniPlayer(key: _playerKey),
                    TextButton(
                      onPressed: () => _playerKey.currentState?.pause(),
                      child: const Text('Пауза извне'),
                    ),
                  ],
                ),
              ),
              _section(
                '29. Динамическая подсказка с указателем',
                Wrap(
                  spacing: 8,
                  children: [
                    ElevatedButton(
                      key: _tooltipTargetKey,
                      onPressed: _showDynamicTooltip,
                      child: const Text('Показать подсказку'),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _showTooltip = false),
                      child: const Text('Скрыть подсказку'),
                    ),
                  ],
                ),
              ),
              _section(
                '30. Измерение высоты отрисованного контента',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      key: _heightKey,
                      padding: const EdgeInsets.all(16),
                      color: Colors.teal.shade50,
                      child: const Text(
                        'Высота этого текстового блока измеряется после layout.',
                      ),
                    ),
                    TextButton(
                      onPressed: _measureHeight,
                      child: const Text('Измерить высоту'),
                    ),
                    Text(_heightText),
                  ],
                ),
              ),
              _section(
                'Инструменты измерения',
                const Text(
                  'GlobalKey позволяет обратиться к BuildContext и RenderBox привязанного элемента.',
                ),
              ),
            ],
          ),
        ),
        if (_showCoach && _coachRect != null)
          Positioned.fill(
            child: IgnorePointer(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: CustomPaint(painter: _SpotlightPainter(_coachRect!)),
                  ),
                  Positioned(
                    left: _coachRect!.center.dx - 7,
                    top: _coachRect!.bottom + 2,
                    child: CustomPaint(
                      size: const Size(14, 10),
                      painter: _PointerPainter(),
                    ),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    top: (_coachRect!.bottom + 12)
                        .clamp(24, MediaQuery.sizeOf(context).height - 100)
                        .toDouble(),
                    child: const Material(
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                      child: Padding(
                        padding: EdgeInsets.all(14),
                        child: Text(
                          'Нажмите на кнопку, чтобы добавить товар в корзину.',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (_showTooltip && _tooltipPoint != null) ...[
          Positioned(
            left: (_tooltipPoint!.dx - 7)
                .clamp(8, MediaQuery.sizeOf(context).width - 22)
                .toDouble(),
            top: _tooltipPoint!.dy,
            child: IgnorePointer(
              child: CustomPaint(
                size: const Size(14, 10),
                painter: _PointerPainter(),
              ),
            ),
          ),
          Positioned(
            left: 12,
            right: 12,
            top: (_tooltipPoint!.dy + 10)
                .clamp(24, MediaQuery.sizeOf(context).height - 90)
                .toDouble(),
            child: const IgnorePointer(
              child: Material(
                borderRadius: BorderRadius.all(Radius.circular(10)),
                child: Padding(
                  padding: EdgeInsets.all(12),
                  child: Text('Подсказка привязана к центру выбранной кнопки.'),
                ),
              ),
            ),
          ),
        ],
        if (_flyStart != null && _flyEnd != null)
          TweenAnimationBuilder<double>(
            key: _flyKey,
            tween: Tween<double>(begin: 0, end: 1),
            duration: const Duration(milliseconds: 700),
            builder: (context, progress, child) {
              final position = Offset.lerp(_flyStart!, _flyEnd!, progress)!;
              return Positioned(
                left: position.dx - 12,
                top: position.dy - 12,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: 1 - progress,
                    child: const Icon(
                      Icons.shopping_bag,
                      color: Colors.deepOrange,
                      size: 24,
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class MiniPlayer extends StatefulWidget {
  const MiniPlayer({super.key});

  @override
  State<MiniPlayer> createState() => _MiniPlayerState();
}

class _MiniPlayerState extends State<MiniPlayer> {
  bool _playing = true;

  void pause() {
    setState(() => _playing = false);
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(_playing ? Icons.play_circle : Icons.pause_circle),
      title: Text(_playing ? 'Воспроизведение' : 'Пауза'),
      subtitle: const Text('Демонстрационный плеер'),
    );
  }
}

class _SpotlightPainter extends CustomPainter {
  const _SpotlightPainter(this.target);

  final Rect target;

  @override
  void paint(Canvas canvas, Size size) {
    final full = Path()..addRect(Offset.zero & size);
    final hole = Path()
      ..addRRect(
        RRect.fromRectAndRadius(target.inflate(8), const Radius.circular(12)),
      );
    final scrim = Path.combine(PathOperation.difference, full, hole);
    canvas.drawPath(scrim, Paint()..color = Colors.black54);
    canvas.drawRRect(
      RRect.fromRectAndRadius(target.inflate(8), const Radius.circular(12)),
      Paint()
        ..color = Colors.amber
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightPainter oldDelegate) =>
      oldDelegate.target != target;
}

class _PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.indigo;
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
