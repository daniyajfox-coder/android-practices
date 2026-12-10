import 'dart:async';

import 'package:material_ui/material_ui.dart';

class ReparentScreen extends StatefulWidget {
  const ReparentScreen({super.key});

  @override
  State<ReparentScreen> createState() => _ReparentScreenState();
}

class _ReparentScreenState extends State<ReparentScreen> {
  final _playerKey = GlobalKey<_TransferCardState>();
  final _filterKey = GlobalKey<_FilterPanelState>();
  final _editorKey = GlobalKey();
  final _draftKey = GlobalKey();
  final _movingCounterKey = GlobalKey<_PreservedCounterState>();
  final _leftCounterKey = GlobalKey<_PreservedCounterState>();
  final _rightCounterKey = GlobalKey<_PreservedCounterState>();
  final _counterKeys = <int, GlobalKey<_PreservedCounterState>>{
    for (var i = 0; i < 6; i++) i: GlobalKey<_PreservedCounterState>(),
  };
  final _puzzle = <int>[1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 0, 14, 15];
  int _expanded = 0;
  bool _playerAtBottom = false;
  bool _showGrid = false;
  bool _compactLayout = false;
  bool _draftInSecondTab = false;
  bool _counterInColumn = false;
  bool _editorInFooter = false;
  Key _animationKey = UniqueKey();
  Key _resetKey = UniqueKey();
  Key _stopwatchKey = UniqueKey();
  Key _clearFieldKey = UniqueKey();
  Key _videoSessionKey = UniqueKey();
  Timer? _timeout;
  String _timeoutMessage = 'Калькулятор активен';

  @override
  void initState() {
    super.initState();
    _scheduleTimeout();
  }

  @override
  void dispose() {
    _timeout?.cancel();
    super.dispose();
  }

  void _scheduleTimeout() {
    _timeout?.cancel();
    _timeout = Timer(const Duration(minutes: 2), () {
      if (!mounted) return;
      setState(() {
        _resetKey = UniqueKey();
        _timeoutMessage = 'Состояние сброшено по таймауту';
      });
    });
  }

  void _resetTimeout() {
    setState(() => _timeoutMessage = 'Калькулятор активен');
    _scheduleTimeout();
  }

  void _movePuzzle(int index) {
    final emptyIndex = _puzzle.indexOf(0);
    final sameRow = index ~/ 4 == emptyIndex ~/ 4;
    final sameColumn = index % 4 == emptyIndex % 4;
    if ((sameRow && (index - emptyIndex).abs() == 1) ||
        (sameColumn && (index - emptyIndex).abs() == 4)) {
      setState(() {
        _puzzle[emptyIndex] = _puzzle[index];
        _puzzle[index] = 0;
      });
    }
  }

