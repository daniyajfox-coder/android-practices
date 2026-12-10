import 'package:material_ui/material_ui.dart';
import 'package:flutter/scheduler.dart';

import '../models/key_factory.dart';

class StorageScreen extends StatefulWidget {
  const StorageScreen({super.key});

  @override
  State<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends State<StorageScreen> {
  PageStorageBucket _bucket = PageStorageBucket();
  late List<ScrollController> _feedControllers;
  Key _storageResetKey = UniqueKey();
  int _activeFeed = 0;
  int _minPrice = 1000;
  int _maxPrice = 20000;
  double? _savedOffset;
  String _thirdPartyMode = 'Карта';
  int _rowKeyMode = 0;
  final Map<int, GlobalKey> _rowGlobalKeys = {};
  final List<Duration> _frameDurations = [];
  bool _collectingFrameTimings = false;
  Ticker? _measurementTicker;
  String _frameStats = 'Переключите тип ключа для замера 10 кадров';

  @override
  void dispose() {
    if (_collectingFrameTimings) {
      SchedulerBinding.instance.removeTimingsCallback(_collectFrameTimings);
    }
    _measurementTicker?.dispose();
    for (final controller in _feedControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  static const _feedNames = ['Главная', 'Поиск', 'Уведомления', 'Профиль'];

  @override
  void initState() {
    super.initState();
    _feedControllers = _createFeedControllers();
  }

  List<ScrollController> _createFeedControllers() {
    return List<ScrollController>.generate(4, (feedIndex) {
      final controller = ScrollController();
      controller.addListener(() {
        if (controller.hasClients) {
          _bucket.writeState(
            context,
            controller.offset,
            identifier: 'feed_offset_$feedIndex',
          );
        }
      });
      return controller;
    });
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

  Future<void> _showFilters() async {
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Фильтр цены'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('От $_minPrice ₽'),
              Slider(
                min: 0,
                max: 30000,
                divisions: 30,
                value: _minPrice.toDouble(),
                onChanged: (value) {
                  setDialogState(() {
                    _minPrice = value.round();
                    if (_minPrice > _maxPrice) _maxPrice = _minPrice;
                  });
                  setState(() {});
                },
              ),
              Text('До $_maxPrice ₽'),
              Slider(
                min: 1000,
                max: 50000,
                divisions: 49,
                value: _maxPrice.toDouble(),
                onChanged: (value) {
                  setDialogState(() {
                    _maxPrice = value.round();
                    if (_maxPrice < _minPrice) _minPrice = _maxPrice;
                  });
                  setState(() {});
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Готово'),
            ),
          ],
        ),
      ),
    );
  }

  void _logout() {
    final oldControllers = _feedControllers;
    setState(() {
      _bucket = PageStorageBucket();
      _feedControllers = _createFeedControllers();
      _storageResetKey = UniqueKey();
      _activeFeed = 0;
      _savedOffset = null;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      for (final controller in oldControllers) {
        controller.dispose();
      }
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Кэш PageStorage очищен')));
  }

  void _changeRowKeyStrategy(int mode) {
    if (_collectingFrameTimings) {
      SchedulerBinding.instance.removeTimingsCallback(_collectFrameTimings);
    }
    _measurementTicker?.dispose();
    _frameDurations.clear();
    _collectingFrameTimings = true;
    setState(() {
      _rowKeyMode = mode;
      _frameStats = 'Измеряются первые 10 кадров…';
    });
    SchedulerBinding.instance.addTimingsCallback(_collectFrameTimings);
    _measurementTicker = Ticker((_) {
      if (!mounted || !_collectingFrameTimings) {
        _measurementTicker?.stop();
        return;
      }
      setState(() {});
    })..start();
  }

  void _collectFrameTimings(List<FrameTiming> timings) {
    if (!mounted || !_collectingFrameTimings) return;
    for (final timing in timings) {
      if (_frameDurations.length < 10) _frameDurations.add(timing.totalSpan);
    }
    if (_frameDurations.length < 10) return;
    SchedulerBinding.instance.removeTimingsCallback(_collectFrameTimings);
    _collectingFrameTimings = false;
    _measurementTicker?.stop();
    final totalMicros = _frameDurations.fold<int>(
      0,
      (sum, value) => sum + value.inMicroseconds,
    );
    final averageMicros = totalMicros / _frameDurations.length;
    final maxMicros = _frameDurations
        .map((value) => value.inMicroseconds)
        .reduce((a, b) => a > b ? a : b);
    setState(() {
      _frameStats =
          'Среднее: ${(averageMicros / 1000).toStringAsFixed(2)} мс · максимум: ${(maxMicros / 1000).toStringAsFixed(2)} мс';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PageStorage и архитектура')),
      body: PageStorage(
        key: _storageResetKey,
        bucket: _bucket,
        child: Builder(
          builder: (storageContext) => ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _section(
                '41. Четыре независимые ленты',
                Column(
                  children: [
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < _feedNames.length; i++)
                            Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: ChoiceChip(
                                label: Text(_feedNames[i]),
                                selected: _activeFeed == i,
                                onSelected: (_) =>
                                    setState(() => _activeFeed = i),
                              ),
                            ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: 190,
                      child: ListView.builder(
                        primary: false,
                        key: PageStorageKey<String>('feed_$_activeFeed'),
                        controller: _feedControllers[_activeFeed],
                        itemCount: 30,
                        itemBuilder: (context, index) => ListTile(
                          leading: CircleAvatar(child: Text('${index + 1}')),
                          title: Text(
                            '${_feedNames[_activeFeed]} · запись ${index + 1}',
                          ),
                        ),
                      ),
                    ),
                    Text(
                      'Сохранённое смещение: ${_savedOffset?.toStringAsFixed(1) ?? 'не считано'}',
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: () => setState(() {
                            _savedOffset =
                                PageStorage.of(storageContext).readState(
                                  storageContext,
                                  identifier: 'feed_offset_$_activeFeed',
                                ) as double?;
                          }),
                          child: const Text('Прочитать PageStorage'),
                        ),
                        TextButton(
                          onPressed: () {
                            final controller = _feedControllers[_activeFeed];
                            if (controller.hasClients) controller.jumpTo(0);
                            _bucket.writeState(
                              storageContext,
                              0.0,
                              identifier: 'feed_offset_$_activeFeed',
                            );
                            setState(() => _savedOffset = 0.0);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Сохранённое смещение сброшено'),
                              ),
                            );
                          },
                          child: const Text('Сбросить смещение'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              _section(
                '41а. Две вкладки с сохранением позиции',
                DefaultTabController(
                  length: 2,
                  child: Column(
                    children: [
                      const TabBar(
                        tabs: [
                          Tab(text: 'Вкладка A'),
                          Tab(text: 'Вкладка B'),
                        ],
                      ),
                      SizedBox(
                        height: 180,
                        child: TabBarView(
                          children: [
                            for (final name in const ['a', 'b'])
                              ListView.builder(
                                primary: false,
                                key: PageStorageKey<String>('tab_$name'),
                                itemCount: 40,
                                itemBuilder: (context, index) => ListTile(
                                  dense: true,
                                  title: Text(
                                    'Вкладка $name · строка ${index + 1}',
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _section(
                '42. Десять горизонтальных подборок с отдельным скроллом',
                SizedBox(
                  height: 390,
                  child: ListView.builder(
                    primary: false,
                    itemCount: 10,
                    itemBuilder: (context, row) => Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Подборка ${row + 1}',
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        SizedBox(
                          height: 74,
                          child: ListView.builder(
                            key: PageStorageKey<String>('carousel_$row'),
                            scrollDirection: Axis.horizontal,
                            itemCount: 20,
                            itemBuilder: (context, index) => Container(
                              width: 94,
                              margin: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: Colors.indigo.shade100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(child: Text('Фильм ${index + 1}')),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              _section(
                '43. Очистка PageStorage при выходе',
                Row(
                  children: [
                    const Expanded(child: Text('Сбрасывает позиции всех лент')),
                    FilledButton.tonal(
                      onPressed: _logout,
                      child: const Text('Выйти'),
                    ),
                  ],
                ),
              ),
              _section(
                '44. Сохранение раскрытых категорий',
                Column(
                  children: [
                    for (final category in const [
                      'Электроника',
                      'Одежда',
                      'Книги',
                    ])
                      ExpansionTile(
                        key: PageStorageKey<String>('category_$category'),
                        title: Text(category),
                        children: const [
                          ListTile(title: Text('Подкатегория 1')),
                          ListTile(title: Text('Подкатегория 2')),
                        ],
                      ),
                  ],
                ),
              ),
              _section(
                '45. Кэш фильтров в диалоговом окне',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Диапазон: $_minPrice–$_maxPrice ₽'),
                    OutlinedButton(
                      onPressed: _showFilters,
                      child: const Text('Открыть фильтры'),
                    ),
                  ],
                ),
              ),
              _section(
                '46. Сравнение ValueKey, GlobalKey и UniqueKey в списке из 1000 элементов',
                Column(
                  children: [
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 0, label: Text('ValueKey')),
                        ButtonSegment(value: 1, label: Text('GlobalKey')),
                        ButtonSegment(value: 2, label: Text('UniqueKey')),
                      ],
                      selected: {_rowKeyMode},
                      onSelectionChanged: (value) =>
                          _changeRowKeyStrategy(value.first),
                    ),
                    Text(_frameStats),
                    SizedBox(
                      height: 270,
                      child: ListView.builder(
                        primary: false,
                        itemCount: 1000,
                        itemBuilder: (context, index) => ListTile(
                          key: switch (_rowKeyMode) {
                            1 => _rowGlobalKeys.putIfAbsent(
                              index,
                              () => GlobalKey(),
                            ),
                            2 => UniqueKey(),
                            _ => ValueKey('row_$index'),
                          },
                          dense: true,
                          title: Text('Элемент ${index + 1}'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _section(
                '47. KeyedSubtree вокруг внешнего виджета',
                Column(
                  children: [
                    DropdownButton<String>(
                      value: _thirdPartyMode,
                      items: const ['Карта', 'График', 'Плеер']
                          .map(
                            (value) => DropdownMenuItem(
                              value: value,
                              child: Text(value),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setState(() => _thirdPartyMode = value ?? 'Карта'),
                    ),
                    KeyedSubtree(
                      key: ValueKey(_thirdPartyMode),
                      child: Container(
                        height: 80,
                        width: double.infinity,
                        color: Colors.teal.shade50,
                        child: Center(
                          child: Text('Внешний модуль: $_thirdPartyMode'),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              _section(
                '48. Типобезопасная фабрика ключей',
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Пример: ${KeyFactory.forEntity<ProductEntity>('product_42')}',
                    ),
                    const Text('Ключ включает тип сущности и составной ID.'),
                  ],
                ),
              ),
              _section(
                '49. Поиск кнопки оформления по ключу',
                FilledButton(
                  key: const ValueKey('btn_checkout'),
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Заказ оформлен')),
                  ),
                  child: const Text('Оформить заказ'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductEntity {}
