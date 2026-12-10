import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../models/practice_models.dart';

class ReorderTasks extends StatefulWidget {
  const ReorderTasks({super.key});

  @override
  State<ReorderTasks> createState() => _ReorderTasksState();
}

class _ReorderTasksState extends State<ReorderTasks> {
  final List<TodoTask> _tasks = [
    const TodoTask(id: 1, title: 'Изучить Widget Tree'),
    const TodoTask(id: 2, title: 'Проверить Element Tree'),
    const TodoTask(id: 3, title: 'Создать RenderObject'),
  ];

  void _reorder(int oldIndex, int newIndex) {
    setState(() {
      final task = _tasks.removeAt(oldIndex);
      _tasks.insert(newIndex, task);
    });
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 174,
      child: ReorderableListView.builder(
        itemCount: _tasks.length,
        onReorderItem: _reorder,
        itemBuilder: (context, index) {
          final task = _tasks[index];
          return ListTile(
            key: ValueKey(task.id),
            leading: const Icon(Icons.drag_handle),
            title: Text(task.title),
          );
        },
      ),
    );
  }
}

class DismissibleTasks extends StatefulWidget {
  const DismissibleTasks({super.key});

  @override
  State<DismissibleTasks> createState() => _DismissibleTasksState();
}

class _DismissibleTasksState extends State<DismissibleTasks> {
  final List<TodoTask> _tasks = [
    const TodoTask(id: 10, title: 'Оплатить интернет'),
    const TodoTask(id: 11, title: 'Купить продукты'),
    const TodoTask(id: 12, title: 'Позвонить курьеру'),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: _tasks
          .map(
            (task) => Dismissible(
              key: ValueKey(task.id),
              background: Container(
                color: Colors.red.shade100,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.only(left: 18),
                child: const Icon(Icons.delete),
              ),
              onDismissed: (_) => setState(
                () => _tasks.removeWhere((item) => item.id == task.id),
              ),
              child: ListTile(
                title: Text(task.title),
                leading: const Icon(Icons.check_circle_outline),
              ),
            ),
          )
          .toList(),
    );
  }
}

class FiveFieldResetForm extends StatefulWidget {
  const FiveFieldResetForm({super.key});

  @override
  State<FiveFieldResetForm> createState() => _FiveFieldResetFormState();
}

class _FiveFieldResetFormState extends State<FiveFieldResetForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        children: [
          for (var index = 1; index <= 5; index++)
            TextFormField(
              decoration: InputDecoration(labelText: 'Поле $index'),
            ),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => _formKey.currentState?.reset(),
              child: const Text('Очистить пять полей'),
            ),
          ),
        ],
      ),
    );
  }
}

class ScrollStorageTabs extends StatelessWidget {
  const ScrollStorageTabs({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: SizedBox(
        height: 230,
        child: Column(
          children: [
            const TabBar(
              tabs: [
                Tab(text: 'Новости'),
                Tab(text: 'Статьи'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  ListView.builder(
                    key: const PageStorageKey<String>('news-scroll'),
                    itemCount: 20,
                    itemBuilder: (context, index) =>
                        ListTile(title: Text('Новость ${index + 1}')),
                  ),
                  ListView.builder(
                    key: const PageStorageKey<String>('articles-scroll'),
                    itemCount: 20,
                    itemBuilder: (context, index) =>
                        ListTile(title: Text('Статья ${index + 1}')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SwitchIconDemo extends StatefulWidget {
  const SwitchIconDemo({super.key});

  @override
  State<SwitchIconDemo> createState() => _SwitchIconDemoState();
}

class _SwitchIconDemoState extends State<SwitchIconDemo> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('AnimatedSwitcher'),
        IconButton(
          onPressed: () => setState(() => _active = !_active),
          icon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Icon(
              _active ? Icons.lightbulb : Icons.lightbulb_outline,
              key: ValueKey(_active),
              color: Colors.amber,
              size: 30,
            ),
          ),
        ),
      ],
    );
  }
}

class ObjectKeyCatalog extends StatefulWidget {
  const ObjectKeyCatalog({super.key});

  @override
  State<ObjectKeyCatalog> createState() => _ObjectKeyCatalogState();
}

class _ObjectKeyCatalogState extends State<ObjectKeyCatalog> {
  final List<CatalogRecord> _records = [
    const CatalogRecord(name: 'Планшет', price: 24000),
    const CatalogRecord(name: 'Наушники', price: 8500),
  ];

  void _swapRecords() {
    setState(() {
      final first = _records.removeAt(0);
      _records.add(first);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TextButton(
          onPressed: _swapRecords,
          child: const Text('Поменять записи'),
        ),
        ..._records.map(
          (record) =>
              _CatalogRecordTile(key: ObjectKey(record), record: record),
        ),
      ],
    );
  }
}

class _CatalogRecordTile extends StatefulWidget {
  const _CatalogRecordTile({super.key, required this.record});

  final CatalogRecord record;

  @override
  State<_CatalogRecordTile> createState() => _CatalogRecordTileState();
}

class _CatalogRecordTileState extends State<_CatalogRecordTile> {
  bool _selected = false;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      value: _selected,
      onChanged: (value) => setState(() => _selected = value ?? false),
      title: Text(widget.record.name),
      subtitle: Text('${widget.record.price} ₽'),
      controlAffinity: ListTileControlAffinity.leading,
    );
  }
}

class CalculatorResetDemo extends StatelessWidget {
  const CalculatorResetDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        builder: (context) => const _CalculatorModal(),
      ),
      child: const Text('Открыть калькулятор в BottomSheet'),
    );
  }
}

class TimerResetDemo extends StatelessWidget {
  const TimerResetDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        builder: (context) => const _TimerResetSheet(),
      ),
      child: const Text('Открыть секундомер'),
    );
  }
}

