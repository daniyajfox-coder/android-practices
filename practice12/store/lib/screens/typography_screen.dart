import 'dart:async';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../gen/app_icons.dart';
import '../gen/fonts.gen.dart';
import '../state/font_settings.dart';

class TypographyScreen extends StatefulWidget {
  const TypographyScreen({super.key});

  @override
  State<TypographyScreen> createState() => _TypographyScreenState();
}

class _TypographyScreenState extends State<TypographyScreen> {
  int _remainingSeconds = 59 * 60 + 1;
  late final Timer _timer;

  static const _families = <String, String>{
    FontFamily.latoBrand: 'Lato — Sans',
    FontFamily.serifBrand: 'Serif',
    FontFamily.monoBrand: 'Mono',
    FontFamily.roundedBrand: 'Rounded',
  };

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds > 0 && mounted) {
        setState(() => _remainingSeconds--);
      }
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _timerText {
    final hours = _remainingSeconds ~/ 3600;
    final minutes = (_remainingSeconds % 3600) ~/ 60;
    final seconds = _remainingSeconds % 60;
    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = FontSettingsProvider.of(context);
    final scale = MediaQuery.textScalerOf(context).scale(16);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Семейство интерфейса', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: settings.family,
          decoration: const InputDecoration(border: OutlineInputBorder()),
          items: _families.entries
              .map(
                (item) =>
                    DropdownMenuItem(value: item.key, child: Text(item.value)),
              )
              .toList(),
          onChanged: (value) {
            if (value != null) settings.setFamily(value);
          },
        ),
        const SizedBox(height: 20),
        Text('Масштаб системного текста', style: theme.textTheme.titleMedium),
        Text('16 logical px → ${scale.toStringAsFixed(1)} px'),
        const SizedBox(height: 20),
        Text('Табличные цифры', style: theme.textTheme.titleMedium),
        Text(
          _timerText,
          style: const TextStyle(
            fontFamily: FontFamily.monoBrand,
            fontSize: 34,
            fontFeatures: [ui.FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 20),
        Text('Буквица', style: theme.textTheme.titleMedium),
        Text.rich(
          TextSpan(
            children: [
              WidgetSpan(
                alignment: PlaceholderAlignment.top,
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Text(
                    'Р',
                    style: TextStyle(
                      fontFamily: FontFamily.serifBrand,
                      fontSize: 58,
                      height: 0.95,
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              TextSpan(
                text:
                    'есурсы приложения включают изображения, векторные '
                    'файлы, анимации, локальные шрифты и конфигурационные '
                    'данные. Все они доступны без сетевых запросов.',
                style: theme.textTheme.bodyLarge,
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text('Градиентный заголовок', style: theme.textTheme.titleMedium),
        ShaderMask(
          shaderCallback: (bounds) => const LinearGradient(
            colors: [Color(0xff2e806f), Color(0xffe2b15e), Color(0xffd36e84)],
          ).createShader(bounds),
          child: const Text(
            'ASSET COLLECTION',
            style: TextStyle(
              color: Colors.white,
              fontSize: 27,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Трекинг и кернинг', style: theme.textTheme.titleMedium),
        const Text(
          'PREMIUM CARD',
          style: TextStyle(
            letterSpacing: 4,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 20),
        Text('Кастомный IconFont', style: theme.textTheme.titleMedium),
        const Wrap(
          spacing: 24,
          children: [
            Icon(AppIcons.wallet, size: 34),
            Icon(AppIcons.favorite, size: 34),
            Icon(AppIcons.verified, size: 34),
            Icon(AppIcons.phone, size: 34),
            Icon(AppIcons.play, size: 34),
            Icon(AppIcons.home, size: 34),
            Icon(AppIcons.cart, size: 34),
            Icon(AppIcons.delivery, size: 34),
            Icon(AppIcons.notification, size: 34),
            Icon(AppIcons.award, size: 34),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Fallback для редких символов',
          style: theme.textTheme.titleMedium,
        ),
        const Text(
          'Русский — кириллица (LatoBrand)',
          style: TextStyle(fontFamily: FontFamily.latoBrand, fontSize: 20),
        ),
        const Text(
          'Ελληνικά — греческий алфавит (GreekBrand)',
          style: TextStyle(fontFamily: FontFamily.greekBrand, fontSize: 20),
        ),
        const Text(
          'العربية — 中文',
          style: TextStyle(
            fontFamily: FontFamily.latoBrand,
            fontFamilyFallback: [
              FontFamily.notoArabic,
              FontFamily.notoCjk,
              'Roboto',
              'Arial',
            ],
            fontSize: 20,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Локальные гарнитуры: Regular, Light, Bold и Italic. '
          'Подключение выполняется из assets/fonts без Google Fonts.',
        ),
      ],
    );
  }
}