  bool get _puzzleSolved => List<int>.generate(
    16,
    (index) => (index + 1) % 16,
  ).asMap().entries.every((entry) => _puzzle[entry.key] == entry.value);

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
    return Scaffold(
      appBar: AppBar(title: const Text('Reparenting и UniqueKey')),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(12),
            children: [
              _section(
                '31. Перемещение плеера с сохранением состояния',
                Column(
                  children: [
                    if (!_playerAtBottom) TransferCard(key: _playerKey),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: () =>
                          setState(() => _playerAtBottom = !_playerAtBottom),
                      child: const Text('Переместить плеер'),
                    ),
                    if (_playerAtBottom) TransferCard(key: _playerKey),
                  ],
                ),
              ),
              _section(
                '32. Адаптивная перестройка фильтров',
                Column(
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('Панель')),
                        ButtonSegment(value: true, label: Text('Шторка')),
                      ],
                      selected: {_compactLayout},
                      onSelectionChanged: (value) =>
                          setState(() => _compactLayout = value.first),
                    ),
                    if (!_compactLayout) FilterPanel(key: _filterKey),
                    if (_compactLayout)
                      const Text('Фильтры находятся в нижней шторке'),
                  ],
                ),
              ),
              _section(
                '33. Hero — переход обложки книги',
                InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const _BookDetailsScreen(),
                    ),
                  ),
                  child: const Hero(
                    tag: 'book_cover',
                    child: SizedBox(
                      height: 90,
                      width: 70,
                      child: ColoredBox(
                        color: Colors.deepPurple,
                        child: Icon(
                          Icons.menu_book,
                          color: Colors.white,
                          size: 42,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              _section(
                '34. ListView / GridView с сохранением состояния',
                Column(
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Режим сетки'),
                      value: _showGrid,
                      onChanged: (value) => setState(() => _showGrid = value),
                    ),
                    SizedBox(
                      height: 230,
                      child: _showGrid
                          ? GridView.count(
                              primary: false,
                              crossAxisCount: 3,
                              children: [
                                for (var i = 0; i < 6; i++) _counterCard(i),
                              ],
                            )
                          : ListView(
                              primary: false,
                              children: [
                                for (var i = 0; i < 6; i++) _counterCard(i),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
              _section(
                '35. Сброс формы по таймауту',
                Column(
                  children: [
                    Text(_timeoutMessage),
                    _TimeoutCalculator(
                      key: _resetKey,
                      onActivity: _resetTimeout,
                    ),
                    TextButton(
                      onPressed: _resetTimeout,
                      child: const Text('Продлить сессию'),
                    ),
                  ],
                ),
              ),
              _section(
                '36. Перемещение активного редактора',
                Column(
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('Лента')),
                        ButtonSegment(
                          value: true,
                          label: Text('Закреплённый футер'),
                        ),
                      ],
                      selected: {_editorInFooter},
                      onSelectionChanged: (value) =>
                          setState(() => _editorInFooter = value.first),
                    ),
                    if (!_editorInFooter)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        color: Colors.indigo.shade50,
                        child: TextField(
                          key: _editorKey,
                          decoration: const InputDecoration(
                            labelText: 'Черновик комментария',
                          ),
                        ),
                      ),
                    if (_editorInFooter)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        color: Colors.teal.shade50,
                        alignment: Alignment.bottomCenter,
                        child: TextField(
                          key: _editorKey,
                          decoration: const InputDecoration(
                            labelText: 'Закреплённый черновик',
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              _section(
                '37. Пятнашки 4 × 4 с ValueKey',
                Column(
                  children: [
                    GridView.builder(
                      primary: false,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: 16,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            crossAxisSpacing: 4,
                            mainAxisSpacing: 4,
                          ),
                      itemBuilder: (context, index) {
                        final value = _puzzle[index];
                        return InkWell(
                          key: ValueKey('tile_$value'),
                          onTap: () => _movePuzzle(index),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: value == 0
                                  ? Colors.grey.shade200
                                  : Colors.indigo.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Center(
                              child: Text(
                                value == 0 ? '' : '$value',
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    Text(
                      _puzzleSolved
                          ? 'Победа!'
                          : 'Передвигайте соседние костяшки',
                    ),
                  ],
                ),
              ),
              _section(
                '38. Перезапуск анимации с UniqueKey',
                Column(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() => _animationKey = UniqueKey()),
                      child: SizedBox(
                        height: 90,
                        child: Center(
                          child: AnimatedSwitcher(
                            duration: const Duration(seconds: 2),
                            transitionBuilder: (child, animation) =>
                                RotationTransition(
                                  turns: animation,
                                  child: child,
                                ),
                            child: Icon(
                              Icons.celebration,
                              key: _animationKey,
                              size: 48,
                              color: Colors.deepOrange,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const Text('Касание запускает новую анимационную сессию'),
                  ],
                ),
              ),
              _section(
                'Дополнительно. Принудительный сброс через UniqueKey',
                Column(
                  children: [
                    _StopwatchDemo(key: _stopwatchKey),
                    TextButton(
                      onPressed: () =>
                          setState(() => _stopwatchKey = UniqueKey()),
                      child: const Text('Сбросить секундомер'),
                    ),
                    TextField(
                      key: _clearFieldKey,
                      decoration: const InputDecoration(
                        labelText: 'Поле без контроллера',
                      ),
                    ),
                    TextButton(
                      onPressed: () =>
                          setState(() => _clearFieldKey = UniqueKey()),
                      child: const Text('Очистить заменой ключа'),
                    ),
                    _VideoSession(key: _videoSessionKey),
                    TextButton(
                      onPressed: () =>
                          setState(() => _videoSessionKey = UniqueKey()),
                      child: const Text('Перезапустить видеосессию'),
                    ),
                  ],
                ),
              ),
              _section(
                '39. Слайдер сравнения двух интерактивных экранов',
                Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          flex: 25 + _expanded ~/ 2,
                          child: PreservedCounter(
                            key: _leftCounterKey,
                            title: 'Экран A',
                            onChanged: () => setState(() {}),
                          ),
                        ),
                        Expanded(
                          flex: 75 - _expanded ~/ 2,
                          child: PreservedCounter(
                            key: _rightCounterKey,
                            title: 'Экран B',
                            onChanged: () => setState(() {}),
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _expanded.toDouble(),
                      min: 0,
                      max: 100,
                      onChanged: (value) =>
                          setState(() => _expanded = value.round()),
                    ),
                    Text(
                      'Разделение: $_expanded% · A: ${_leftCounterKey.currentState?.count ?? 0} · B: ${_rightCounterKey.currentState?.count ?? 0}',
                    ),
                  ],
                ),
              ),
              _section(
                'Дополнительно. Счётчик между Row и Column',
                Column(
                  children: [
                    FilledButton(
                      onPressed: () =>
                          setState(() => _counterInColumn = !_counterInColumn),
                      child: const Text('Переместить счётчик'),
                    ),
                    if (!_counterInColumn)
                      Row(
                        children: [
                          Expanded(
                            child: PreservedCounter(
                              key: _movingCounterKey,
                              title: 'Счётчик в строке',
                            ),
                          ),
                        ],
                      ),
                    if (_counterInColumn)
                      Column(
                        children: [
                          PreservedCounter(
                            key: _movingCounterKey,
                            title: 'Счётчик в колонке',
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              _section(
                '40. Перенос черновика между вкладками',
                Column(
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('Вкладка 1')),
                        ButtonSegment(value: true, label: Text('Вкладка 2')),
                      ],
                      selected: {_draftInSecondTab},
                      onSelectionChanged: (value) =>
                          setState(() => _draftInSecondTab = value.first),
                    ),
                    if (!_draftInSecondTab)
                      Card(
                        color: Colors.indigo.shade50,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: TextField(
                            key: _draftKey,
                            decoration: const InputDecoration(
                              labelText: 'Черновик вкладки 1',
                            ),
                          ),
                        ),
                      ),
                    if (_draftInSecondTab)
                      Align(
                        alignment: Alignment.centerRight,
                        child: Card(
                          color: Colors.teal.shade50,
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: TextField(
                              key: _draftKey,
                              decoration: const InputDecoration(
                                labelText: 'Закреплённый черновик вкладки 2',
                              ),
                            ),
                          ),
                        ),
                      ),
                    Text('Активная вкладка: ${_draftInSecondTab ? 2 : 1}'),
                  ],
                ),
              ),
            ],
          ),
          if (_compactLayout)
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: Material(
                elevation: 12,
                color: Theme.of(context).colorScheme.surface,
                borderRadius: BorderRadius.circular(16),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: FilterPanel(
                    key: _filterKey,
                    onDone: () => setState(() => _compactLayout = false),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _counterCard(int index) {
    return PreservedCounter(
      key: _counterKeys[index],
      title: 'Карточка ${index + 1}',
    );
  }
}

class TransferCard extends StatefulWidget {
  const TransferCard({super.key});

  @override
  State<TransferCard> createState() => _TransferCardState();
}

class _TransferCardState extends State<TransferCard> {
  int _seconds = 0;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black87,
      child: ListTile(
        leading: const Icon(Icons.play_circle, color: Colors.white),
        title: Text(
          'Сессия плеера: $_seconds',
          style: const TextStyle(color: Colors.white),
        ),
        trailing: IconButton(
          onPressed: () => setState(() => _seconds++),
          icon: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }
}

class FilterPanel extends StatefulWidget {
  const FilterPanel({super.key, this.onDone});
  final VoidCallback? onDone;

  @override
  State<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<FilterPanel> {
  bool _available = true;
  bool _discount = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CheckboxListTile(
          value: _available,
          title: const Text('В наличии'),
          onChanged: (value) => setState(() => _available = value ?? false),
        ),
        CheckboxListTile(
          value: _discount,
          title: const Text('Со скидкой'),
          onChanged: (value) => setState(() => _discount = value ?? false),
        ),
        if (widget.onDone != null)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: widget.onDone,
              child: const Text('Готово'),
            ),
          ),
      ],
    );
  }
}

class PreservedCounter extends StatefulWidget {
  const PreservedCounter({super.key, required this.title, this.onChanged});
  final String title;
  final VoidCallback? onChanged;

  @override
  State<PreservedCounter> createState() => _PreservedCounterState();
}

class _PreservedCounterState extends State<PreservedCounter>
    with AutomaticKeepAliveClientMixin<PreservedCounter> {
  int _count = 0;

  int get count => _count;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            Text(widget.title),
            Text('$_count'),
            IconButton(
              onPressed: () {
                setState(() => _count++);
                widget.onChanged?.call();
              },
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeoutCalculator extends StatefulWidget {
  const _TimeoutCalculator({super.key, required this.onActivity});
  final VoidCallback onActivity;

  @override
  State<_TimeoutCalculator> createState() => _TimeoutCalculatorState();
}

class _TimeoutCalculatorState extends State<_TimeoutCalculator> {
  @override
  Widget build(BuildContext context) {
    return TextField(
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'Сумма кредита'),
      onChanged: (_) => widget.onActivity(),
    );
  }
}

class _StopwatchDemo extends StatefulWidget {
  const _StopwatchDemo({super.key});

  @override
  State<_StopwatchDemo> createState() => _StopwatchDemoState();
}

class _StopwatchDemoState extends State<_StopwatchDemo> {
  late final Timer _timer;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Text('Секундомер: $_seconds сек');
}

class _BookDetailsScreen extends StatelessWidget {
  const _BookDetailsScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Книга')),
      body: const Center(
        child: Hero(
          tag: 'book_cover',
          child: SizedBox(
            height: 230,
            width: 170,
            child: ColoredBox(
              color: Colors.deepPurple,
              child: Icon(Icons.menu_book, color: Colors.white, size: 90),
            ),
          ),
        ),
      ),
    );
  }
}

class _VideoSession extends StatefulWidget {
  const _VideoSession({super.key});

  @override
  State<_VideoSession> createState() => _VideoSessionState();
}

class _VideoSessionState extends State<_VideoSession> {
  int _seconds = 0;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.video_library_outlined),
      title: const Text('Локальная видеосессия'),
      subtitle: Text('Сессия: $_seconds сек'),
      trailing: IconButton(
        onPressed: () => setState(() => _seconds++),
        icon: const Icon(Icons.add),
      ),
    );
  }
}