class _TimerResetSheet extends StatefulWidget {
  const _TimerResetSheet();

  @override
  State<_TimerResetSheet> createState() => _TimerResetSheetState();
}

class _TimerResetSheetState extends State<_TimerResetSheet> {
  UniqueKey _timerKey = UniqueKey();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _KeyedStopwatch(key: _timerKey),
          TextButton(
            onPressed: () => setState(() => _timerKey = UniqueKey()),
            child: const Text('Сбросить через UniqueKey'),
          ),
        ],
      ),
    );
  }
}

class _KeyedStopwatch extends StatefulWidget {
  const _KeyedStopwatch({super.key});

  @override
  State<_KeyedStopwatch> createState() => _KeyedStopwatchState();
}

class _KeyedStopwatchState extends State<_KeyedStopwatch> {
  Timer? _timer;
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
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      'Секундомер: $_seconds с',
      style: Theme.of(context).textTheme.titleLarge,
    );
  }
}

class _CalculatorModal extends StatefulWidget {
  const _CalculatorModal();

  @override
  State<_CalculatorModal> createState() => _CalculatorModalState();
}

class _CalculatorModalState extends State<_CalculatorModal> {
  UniqueKey _key = UniqueKey();

  @override
  Widget build(BuildContext context) {
    return StatefulBuilder(
      builder: (context, updateModal) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _CalculatorCounter(key: _key),
            OutlinedButton(
              onPressed: () => updateModal(() => _key = UniqueKey()),
              child: const Text('Сбросить состояние через UniqueKey'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalculatorCounter extends StatefulWidget {
  const _CalculatorCounter({super.key});

  @override
  State<_CalculatorCounter> createState() => _CalculatorCounterState();
}

class _CalculatorCounterState extends State<_CalculatorCounter> {
  int _value = 0;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: () => setState(() => _value--),
          icon: const Icon(Icons.remove),
        ),
        Text('Значение: $_value'),
        IconButton(
          onPressed: () => setState(() => _value++),
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}

class MeasuredCard extends StatefulWidget {
  const MeasuredCard({super.key});

  @override
  State<MeasuredCard> createState() => _MeasuredCardState();
}

class _MeasuredCardState extends State<MeasuredCard> {
  final GlobalKey _cardKey = GlobalKey();
  double? _height;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          key: _cardKey,
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.indigo.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Text('Карточка с измеряемой высотой'),
        ),
        TextButton(
          onPressed: () {
            final height = _cardKey.currentContext?.size?.height;
            final pixelRatio = MediaQuery.devicePixelRatioOf(context);
            if (height != null) setState(() => _height = height * pixelRatio);
          },
          child: const Text('Измерить высоту'),
        ),
        Text(
          _height == null
              ? 'Размер еще не измерен'
              : 'Высота: ${_height!.toStringAsFixed(1)} физических px',
        ),
      ],
    );
  }
}

class DistinctGlobalKeys extends StatefulWidget {
  const DistinctGlobalKeys({super.key});

  @override
  State<DistinctGlobalKeys> createState() => _DistinctGlobalKeysState();
}

class _DistinctGlobalKeysState extends State<DistinctGlobalKeys> {
  final GlobalKey<FormState> _firstKey = GlobalKey<FormState>();
  final GlobalKey<FormState> _secondKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Form(
          key: _firstKey,
          child: TextFormField(
            decoration: const InputDecoration(labelText: 'Форма 1'),
          ),
        ),
        Form(
          key: _secondKey,
          child: TextFormField(
            decoration: const InputDecoration(labelText: 'Форма 2'),
          ),
        ),
      ],
    );
  }
}

