import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import '../gen/assets.gen.dart';
import '../services/asset_repository.dart';
import '../services/resource_service.dart';

class DataScreen extends StatefulWidget {
  const DataScreen({super.key});

  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> {
  final _repository = const AssetRepository();
  final _resourceService = const ResourceService();
  final _searchController = TextEditingController();
  Future<_LoadedData>? _loadedData;
  bool _started = false;
  String _actionStatus = 'Локальные ресурсы готовы к чтению.';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    final bundle = DefaultAssetBundle.of(context);
    _loadedData = _loadData(bundle);
    unawaited(_initializeBinaryResources(bundle));
  }

  Future<_LoadedData> _loadData(AssetBundle bundle) async {
    final results = await Future.wait<Object>([
      _repository.loadCountries(bundle),
      _repository.loadCities(bundle),
      _repository.loadFaq(bundle),
      _repository.loadPrivacy(bundle),
      bundle.loadString(Assets.data.themeConfig),
      bundle.loadString(Assets.data.regionRules),
      bundle.loadString(Assets.data.changelog),
      bundle.loadString(Assets.certs.public),
      _resourceService.audioAssetSize(bundle),
      _repository.loadTrafficTickets(bundle),
    ]);
    final theme = jsonDecode(results[4] as String) as Map<String, dynamic>;
    final regions = jsonDecode(results[5] as String) as Map<String, dynamic>;
    return _LoadedData(
      countries: results[0] as List<Country>,
      cities: results[1] as List<City>,
      faq: results[2] as List<FaqItem>,
      privacy: results[3] as String,
      themeName: theme['name'] as String,
      primaryColor: theme['primary'] as String,
      regionCount: (regions['regions'] as List<dynamic>).length,
      changelog: results[6] as String,
      publicKey: results[7] as String,
      audioBytes: results[8] as int,
      tickets: results[9] as List<TrafficTicket>,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initializeBinaryResources(AssetBundle bundle) async {
    try {
      await _resourceService.copyDatabaseIfNeeded(bundle);
      final audioFiles = await _resourceService.extractBirdArchive(bundle);
      if (!mounted) return;
      setState(() {
        _actionStatus =
            'SQLite готова, аудиофайлов распаковано: ${audioFiles.length}';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _actionStatus = 'Ошибка подготовки ресурсов: $error');
    }
  }

  Future<void> _copyDatabase() async {
    final bundle = DefaultAssetBundle.of(context);
    try {
      final file = await _resourceService.copyDatabaseIfNeeded(bundle);
      if (!mounted) return;
      setState(() => _actionStatus = 'SQLite скопирована: ${file.path}');
    } catch (error) {
      if (!mounted) return;
      setState(() => _actionStatus = 'Не удалось скопировать SQLite: $error');
    }
  }

  Future<void> _extractArchive() async {
    final bundle = DefaultAssetBundle.of(context);
    try {
      final files = await _resourceService.extractBirdArchive(bundle);
      if (!mounted) return;
      setState(() {
        _actionStatus = 'Распаковано аудиофайлов: ${files.length}';
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _actionStatus = 'Не удалось распаковать архив: $error');
    }
  }

  Future<void> _reloadDelayed() async {
    final bundle = DefaultAssetBundle.of(context);
    setState(() => _actionStatus = 'Локальный API отвечает…');
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    final faq = await _repository.loadFaq(bundle);
    if (!mounted) return;
    setState(() {
      _actionStatus = 'Локальный API: ${faq.length} FAQ-записей.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_LoadedData>(
      future: _loadedData,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(
            child: Text('Ошибка чтения ресурсов: ${snapshot.error}'),
          );
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final data = snapshot.requireData;
        final query = _searchController.text.trim().toLowerCase();
        final countries = data.countries
            .where((country) {
              return country.name.toLowerCase().contains(query) ||
                  country.dialCode.contains(query) ||
                  country.code.toLowerCase().contains(query);
            })
            .take(30)
            .toList();
        final cities = data.cities
            .where((city) {
              return city.name.toLowerCase().startsWith(query);
            })
            .take(30)
            .toList();
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Поиск локального каталога',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: 'Страна, код или начало названия города',
                suffixIcon: IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {});
                  },
                  icon: const Icon(Icons.clear),
                ),
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            ExpansionTile(
              initiallyExpanded: false,
              title: Text(
                'Страны и телефонные коды (${data.countries.length})',
              ),
              children: countries
                  .map(
                    (country) => ListTile(
                      dense: true,
                      leading: Text(
                        country.flag,
                        style: const TextStyle(fontSize: 22),
                      ),
                      title: Text(country.name),
                      trailing: Text(country.dialCode),
                    ),
                  )
                  .toList(),
            ),
            ExpansionTile(
              title: Text('Города России (${data.cities.length})'),
              children: cities
                  .map(
                    (city) => ListTile(
                      dense: true,
                      title: Text(city.name),
                      subtitle: Text(city.region),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 8),
            Text(
              'Конфигурация темы',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: _parseColor(data.primaryColor),
                ),
                title: Text(data.themeName),
                subtitle: Text('Основной цвет ${data.primaryColor}'),
                trailing: Text('Регионов: ${data.regionCount}'),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Частые вопросы',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ...data.faq.map(
              (item) => ExpansionTile(
                title: Text(item.question),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Text(item.answer),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Файл политики конфиденциальности',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Container(
              height: 170,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(12),
              ),
              child: SingleChildScrollView(child: Text(data.privacy)),
            ),
            const SizedBox(height: 16),
            Text(
              'История изменений',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Container(
              height: 190,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Markdown(data: data.changelog),
            ),
            const SizedBox(height: 16),
            Text('Билеты ПДД', style: Theme.of(context).textTheme.titleMedium),
            ...data.tickets.map(
              (ticket) => ExpansionTile(
                leading: Image.asset(
                  ticket.image,
                  width: 52,
                  height: 52,
                  fit: BoxFit.contain,
                ),
                title: Text(ticket.title),
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ticket.question),
                        const SizedBox(height: 8),
                        ...ticket.options.asMap().entries.map(
                          (entry) => Text(
                            '${entry.key + 1}. ${entry.value}'
                            '${entry.key == ticket.correctIndex ? ' ✓' : ''}',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Бинарные ресурсы',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  onPressed: _copyDatabase,
                  child: const Text('Скопировать SQLite'),
                ),
                FilledButton.tonal(
                  onPressed: _extractArchive,
                  child: const Text('Распаковать ZIP'),
                ),
                OutlinedButton(
                  onPressed: _reloadDelayed,
                  child: const Text('Локальный API +500 мс'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('MP3: ${(data.audioBytes / 1024).toStringAsFixed(2)} KB'),
            Text('Public PEM: ${data.publicKey.length} символов'),
            Text(
              data.publicKey.split('\n').take(2).join(' '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 8),
            Text(_actionStatus, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 24),
          ],
        );
      },
    );
  }

  Color _parseColor(String value) {
    final hex = value.replaceFirst('#', '');
    return Color(int.parse('ff$hex', radix: 16));
  }
}

class _LoadedData {
  const _LoadedData({
    required this.countries,
    required this.cities,
    required this.faq,
    required this.privacy,
    required this.themeName,
    required this.primaryColor,
    required this.regionCount,
    required this.changelog,
    required this.publicKey,
    required this.audioBytes,
    required this.tickets,
  });

  final List<Country> countries;
  final List<City> cities;
  final List<FaqItem> faq;
  final String privacy;
  final String themeName;
  final String primaryColor;
  final int regionCount;
  final String changelog;
  final String publicKey;
  final int audioBytes;
  final List<TrafficTicket> tickets;
}
