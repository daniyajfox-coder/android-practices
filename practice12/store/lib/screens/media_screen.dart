import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_blurhash/flutter_blurhash.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:shared_ui/shared_ui.dart';

import '../gen/assets.gen.dart';
import '../services/image_cache_manager.dart';

class MediaScreen extends StatefulWidget {
  const MediaScreen({super.key});

  @override
  State<MediaScreen> createState() => _MediaScreenState();
}

class _MediaScreenState extends State<MediaScreen> {
  double _comparison = 0.5;
  late Future<String> _densityPath;

  static final _gallery = [
    Assets.images.gallery.photo01,
    Assets.images.gallery.photo02,
    Assets.images.gallery.photo03,
    Assets.images.gallery.photo04,
    Assets.images.gallery.photo05,
    Assets.images.gallery.photo06,
    Assets.images.gallery.photo07,
    Assets.images.gallery.photo08,
    Assets.images.gallery.photo09,
    Assets.images.gallery.photo10,
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _densityPath = _resolveDensityAsset();
  }

  Future<String> _resolveDensityAsset() async {
    final key = await AssetImage(Assets.images.promo.path)
        .obtainKey(createLocalImageConfiguration(context));
    debugPrint('Загружен вариант ассета: ${key.name}');
    return key.name;
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final decodeWidth = math.max(1, (size.width * dpr).round()).toInt();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: false,
          expandedHeight: 172,
          automaticallyImplyLeading: false,
          flexibleSpace: FlexibleSpaceBar(
            collapseMode: CollapseMode.parallax,
            background: Stack(
              fit: StackFit.expand,
              children: [
                Assets.images.heavyBackground.image(
                  fit: BoxFit.cover,
                  cacheWidth: decodeWidth,
                ),
                Container(color: Colors.black.withValues(alpha: 0.25)),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'Ресурсы без сети',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          sliver: SliverList.list(
            children: [
              _sectionTitle('Плотности экрана'),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Assets.images.promo.image(
                      width: 112,
                      height: 112,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('DPR: ${dpr.toStringAsFixed(2)}x'),
                        const SizedBox(height: 6),
                        FutureBuilder<String>(
                          future: _densityPath,
                          builder: (context, snapshot) => Text(
                            snapshot.data ?? 'Определение варианта…',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text('100 × 100, 200 × 200 и 300 × 300 px'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _sectionTitle('Оптимизация декодирования'),
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Assets.images.sample4k.image(
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                      cacheWidth: 100,
                      cacheHeight: 100,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '4K → 50 × 50 logical px, cacheWidth: 100. '
                      'Оценка буфера: 31.6 MiB → 0.04 MiB.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _sectionTitle('Аватар и обработка ошибок'),
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundImage: Assets.images.gallery.photo02.provider(),
                  ),
                  const SizedBox(width: 18),
                  SizedBox(
                    width: 56,
                    height: 56,
                    child: Image.asset(
                      'assets/images/missing_photo.png',
                      errorBuilder: (context, error, stackTrace) =>
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              color: Color(0xffe9e6df),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.broken_image_outlined, size: 28),
                          ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text('Отсутствующий ассет заменён заглушкой.'),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _sectionTitle('Логотип и тема'),
              Row(
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SharedUi.brandLogo(size: 52),
                      const Text(
                        'UI Kit',
                        style: TextStyle(fontFamily: SharedUi.fontFamily),
                      ),
                    ],
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: SvgPicture.asset(
                      Assets.icons.brandLogo.path,
                      width: 56,
                      height: 56,
                      colorFilter: ColorFilter.mode(
                        isDark ? Colors.white : Colors.black,
                        BlendMode.srcIn,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Цвет SVG меняется вместе с ThemeMode.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              _sectionTitle('Повторяемый фон'),
              Container(
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  image: DecorationImage(
                    image: Assets.images.pattern.provider(),
                    repeat: ImageRepeat.repeat,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _sectionTitle('Сравнение до и после'),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 170,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Assets.images.gallery.photo10.image(fit: BoxFit.cover),
                      ClipRect(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          widthFactor: _comparison,
                          child: Assets.images.gallery.photo01.image(
                            width: size.width - 32,
                            height: 170,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Align(
                        alignment: Alignment(_comparison * 2 - 1, 0),
                        child: Container(width: 3, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              Slider(
                value: _comparison,
                onChanged: (value) => setState(() => _comparison = value),
              ),
              _sectionTitle('Галерея'),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _gallery.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  childAspectRatio: 1.15,
                ),
                itemBuilder: (context, index) {
                  final asset = _gallery[index];
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        const BlurHash(hash: 'L5H2EC=PM+yV0g-mq.wG9c010J}I'),
                        Image.asset(
                          asset.path,
                          fit: BoxFit.cover,
                          cacheHeight: ImageCacheManager.galleryCacheHeight,
                          frameBuilder: (context, child, frame, sync) {
                            if (sync || frame != null) return child;
                            return const SizedBox.shrink();
                          },
                          errorBuilder: (context, error, stackTrace) =>
                              const Center(child: Icon(Icons.broken_image)),
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),
              _sectionTitle('Адаптивное декодирование'),
              Text(
                'cacheWidth: $decodeWidth px, ширина экрана: '
                '${size.width.toStringAsFixed(0)} logical px.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 12),
              Text(_cacheSummary, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children:
                    [
                      Assets.images.converted1,
                      Assets.images.converted2,
                      Assets.images.converted3,
                      Assets.images.converted4,
                      Assets.images.converted5,
                    ].map((asset) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: asset.image(
                          width: 54,
                          height: 42,
                          fit: BoxFit.cover,
                        ),
                      );
                    }).toList(),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () async {
                  await ImageCacheManager.precacheAll(context);
                  if (!context.mounted) return;
                  setState(() {});
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('15 ресурсов добавлены в кэш.'),
                    ),
                  );
                },
                icon: const Icon(Icons.download_done),
                label: const Text('Повторить предзагрузку 15 изображений'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String get _cacheSummary {
    final cache = PaintingBinding.instance.imageCache;
    final megabytes = cache.currentSizeBytes / 1024 / 1024;
    return 'Кэш изображений: ${megabytes.toStringAsFixed(2)} MB, '
        '${cache.currentSize} элементов.';
  }

  Widget _sectionTitle(String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(value, style: Theme.of(context).textTheme.titleMedium),
    );
  }
}