class MovablePlayerDemo extends StatefulWidget {
  const MovablePlayerDemo({super.key});

  @override
  State<MovablePlayerDemo> createState() => _MovablePlayerDemoState();
}

class _MovablePlayerDemoState extends State<MovablePlayerDemo> {
  final GlobalKey<_VideoPreviewState> _playerKey =
      GlobalKey<_VideoPreviewState>();
  bool _floating = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(child: _playerSlot(!_floating)),
            const SizedBox(width: 8),
            Expanded(child: _playerSlot(_floating)),
          ],
        ),
        TextButton(
          onPressed: () => setState(() => _floating = !_floating),
          child: Text(
            _floating
                ? 'Вернуть в основной экран'
                : 'Переместить в плавающее окно',
          ),
        ),
      ],
    );
  }

  Widget _playerSlot(bool containsPlayer) {
    return Container(
      height: 112,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(12),
      ),
      child: containsPlayer
          ? _VideoPreview(key: _playerKey)
          : const Text('Пустой контейнер'),
    );
  }
}

class _VideoPreview extends StatefulWidget {
  const _VideoPreview({super.key});

  @override
  State<_VideoPreview> createState() => _VideoPreviewState();
}

class _VideoPreviewState extends State<_VideoPreview> {
  Timer? _timer;
  int _seconds = 0;
  bool _playing = false;

  void _togglePlayback() {
    if (_playing) {
      _timer?.cancel();
      _timer = null;
      setState(() => _playing = false);
      return;
    }
    setState(() => _playing = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          onPressed: _togglePlayback,
          icon: Icon(
            _playing ? Icons.pause_circle : Icons.play_circle_fill,
            size: 34,
          ),
        ),
        Text('Видео $_seconds с'),
      ],
    );
  }
}

class ColorKeyExperiment extends StatefulWidget {
  const ColorKeyExperiment({super.key});

  @override
  State<ColorKeyExperiment> createState() => _ColorKeyExperimentState();
}

class _ColorKeyExperimentState extends State<ColorKeyExperiment> {
  final List<String> _plain = ['A', 'B'];
  final List<String> _keyed = ['A', 'B'];

  void _swap(List<String> values) {
    setState(() {
      final first = values[0];
      values[0] = values[1];
      values[1] = first;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Без ключей: цвет остается на позиции'),
        Row(
          children: _plain
              .map((label) => Expanded(child: _ColorStateTile(label: label)))
              .toList(),
        ),
        TextButton(
          onPressed: () => _swap(_plain),
          child: const Text('Поменять без ключей'),
        ),
        const Text('С ValueKey: цвет следует за элементом'),
        Row(
          children: _keyed
              .map(
                (label) => Expanded(
                  key: ValueKey(label),
                  child: _ColorStateTile(label: label),
                ),
              )
              .toList(),
        ),
        TextButton(
          onPressed: () => _swap(_keyed),
          child: const Text('Поменять с ключами'),
        ),
      ],
    );
  }
}

class _ColorStateTile extends StatefulWidget {
  const _ColorStateTile({required this.label});

  final String label;

  @override
  State<_ColorStateTile> createState() => _ColorStateTileState();
}

class _ColorStateTileState extends State<_ColorStateTile> {
  static int _nextColor = 0;
  late final Color _color;

  @override
  void initState() {
    super.initState();
    _color = Colors.primaries[_nextColor++ % Colors.primaries.length];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(4),
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        widget.label,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class CoordinateProbe extends StatefulWidget {
  const CoordinateProbe({super.key});

  @override
  State<CoordinateProbe> createState() => _CoordinateProbeState();
}

class _CoordinateProbeState extends State<CoordinateProbe> {
  final GlobalKey _targetKey = GlobalKey();
  Offset? _position;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          key: _targetKey,
          height: 58,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.teal.shade100,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Text('Целевой виджет'),
        ),
        TextButton(
          onPressed: () {
            final renderObject = _targetKey.currentContext?.findRenderObject();
            final pixelRatio = MediaQuery.devicePixelRatioOf(context);
            if (renderObject is RenderBox) {
              setState(
                () => _position =
                    renderObject.localToGlobal(Offset.zero) * pixelRatio,
              );
            }
          },
          child: const Text('Найти глобальные координаты'),
        ),
        Text(
          _position == null
              ? 'Координаты не измерены'
              : 'X: ${_position!.dx.toStringAsFixed(1)} · Y: ${_position!.dy.toStringAsFixed(1)} физических px',
        ),
      ],
    );
  }
}
