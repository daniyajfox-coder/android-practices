import 'package:material_ui/material_ui.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _bucket = PageStorageBucket();
  final _dashboards = <int, List<_DashboardCardData>>{
    0: [
      _DashboardCardData('sales', 'Продажи'),
      _DashboardCardData('visitors', 'Посетители'),
      _DashboardCardData('orders', 'Заказы'),
    ],
    1: [
      _DashboardCardData('returns', 'Возвраты'),
      _DashboardCardData('conversion', 'Конверсия'),
      _DashboardCardData('revenue', 'Выручка'),
    ],
  };

  List<_DashboardCardData> get _cards => _dashboards[_dashboardIndex]!;
  final Map<String, GlobalKey<_AnalyticsCardState>> _cardKeys = {};
  String? _expandedId;
  int _dashboardIndex = 0;

  GlobalKey<_AnalyticsCardState> _keyFor(String id) {
    return _cardKeys.putIfAbsent(id, () => GlobalKey<_AnalyticsCardState>());
  }

  void _addCard() {
    final id =
        'dashboard_${_dashboardIndex}_metric_${DateTime.now().microsecondsSinceEpoch}';
    setState(
      () =>
          _cards.add(_DashboardCardData(id, 'Показатель ${_cards.length + 1}')),
    );
  }

  void _removeCard(String id) {
    setState(() {
      _cards.removeWhere((card) => card.id == id);
      _cardKeys.remove(id);
      if (_expandedId == id) _expandedId = null;
    });
  }

  void _reorderCards(int oldIndex, int newIndex) {
    setState(() {
      final card = _cards.removeAt(oldIndex);
      _cards.insert(newIndex, card);
    });
  }

  Widget _buildAnalyticsCard(_DashboardCardData data, {bool expanded = false}) {
    return _AnalyticsCard(
      key: _keyFor(data.id),
      data: data,
      expanded: expanded,
      onExpand: () => setState(() => _expandedId = data.id),
      onCollapse: () => setState(() => _expandedId = null),
      onRemove: () => _removeCard(data.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    _DashboardCardData? expandedCard;
    for (final card in _cards) {
      if (card.id == _expandedId) expandedCard = card;
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _expandedId == null ? 'Конструктор дашборда' : 'Развёрнутая карточка',
        ),
        leading: _expandedId == null
            ? null
            : IconButton(
                onPressed: () => setState(() => _expandedId = null),
                icon: const Icon(Icons.arrow_back),
              ),
        actions: [
          if (_expandedId == null)
            IconButton(
              onPressed: _addCard,
              tooltip: 'Добавить карточку',
              icon: const Icon(Icons.add),
            ),
        ],
      ),
      body: PageStorage(
        bucket: _bucket,
        child: Column(
          children: [
            if (_expandedId == null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                child: SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Дашборд 1')),
                    ButtonSegment(value: 1, label: Text('Дашборд 2')),
                  ],
                  selected: {_dashboardIndex},
                  onSelectionChanged: (value) => setState(() {
                    _dashboardIndex = value.first;
                    _expandedId = null;
                  }),
                ),
              ),
            Expanded(
              child: expandedCard != null
                  ? SingleChildScrollView(
                      key: PageStorageKey<String>(
                        'dashboard_expanded_$_expandedId',
                      ),
                      padding: const EdgeInsets.all(12),
                      child: _buildAnalyticsCard(expandedCard, expanded: true),
                    )
                  : ReorderableListView.builder(
                      key: PageStorageKey<String>(
                        'dashboard_scroll_$_dashboardIndex',
                      ),
                      padding: const EdgeInsets.all(12),
                      itemCount: _cards.length,
                      onReorderItem: _reorderCards,
                      itemBuilder: (context, index) {
                        final card = _cards[index];
                        return Card(
                          key: ValueKey(card.id),
                          margin: const EdgeInsets.only(bottom: 10),
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.drag_handle),
                                    Expanded(
                                      child: Text(
                                        card.title,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                    ),
                                  ],
                                ),
                                _buildAnalyticsCard(card),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            if (_expandedId == null)
              Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton.icon(
                  onPressed: _addCard,
                  icon: const Icon(Icons.add),
                  label: const Text('Добавить карточку'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DashboardCardData {
  _DashboardCardData(this.id, this.title);
  final String id;
  final String title;
}

class _AnalyticsCard extends StatefulWidget {
  const _AnalyticsCard({
    super.key,
    required this.data,
    required this.expanded,
    required this.onExpand,
    required this.onCollapse,
    required this.onRemove,
  });

  final _DashboardCardData data;
  final bool expanded;
  final VoidCallback onExpand;
  final VoidCallback onCollapse;
  final VoidCallback onRemove;

  @override
  State<_AnalyticsCard> createState() => _AnalyticsCardState();
}

class _AnalyticsCardState extends State<_AnalyticsCard>
    with AutomaticKeepAliveClientMixin<_AnalyticsCard> {
  String _period = 'День';

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final values = switch (_period) {
      'Неделя' => const [6.0, 3.0, 8.0, 5.0, 9.0, 7.0, 4.0],
      'Месяц' => const [3.0, 7.0, 4.0, 9.0, 6.0, 8.0, 5.0],
      _ => const [4.0, 8.0, 5.0, 7.0, 3.0, 9.0, 6.0],
    };
    return Card(
      color: widget.expanded ? Colors.indigo.shade50 : null,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.data.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: widget.expanded ? 'Свернуть' : 'Развернуть',
                  onPressed: widget.expanded
                      ? widget.onCollapse
                      : widget.onExpand,
                  icon: Icon(
                    widget.expanded
                        ? Icons.close_fullscreen
                        : Icons.open_in_full,
                  ),
                ),
                IconButton(
                  onPressed: widget.onRemove,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'День', label: Text('День')),
                ButtonSegment(value: 'Неделя', label: Text('Неделя')),
                ButtonSegment(value: 'Месяц', label: Text('Месяц')),
              ],
              selected: {_period},
              onSelectionChanged: (value) =>
                  setState(() => _period = value.first),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: widget.expanded ? 220 : 110,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < values.length; i++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: FractionallySizedBox(
                          heightFactor: values[i] / 10,
                          alignment: Alignment.bottomCenter,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Colors.indigo.shade300,
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Text('Период: $_period · состояние сохраняется при раскрытии'),
          ],
        ),
      ),
    );
  }
}
