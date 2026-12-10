import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';
import 'package:lottie/lottie.dart';

import '../gen/assets.gen.dart';
import '../services/device_memory_service.dart';
import '../services/svg_cache_manager.dart';
import '../widgets/app_glyph_painter.dart';

class VectorScreen extends StatefulWidget {
  const VectorScreen({super.key});

  @override
  State<VectorScreen> createState() => _VectorScreenState();
}

class _VectorScreenState extends State<VectorScreen>
    with TickerProviderStateMixin {
  late final AnimationController _likeController;
  int _deliveryStatus = 0;
  String _selectedDepartment = 'Выберите отдел на схеме';
  bool _showConfetti = false;
  bool _svgPrecacheStarted = false;
  bool _benchmarkVisible = false;
  bool _frameMonitorActive = false;
  bool _confirming = false;
  late final PageController _onboardingController;
  late final AnimationController _onboardingAnimation;
  int _frameCount = 0;
  int _frameMicros = 0;
  double _fps = 0;
  int? _ramBytes;

  static const _statusLabels = ['Готовится', 'Курьер в пути', 'Доставлен'];
  static final _statusAnimations = [
    Assets.animations.deliveryPreparing,
    Assets.animations.deliveryCourier,
    Assets.animations.deliveryDone,
  ];
  static final _badgeAssets = [
    Assets.icons.badges.star,
    Assets.icons.badges.medal,
    Assets.icons.badges.heart,
    Assets.icons.badges.shield,
    Assets.icons.badges.bolt,
    Assets.icons.badges.gift,
  ];
  static const _badgeLabels = [
    'Первый заказ',
    'Покупатель',
    'Избранное',
    'Надёжный',
    'Скорость',
    'Подарок',
  ];

  @override
  void initState() {
    super.initState();
    _onboardingController = PageController();
    _onboardingAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _onboardingController.addListener(_syncOnboardingAnimation);
    _likeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    unawaited(_loadRam());
  }

  Future<void> _loadRam() async {
    final value = await const DeviceMemoryService().totalMemoryBytes();
    if (mounted) setState(() => _ramBytes = value);
  }

  void _syncOnboardingAnimation() {
    if (!_onboardingController.hasClients) return;
    final page = _onboardingController.page ?? 0;
    _onboardingAnimation.value = (page / 2).clamp(0.0, 1.0).toDouble();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_svgPrecacheStarted) return;
    _svgPrecacheStarted = true;
    unawaited(SvgCacheManager.precache(context, Assets.icons.brandLogo.path));
  }

  @override
  void dispose() {
    if (_frameMonitorActive) {
      SchedulerBinding.instance.removeTimingsCallback(_onFrameTimings);
    }
    _likeController.dispose();
    _onboardingController.removeListener(_syncOnboardingAnimation);
    _onboardingAnimation.dispose();
    _onboardingController.dispose();
    super.dispose();
  }

  void _onFrameTimings(List<FrameTiming> timings) {
    _frameCount += timings.length;
    _frameMicros += timings.fold<int>(0, (sum, item) {
      return sum + item.totalSpan.inMicroseconds;
    });
    if (_frameCount >= 30) {
      final average = _frameMicros / _frameCount;
      if (average > 0 && mounted) {
        setState(() => _fps = 1000000 / average);
      }
      _frameCount = 0;
      _frameMicros = 0;
    }
  }

  void _toggleBenchmark(bool value) {
    setState(() {
      _benchmarkVisible = value;
      _frameMonitorActive = value;
      _fps = 0;
      _frameCount = 0;
      _frameMicros = 0;
    });
    if (value) {
      SchedulerBinding.instance.addTimingsCallback(_onFrameTimings);
    } else {
      SchedulerBinding.instance.removeTimingsCallback(_onFrameTimings);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lowMemory = _ramBytes != null && _ramBytes! < 3 * 1024 * 1024 * 1024;
    final ramGb = _ramBytes == null
        ? null
        : (_ramBytes! / 1024 / 1024 / 1024).toStringAsFixed(1);
    return Stack(
      children: [
        ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Карта торгового зала', style: theme.textTheme.titleMedium),
            const SizedBox(height: 10),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final height = width * 0.53;
                return SizedBox(
                  height: height,
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Assets.icons.floorMap.svg(
                          width: width,
                          height: height,
                          semanticsLabel: 'План отделов магазина',
                        ),
                      ),
                      _zone(
                        width * .02,
                        height * .02,
                        width * .31,
                        height * .40,
                        'Продукты',
                      ),
                      _zone(
                        width * .35,
                        height * .02,
                        width * .30,
                        height * .40,
                        'Дом',
                      ),
                      _zone(
                        width * .68,
                        height * .02,
                        width * .30,
                        height * .40,
                        'Техника',
                      ),
                      _zone(
                        width * .02,
                        height * .51,
                        width * .31,
                        height * .45,
                        'Спорт',
                      ),
                      _zone(
                        width * .35,
                        height * .51,
                        width * .30,
                        height * .45,
                        'Детям',
                      ),
                      _zone(
                        width * .68,
                        height * .51,
                        width * .30,
                        height * .45,
                        'Стиль',
                      ),
                    ],
                  ),
                );
              },
            ),
            Text(_selectedDepartment, style: theme.textTheme.bodyMedium),
            const SizedBox(height: 22),
            Text('Статус доставки', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('Готовится')),
                ButtonSegment(value: 1, label: Text('В пути')),
                ButtonSegment(value: 2, label: Text('Доставлен')),
              ],
              selected: {_deliveryStatus},
              onSelectionChanged: (value) =>
                  setState(() => _deliveryStatus = value.first),
            ),
            if (lowMemory)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  'Анимации отключены: на устройстве менее 3 ГБ RAM.',
                ),
              ),
            Center(
              child: lowMemory
                  ? const Icon(Icons.local_shipping_outlined, size: 120)
                  : KeyedSubtree(
                      key: ValueKey(_deliveryStatus),
                      child: _statusAnimations[_deliveryStatus].lottie(
                        width: 150,
                        height: 150,
                        repeat: false,
                        delegates: LottieDelegates(
                          values: [
                            ValueDelegate.color(const [
                              'Scarf Layer',
                              'Scarf',
                              'Scarf Fill',
                            ], value: theme.colorScheme.primary),
                          ],
                        ),
                      ),
                    ),
            ),
            Center(child: Text(_statusLabels[_deliveryStatus])),
            const SizedBox(height: 18),
            Text('Анимация лайка', style: theme.textTheme.titleMedium),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    if (lowMemory)
                      const Icon(Icons.favorite, size: 76)
                    else
                      GestureDetector(
                        onTap: () => _likeController.forward(from: 0),
                        child: Assets.animations.like.lottie(
                          width: 112,
                          height: 112,
                          controller: _likeController,
                          onLoaded: (composition) {
                            _likeController.duration = composition.duration;
                          },
                        ),
                      ),
                    AnimatedBuilder(
                      animation: _likeController,
                      builder: (context, child) => Slider(
                        value: _likeController.value,
                        onChanged: lowMemory
                            ? null
                            : (value) {
                                _likeController.value = value;
                              },
                      ),
                    ),
                    const Text('Нажмите на звезду или передвиньте ползунок.'),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                Text('Индикатор загрузки', style: theme.textTheme.titleMedium),
                const Spacer(),
                if (lowMemory)
                  const Icon(Icons.hourglass_bottom, size: 32)
                else
                  Assets.animations.loading.lottie(
                    width: 42,
                    height: 42,
                    repeat: true,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text('SVG-аналитика', style: theme.textTheme.titleMedium),
            Assets.icons.analytics.svg(
              height: 130,
              width: double.infinity,
              colorFilter: ColorFilter.mode(
                theme.colorScheme.primary,
                BlendMode.srcIn,
              ),
            ),
            const SizedBox(height: 18),
            Text('Онбординг', style: theme.textTheme.titleMedium),
            SizedBox(
              height: 112,
              child: PageView(
                controller: _onboardingController,
                children: const [
                  _OnboardingCard(
                    title: 'Выберите товары',
                    icon: Icons.shopping_bag,
                  ),
                  _OnboardingCard(
                    title: 'Оформите заказ',
                    icon: Icons.credit_card,
                  ),
                  _OnboardingCard(
                    title: 'Следите за доставкой',
                    icon: Icons.local_shipping,
                  ),
                ],
              ),
            ),
            Center(
              child: lowMemory
                  ? const Icon(Icons.auto_awesome, size: 34)
                  : Assets.animations.like.lottie(
                      controller: _onboardingAnimation,
                      width: 44,
                      height: 44,
                    ),
            ),
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _confirming
                  ? null
                  : () async {
                      setState(() => _confirming = true);
                      await Future<void>.delayed(
                        const Duration(milliseconds: 900),
                      );
                      if (mounted) setState(() => _confirming = false);
                    },
              child: _confirming
                  ? lowMemory
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Assets.animations.loading.lottie(
                            width: 26,
                            height: 26,
                            repeat: true,
                          )
                  : const Text('Подтвердить заказ'),
            ),
            const SizedBox(height: 14),
            Text('Награды', style: theme.textTheme.titleMedium),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _badgeAssets.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.1,
              ),
              itemBuilder: (context, index) {
                final locked = index > 2;
                return Column(
                  children: [
                    ColorFiltered(
                      colorFilter: locked
                          ? const ColorFilter.matrix(<double>[
                              0.2126,
                              0.7152,
                              0.0722,
                              0,
                              0,
                              0.2126,
                              0.7152,
                              0.0722,
                              0,
                              0,
                              0.2126,
                              0.7152,
                              0.0722,
                              0,
                              0,
                              0,
                              0,
                              0,
                              1,
                              0,
                            ])
                          : const ColorFilter.mode(
                              Colors.transparent,
                              BlendMode.dst,
                            ),
                      child: Opacity(
                        opacity: locked ? 0.36 : 1,
                        child: _badgeAssets[index].svg(width: 54, height: 54),
                      ),
                    ),
                    Text(
                      _badgeLabels[index],
                      style: theme.textTheme.labelSmall,
                    ),
                  ],
                );
              },
            ),
            FilledButton.icon(
              onPressed: lowMemory
                  ? null
                  : () => setState(() => _showConfetti = !_showConfetti),
              icon: const Icon(Icons.celebration_outlined),
              label: Text(
                _showConfetti ? 'Скрыть конфетти' : 'Показать конфетти',
              ),
            ),
            const SizedBox(height: 16),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: const Text('20 векторных иконок через CustomPainter'),
              children: [
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: List.generate(
                    20,
                    (index) => CustomPaint(
                      size: const Size(42, 42),
                      painter: AppGlyphPainter(
                        index: index,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Нагрузочный список: 100 SVG'),
              value: _benchmarkVisible,
              onChanged: _toggleBenchmark,
            ),
            if (_benchmarkVisible) ...[
              Text(
                'Оценка по таймингам Flutter: '
                '${_fps.toStringAsFixed(1)} FPS',
              ),
              SizedBox(
                height: 340,
                child: ListView.builder(
                  itemCount: 100,
                  itemBuilder: (context, index) => ListTile(
                    dense: true,
                    leading: Assets.icons.spark.svg(width: 30, height: 30),
                    title: Text('SVG элемент ${index + 1}'),
                  ),
                ),
              ),
            ],
            Text(
              _ramBytes == null
                  ? 'Объём RAM недоступен на этой платформе.'
                  : 'Физическая память: $ramGb GB',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        if (_showConfetti)
          Positioned.fill(
            child: IgnorePointer(
              child: ColoredBox(
                color: Colors.black.withValues(alpha: 0.06),
                child: Assets.animations.confetti.lottie(
                  width: double.infinity,
                  height: double.infinity,
                  repeat: true,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _zone(
    double left,
    double top,
    double width,
    double height,
    String label,
  ) {
    return Positioned(
      left: left,
      top: top,
      width: width,
      height: height,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() => _selectedDepartment = 'Отдел: $label'),
        ),
      ),
    );
  }
}

class _OnboardingCard extends StatelessWidget {
  const _OnboardingCard({required this.title, required this.icon});

  final String title;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Row(
        children: [
          const SizedBox(width: 18),
          Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 16),
          Expanded(child: Text(title)),
        ],
      ),
    );
  }
}
