import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class ListsScreen extends StatefulWidget {
  const ListsScreen({super.key});

  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> {
  final _searchController = TextEditingController();
  final _animatedKey = GlobalKey<AnimatedListState>();
  final _phoneContacts = <_Contact>[
    _Contact('c1', 'Анна'),
    _Contact('c2', 'Иван'),
    _Contact('c3', 'Мария'),
  ];
  final _shopping = <_ShoppingItem>[
    _ShoppingItem('milk', 'Молоко'),
    _ShoppingItem('bread', 'Хлеб'),
    _ShoppingItem('tea', 'Чай'),
    _ShoppingItem('fruit', 'Фрукты'),
  ];
  final _objectTasks = <_ObjectTask>[
    _ObjectTask('Документы'),
    _ObjectTask('Покупки'),
    _ObjectTask('Учёба'),
  ];
  final _timers = <_TimerEntry>[
    _TimerEntry('t1', 'Секундомер A'),
    _TimerEntry('t2', 'Секундомер B'),
    _TimerEntry('t3', 'Секундомер C'),
  ];
  final _products = <_ProductEntry>[
    _ProductEntry('p1', 'Наушники', 2490, 4),
    _ProductEntry('p2', 'Клавиатура', 3990, 5),
    _ProductEntry('p3', 'Мышь', 1590, 3),
    _ProductEntry('p4', 'Монитор', 12990, 4),
  ];
  final _colors = <_ColorEntry>[
    _ColorEntry('blue', Colors.blue),
    _ColorEntry('amber', Colors.amber),
    _ColorEntry('pink', Colors.pink),
    _ColorEntry('teal', Colors.teal),
  ];
  final _tracks = <String>[
    'Северный ветер',
    'Город',
    'Тихий вечер',
    'Пульс',
    'Маяк',
  ];
  final _workTasks = <_KanbanTask>[
    _KanbanTask('k1', 'Сверстать экран'),
    _KanbanTask('k2', 'Проверить ключи'),
  ];
  final _doneTasks = <_KanbanTask>[_KanbanTask('k3', 'Создать проект')];
  final _emails = <String>[
    'Письмо от команды',
    'Счёт за подписку',
    'Новости проекта',
  ];
  final _catalog = <_CatalogItem>[
    _CatalogItem('i1', 'Планшет', 16000, 4.2, 3),
    _CatalogItem('i2', 'Телефон', 24000, 4.8, 5),
    _CatalogItem('i3', 'Часы', 8000, 4.5, 4),
    _CatalogItem('i4', 'Колонка', 5000, 4.1, 2),
  ];
  final _animatedItems = <String>['Первый элемент', 'Второй элемент'];
  final _messages = <String>[
    'Новое сообщение',
    'Вы получили файл',
    'Встречаемся завтра',
  ];
  final _chatController = TextEditingController();
  final _chatFocusNode = FocusNode();
  final _chatInputKey = GlobalKey();
  final _sampleNames = <String>['Сигнал 1', 'Сигнал 2'];
  final Map<String, double> _audioProgress = {
    'Сигнал 1': 0.2,
    'Сигнал 2': 0.65,
  };
  final _inventory = <_InventoryEntry>[
    for (var i = 1; i <= 8; i++) _InventoryEntry('stock_$i', 'Позиция $i'),
  ];
  final Set<String> _selectedInventory = {};
  final _dashboardTiles = <String>[
    'Продажи',
    'Заказы',
    'Клиенты',
    'Склад',
    'Доход',
    'Расход',
  ];
  final _categories = <_CategoryNode>[
    _CategoryNode('Электроника', ['Телефоны', 'Компьютеры']),
    _CategoryNode('Дом', ['Мебель', 'Посуда']),
    _CategoryNode('Книги', ['Учебники', 'Романы']),
  ];
  final _switchValues = <String, bool>{'news': true, 'purchases': false};
  final _promoTitles = <String>[
    'Новая коллекция',
    'Скидки недели',
    'Популярное',
  ];
  final _promoColors = <Color>[Colors.indigo, Colors.teal, Colors.deepOrange];
  final _counterIds = <String>['counter_1'];
  final PageController _promoController = PageController(keepPage: true);
  Timer? _timer;
  String _ratingFilter = '';
  String _shoppingFilter = '';
  String _articleFilter = '';
  String _sortBy = 'Цена';
  String _delivery = 'Курьер';
  String _deliveryAddress = 'Дом';
  bool _englishSwitchLabels = false;
  int _promoIndex = 0;
  int _messagePage = 1;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          for (final entry in _timers) {
            if (entry.running) entry.seconds++;
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _searchController.dispose();
    _chatController.dispose();
    _chatFocusNode.dispose();
    _promoController.dispose();
    super.dispose();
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

  void _removeCheckedShopping() {
    setState(() => _shopping.removeWhere((item) => item.checked));
  }

  void _refreshPromoData() {
    final selectedTitle = _promoTitles[_promoIndex];
    setState(() {
      _promoTitles.add(_promoTitles.removeAt(0));
      _promoColors.add(_promoColors.removeAt(0));
      _promoIndex = _promoTitles.indexOf(selectedTitle);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_promoController.hasClients) {
        _promoController.jumpToPage(_promoIndex);
      }
    });
  }

  void _moveKanban(_KanbanTask task, bool toDone) {
    setState(() {
      if (toDone) {
        _workTasks.removeWhere((item) => item.id == task.id);
        _doneTasks.add(task);
      } else {
        _doneTasks.removeWhere((item) => item.id == task.id);
        _workTasks.add(task);
      }
    });
  }

  void _reorder<T>(List<T> items, int oldIndex, int newIndex) {
    setState(() {
      final item = items.removeAt(oldIndex);
      items.insert(newIndex, item);
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _products
        .where(
          (product) =>
              product.name.toLowerCase().contains(_ratingFilter.toLowerCase()),
        )
        .toList();
    final sortedCatalog = [..._catalog];
    if (_sortBy == 'Цена')
      sortedCatalog.sort((a, b) => a.price.compareTo(b.price));
    if (_sortBy == 'Рейтинг')
      sortedCatalog.sort((a, b) => b.rating.compareTo(a.rating));
    if (_sortBy == 'Новизна')
      sortedCatalog.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      appBar: AppBar(title: const Text('Локальные ключи и списки')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _section(
            'Эксперимент. Перенос состояния без ключа / с ValueKey',
            const _StateBleedDemo(),
          ),
          _section(
            '1. Список покупок — ValueKey и удаление отмеченных',
            Column(
              children: [
                for (final item in _shopping)
                  CheckboxListTile(
                    key: ValueKey(item.id),
                    dense: true,
                    value: item.checked,
                    title: Text(item.title),
                    onChanged: (value) =>
                        setState(() => item.checked = value ?? false),
                  ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _removeCheckedShopping,
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Удалить отмеченные'),
                  ),
                ),
              ],
            ),
          ),
          _section(
            'Демонстрация. ObjectKey — идентичность экземпляра',
            Column(
              children: [
                for (final task in _objectTasks)
                  _ObjectTaskTile(
                    key: ObjectKey(task),
                    task: task,
                    onChanged: () => setState(() => task.done = !task.done),
                  ),
                TextButton(
                  onPressed: () => setState(
                    () => _objectTasks.add(
                      _ObjectTask('Задача ${_objectTasks.length + 1}'),
                    ),
                  ),
                  child: const Text('Добавить объект'),
                ),
              ],
            ),
          ),
          _section(
            '2. Независимые секундомеры и сортировка',
            Column(
              children: [
                for (final timer in [
                  ..._timers,
                ]..sort((a, b) => a.seconds.compareTo(b.seconds)))
                  ListTile(
                    key: ValueKey(timer.id),
                    contentPadding: EdgeInsets.zero,
                    title: Text(timer.title),
                    subtitle: Text('${timer.seconds} сек'),
                    trailing: IconButton(
                      onPressed: () =>
                          setState(() => timer.running = !timer.running),
                      icon: Icon(
                        timer.running ? Icons.pause : Icons.play_arrow,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          _section(
            '3. Поля контактов с устойчивыми ключами',
            Column(
              children: [
                for (final contact in _phoneContacts)
                  _PhoneField(
                    key: ValueKey(contact.id),
                    contact: contact,
                    onDelete: () => setState(
                      () => _phoneContacts.removeWhere(
                        (item) => item.id == contact.id,
                      ),
                    ),
                  ),
                TextButton(
                  onPressed: () => setState(
                    () => _phoneContacts.add(
                      _Contact(
                        'c${DateTime.now().microsecondsSinceEpoch}',
                        'Контакт',
                      ),
                    ),
                  ),
                  child: const Text('Добавить контакт'),
                ),
              ],
            ),
          ),
          _section(
            '4. Рейтинг товаров и фильтрация',
            Column(
              children: [
                TextField(
                  decoration: const InputDecoration(labelText: 'Поиск товара'),
                  onChanged: (value) => setState(() => _ratingFilter = value),
                ),
                for (final product in filteredProducts)
                  _RatingTile(key: ValueKey(product.id), product: product),
              ],
            ),
          ),
          _section(
            '5. Аккордеоны статей с фильтрацией',
            Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: 'Поиск по статьям',
                  ),
                  onChanged: (value) => setState(() => _articleFilter = value),
                ),
                for (final article
                    in const [
                      'Ключи виджетов',
                      'Сверка Element Tree',
                      'Сохранение State',
                    ].where(
                      (article) => article.toLowerCase().contains(
                        _articleFilter.toLowerCase(),
                      ),
                    ))
                  _ArticleTile(key: ValueKey(article), title: article),
              ],
            ),
          ),
          _section(
            '6. Перестановка цветных блоков',
            SizedBox(
              height: 210,
              child: ReorderableListView(
                primary: false,
                onReorderItem: (oldIndex, newIndex) =>
                    _reorder(_colors, oldIndex, newIndex),
                children: [
                  for (var i = 0; i < _colors.length; i++)
                    _AnimatedColorTile(
                      key: ValueKey(_colors[i].id),
                      entry: _colors[i],
                    ),
                ],
              ),
            ),
          ),
          _section(
            '11. Плейлист — ReorderableListView',
            SizedBox(
              height: 250,
              child: ReorderableListView(
                primary: false,
                onReorderItem: (oldIndex, newIndex) =>
                    _reorder(_tracks, oldIndex, newIndex),
                children: [
                  for (var i = 0; i < _tracks.length; i++)
                    ListTile(
                      key: ValueKey(_tracks[i]),
                      leading: const Icon(Icons.music_note),
                      title: Text(_tracks[i]),
                      trailing: const Icon(Icons.drag_handle),
                    ),
                ],
              ),
            ),
          ),
          _section(
            '12. Канбан — перенос карточек между колонками',
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _kanbanColumn('В работе', _workTasks, false)),
                const SizedBox(width: 8),
                Expanded(child: _kanbanColumn('Готово', _doneTasks, true)),
              ],
            ),
          ),
          _section(
            '13. Удаление писем свайпом — Dismissible',
            Column(
              children: [
                for (final email in [..._emails])
                  Dismissible(
                    key: ValueKey(email),
                    onDismissed: (_) => setState(() => _emails.remove(email)),
                    background: Container(
                      color: Colors.red.shade100,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.all(12),
                      child: const Icon(Icons.delete),
                    ),
                    child: ListTile(
                      title: Text(email),
                      leading: const Icon(Icons.mail_outline),
                    ),
                  ),
              ],
            ),
          ),
          _section(
            '14. Пакетное удаление пяти выбранных строк',
            Column(
              children: [
                for (final item in _inventory)
                  CheckboxListTile(
                    key: ValueKey(item.id),
                    dense: true,
                    value: _selectedInventory.contains(item.id),
                    title: Text(item.title),
                    onChanged: (value) => setState(() {
                      if (value == true && _selectedInventory.length < 5) {
                        _selectedInventory.add(item.id);
                      } else {
                        _selectedInventory.remove(item.id);
                      }
                    }),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Выбрано: ${_selectedInventory.length}/5'),
                    TextButton(
                      onPressed: _selectedInventory.length != 5
                          ? null
                          : () => setState(() {
                              _inventory.removeWhere(
                                (item) => _selectedInventory.contains(item.id),
                              );
                              _selectedInventory.clear();
                            }),
                      child: const Text('Удалить выбранные'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          _section(
            '15. Перестановка плиток двумерной сетки',
            SizedBox(
              height: 210,
              child: GridView.builder(
                primary: false,
                itemCount: _dashboardTiles.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 6,
                  mainAxisSpacing: 6,
                ),
                itemBuilder: (context, index) {
                  final tile = _dashboardTiles[index];
                  return DragTarget<String>(
                    key: ValueKey(tile),
                    onAcceptWithDetails: (details) {
                      final oldIndex = _dashboardTiles.indexOf(details.data);
                      if (oldIndex < 0 || oldIndex == index) return;
                      setState(() {
                        final moved = _dashboardTiles.removeAt(oldIndex);
                        final targetIndex = oldIndex < index
                            ? index - 1
                            : index;
                        _dashboardTiles.insert(
                          targetIndex.clamp(0, _dashboardTiles.length).toInt(),
                          moved,
                        );
                      });
                    },
                    builder: (context, candidates, rejected) =>
                        LongPressDraggable<String>(
                          data: tile,
                          feedback: Material(
                            child: _DashboardTile(title: tile),
                          ),
                          child: _DashboardTile(
                            title: tile,
                            highlighted: candidates.isNotEmpty,
                          ),
                        ),
                  );
                },
              ),
            ),
          ),
          _section(
            '16. Каталог — сортировка и локальное избранное',
            Column(
              children: [
                DropdownButton<String>(
                  value: _sortBy,
                  items: const ['Цена', 'Рейтинг', 'Новизна']
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: (value) =>
                      setState(() => _sortBy = value ?? 'Цена'),
                ),
                for (final item in sortedCatalog)
                  _FavoriteCatalogTile(key: ValueKey(item.id), item: item),
              ],
            ),
          ),
          _section(
            '17. AnimatedList — вставка и удаление',
            Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      setState(
                        () => _animatedItems.insert(
                          0,
                          'Новый элемент ${_animatedItems.length + 1}',
                        ),
                      );
                      _animatedKey.currentState?.insertItem(0);
                    },
                    child: const Text('Добавить строку'),
                  ),
                ),
                SizedBox(
                  height: 150,
                  child: AnimatedList(
                    primary: false,
                    key: _animatedKey,
                    initialItemCount: _animatedItems.length,
                    itemBuilder: (context, index, animation) {
                      if (index >= _animatedItems.length)
                        return const SizedBox.shrink();
                      final value = _animatedItems[index];
                      return SizeTransition(
                        sizeFactor: animation,
                        child: ListTile(
                          key: ValueKey(value),
                          title: Text(value),
                          trailing: IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () {
                              final removed = _animatedItems.removeAt(index);
                              _animatedKey.currentState?.removeItem(
                                index,
                                (context, animation) => SizeTransition(
                                  sizeFactor: animation,
                                  child: ListTile(title: Text(removed)),
                                ),
                              );
                              setState(() {});
                            },
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          _section(
            'Дополнительно. Фильтрация сохраняет состояние покупок',
            Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: 'Поиск в реальном времени',
                    suffixIcon: IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _shoppingFilter = '');
                      },
                      icon: const Icon(Icons.clear),
                    ),
                  ),
                  onChanged: (value) => setState(() => _shoppingFilter = value),
                ),
                for (final item in _shopping.where(
                  (item) => item.title.toLowerCase().contains(
                    _shoppingFilter.toLowerCase(),
                  ),
                ))
                  CheckboxListTile(
                    key: ValueKey('filtered_${item.id}'),
                    dense: true,
                    value: item.checked,
                    title: Text(item.title),
                    onChanged: (value) =>
                        setState(() => item.checked = value ?? false),
                  ),
              ],
            ),
          ),
          _section(
            '19. Карусель с сохранением активного слайда',
            Column(
              children: [
                SizedBox(
                  height: 90,
                  child: PageView(
                    key: const PageStorageKey<String>('promo_page'),
                    controller: _promoController,
                    onPageChanged: (index) =>
                        setState(() => _promoIndex = index),
                    children: [
                      for (var i = 0; i < _promoTitles.length; i++)
                        _PromoBanner(
                          key: ValueKey(_promoTitles[i]),
                          title: _promoTitles[i],
                          color: _promoColors[i],
                        ),
                    ],
                  ),
                ),
                Text('Слайд ${_promoIndex + 1} из ${_promoTitles.length}'),
                TextButton(
                  onPressed: _refreshPromoData,
                  child: const Text('Обновить данные'),
                ),
              ],
            ),
          ),
          _section(
            '20. Чат — подгрузка истории с сохранением ввода',
            Column(
              children: [
                for (final message in _messages)
                  ListTile(dense: true, title: Text(message)),
                TextField(
                  key: _chatInputKey,
                  controller: _chatController,
                  focusNode: _chatFocusNode,
                  decoration: const InputDecoration(labelText: 'Сообщение'),
                ),
                TextButton(
                  onPressed: () => setState(() {
                    _messagePage++;
                    _messages.insert(
                      0,
                      'История $_messagePage: загруженное сообщение',
                    );
                  }),
                  child: const Text('Загрузить сообщения выше'),
                ),
              ],
            ),
          ),
          _section(
            '8. Радио-группа доставки при смене адреса',
            Column(
              children: [
                DropdownButton<String>(
                  value: _deliveryAddress,
                  items: const ['Дом', 'Офис', 'Другой адрес']
                      .map(
                        (address) => DropdownMenuItem(
                          value: address,
                          child: Text(address),
                        ),
                      )
                      .toList(),
                  onChanged: (value) => setState(
                    () => _deliveryAddress = value ?? _deliveryAddress,
                  ),
                ),
                RadioGroup<String>(
                  groupValue: _delivery,
                  onChanged: (value) =>
                      setState(() => _delivery = value ?? _delivery),
                  child: Column(
                    children: [
                      for (final option in const [
                        'Курьер',
                        'Самовывоз',
                        'Пункт выдачи',
                      ])
                        RadioListTile<String>(
                          key: ValueKey(option),
                          value: option,
                          title: Text(option),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _section(
            '9. Аудио-семплы — отдельный прогресс трека',
            Column(
              children: [
                for (final name in [..._sampleNames])
                  ListTile(
                    key: ValueKey(name),
                    title: Text(name),
                    leading: const Icon(Icons.graphic_eq),
                    subtitle: Slider(
                      value: _audioProgress[name] ?? 0,
                      onChanged: (value) =>
                          setState(() => _audioProgress[name] = value),
                    ),
                    trailing: IconButton(
                      onPressed: () => setState(() {
                        _sampleNames.remove(name);
                        _audioProgress.remove(name);
                      }),
                      icon: const Icon(Icons.delete_outline),
                    ),
                  ),
              ],
            ),
          ),
          _section(
            '10. Переключатели с устойчивыми ключами при смене языка',
            Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => setState(
                      () => _englishSwitchLabels = !_englishSwitchLabels,
                    ),
                    child: Text(_englishSwitchLabels ? 'Русский' : 'English'),
                  ),
                ),
                for (final entry in _switchValues.entries.toList())
                  SwitchListTile(
                    key: ValueKey(entry.key),
                    title: Text(
                      _englishSwitchLabels
                          ? (entry.key == 'news' ? 'News' : 'Purchases')
                          : (entry.key == 'news' ? 'Новости' : 'Покупки'),
                    ),
                    value: entry.value,
                    onChanged: (value) =>
                        setState(() => _switchValues[entry.key] = value),
                  ),
              ],
            ),
          ),
          _section(
            '18. Иерархический каталог с ObjectKey',
            Column(
              children: [
                for (final category in _categories)
                  ExpansionTile(
                    key: ObjectKey(category),
                    title: Text(category.title),
                    children: [
                      for (final child in category.children)
                        ListTile(dense: true, title: Text(child)),
                    ],
                  ),
              ],
            ),
          ),
          _section(
            '7. Динамические счётчики символов',
            Column(
              children: [
                for (final id in _counterIds)
                  _CharacterCounter(
                    key: ValueKey(id),
                    onRemove: _counterIds.length == 1
                        ? null
                        : () => setState(() => _counterIds.remove(id)),
                  ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => setState(
                      () => _counterIds.add(
                        'counter_${DateTime.now().microsecondsSinceEpoch}',
                      ),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('Добавить поле'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kanbanColumn(String title, List<_KanbanTask> tasks, bool done) {
    return DragTarget<_KanbanTask>(
      onAcceptWithDetails: (details) => _moveKanban(details.data, done),
      builder: (context, candidates, rejected) => Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: candidates.isNotEmpty ? Colors.teal.shade50 : null,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            for (final task in tasks)
              LongPressDraggable<_KanbanTask>(
                key: ValueKey(task.id),
                data: task,
                feedback: Material(
                  elevation: 4,
                  child: SizedBox(
                    width: 140,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Text(task.title),
                      ),
                    ),
                  ),
                ),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      children: [
                        Text(task.title),
                        IconButton(
                          onPressed: () => _moveKanban(task, !done),
                          icon: Icon(done ? Icons.undo : Icons.check),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _StateBleedDemo extends StatefulWidget {
  const _StateBleedDemo();

  @override
  State<_StateBleedDemo> createState() => _StateBleedDemoState();
}

class _StateBleedDemoState extends State<_StateBleedDemo> {
  final _items = <String>['Синяя плитка', 'Жёлтая плитка'];
  bool _useKeys = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Использовать ValueKey'),
          value: _useKeys,
          onChanged: (value) => setState(() => _useKeys = value),
        ),
        for (final item in _items)
          _StateBleedTile(
            key: _useKeys ? ValueKey(item) : null,
            label: item,
            blue: item.startsWith('Синяя'),
          ),
        Wrap(
          spacing: 8,
          children: [
            TextButton(
              onPressed: _items.isEmpty
                  ? null
                  : () => setState(() => _items.removeAt(0)),
              child: const Text('Удалить первую плитку'),
            ),
            TextButton(
              onPressed: () => setState(() {
                _items
                  ..clear()
                  ..addAll(['Синяя плитка', 'Жёлтая плитка']);
              }),
              child: const Text('Сбросить пример'),
            ),
          ],
        ),
        Text(
          _useKeys
              ? 'С ключами состояние остаётся у плитки'
              : 'Без ключей состояние может перейти на соседнюю плитку',
        ),
      ],
    );
  }
}

class _StateBleedTile extends StatefulWidget {
  const _StateBleedTile({super.key, required this.label, required this.blue});
  final String label;
  final bool blue;

  @override
  State<_StateBleedTile> createState() => _StateBleedTileState();
}

class _StateBleedTileState extends State<_StateBleedTile> {
  bool _checked = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Material(
        color: widget.blue ? Colors.blue : Colors.amber,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: CheckboxListTile(
            value: _checked,
            onChanged: (value) => setState(() => _checked = value ?? false),
            title: Text(
              widget.label,
              style: const TextStyle(color: Colors.black),
            ),
          ),
        ),
      ),
    );
  }
}

class _InventoryEntry {
  _InventoryEntry(this.id, this.title);
  final String id;
  final String title;
}

class _CategoryNode {
  _CategoryNode(this.title, this.children);
  final String title;
  final List<String> children;
}

class _DashboardTile extends StatelessWidget {
  const _DashboardTile({required this.title, this.highlighted = false});
  final String title;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: highlighted ? Colors.teal.shade100 : Colors.indigo.shade100,
        borderRadius: BorderRadius.circular(8),
      ),
      alignment: Alignment.center,
      child: Text(title, textAlign: TextAlign.center),
    );
  }
}

class _ColorEntry {
  _ColorEntry(this.id, this.color);
  final String id;
  final Color color;
}

class _ShoppingItem {
  _ShoppingItem(this.id, this.title);
  final String id;
  final String title;
  bool checked = false;
}

class _ObjectTask {
  _ObjectTask(this.title);
  final String title;
  bool done = false;
}

class _ObjectTaskTile extends StatelessWidget {
  const _ObjectTaskTile({
    super.key,
    required this.task,
    required this.onChanged,
  });
  final _ObjectTask task;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      dense: true,
      value: task.done,
      title: Text(task.title),
      onChanged: (_) => onChanged(),
    );
  }
}

class _TimerEntry {
  _TimerEntry(this.id, this.title);
  final String id;
  final String title;
  int seconds = 0;
  bool running = true;
}

class _Contact {
  _Contact(this.id, this.name);
  final String id;
  final String name;
}

class _PhoneField extends StatelessWidget {
  const _PhoneField({super.key, required this.contact, required this.onDelete});
  final _Contact contact;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      keyboardType: TextInputType.phone,
      decoration: InputDecoration(
        labelText: 'Телефон: ${contact.name}',
        suffixIcon: IconButton(
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
        ),
      ),
      inputFormatters: [_PhoneMaskFormatter()],
    );
  }
}

class _PhoneMaskFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return const TextEditingValue();
    final national = digits.startsWith('7') || digits.startsWith('8')
        ? digits.substring(1)
        : digits;
    final limited = national.substring(
      0,
      national.length > 10 ? 10 : national.length,
    );
    final result = StringBuffer('+7');
    if (limited.isNotEmpty) result.write(' (');
    if (limited.isNotEmpty)
      result.write(
        limited.substring(0, limited.length > 3 ? 3 : limited.length),
      );
    if (limited.length > 3)
      result.write(
        ') ${limited.substring(3, limited.length > 6 ? 6 : limited.length)}',
      );
    if (limited.length > 6)
      result.write(
        '-${limited.substring(6, limited.length > 8 ? 8 : limited.length)}',
      );
    if (limited.length > 8) result.write('-${limited.substring(8)}');
    final text = result.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}

class _ProductEntry {
  _ProductEntry(this.id, this.name, this.price, this.rating);
  final String id;
  final String name;
  final int price;
  final int rating;
}

class _RatingTile extends StatefulWidget {
  const _RatingTile({super.key, required this.product});
  final _ProductEntry product;

  @override
  State<_RatingTile> createState() => _RatingTileState();
}

class _RatingTileState extends State<_RatingTile> {
  int _rating = 0;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      title: Text(widget.product.name),
      subtitle: Wrap(
        children: [
          for (var i = 1; i <= 5; i++)
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() => _rating = i),
              icon: Icon(
                i <= (_rating == 0 ? widget.product.rating : _rating)
                    ? Icons.star
                    : Icons.star_border,
                size: 18,
              ),
            ),
        ],
      ),
    );
  }
}

class _ArticleTile extends StatelessWidget {
  const _ArticleTile({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return ExpansionTile(
      key: PageStorageKey<String>('article_$title'),
      title: Text(title),
      children: const [
        Padding(
          padding: EdgeInsets.all(12),
          child: Text('Состояние раскрытия связано с ключом статьи.'),
        ),
      ],
    );
  }
}

class _KanbanTask {
  _KanbanTask(this.id, this.title);
  final String id;
  final String title;
}

class _CatalogItem {
  _CatalogItem(this.id, this.name, this.price, this.rating, this.createdAt);
  final String id;
  final String name;
  final int price;
  final double rating;
  final int createdAt;
}

class _FavoriteCatalogTile extends StatefulWidget {
  const _FavoriteCatalogTile({super.key, required this.item});
  final _CatalogItem item;

  @override
  State<_FavoriteCatalogTile> createState() => _FavoriteCatalogTileState();
}

class _FavoriteCatalogTileState extends State<_FavoriteCatalogTile> {
  bool _favorite = false;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(widget.item.name),
      subtitle: Text('${widget.item.price} ₽ · ${widget.item.rating} ★'),
      trailing: IconButton(
        onPressed: () => setState(() => _favorite = !_favorite),
        icon: Icon(_favorite ? Icons.favorite : Icons.favorite_border),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner({super.key, required this.title, required this.color});
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          title,
          style: const TextStyle(color: Colors.white, fontSize: 20),
        ),
      ),
    );
  }
}

class _CharacterCounter extends StatefulWidget {
  const _CharacterCounter({super.key, this.onRemove});

  final VoidCallback? onRemove;

  @override
  State<_CharacterCounter> createState() => _CharacterCounterState();
}

class _CharacterCounterState extends State<_CharacterCounter> {
  String _value = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                maxLength: 80,
                onChanged: (value) => setState(() => _value = value),
              ),
            ),
            IconButton(
              onPressed: widget.onRemove,
              icon: const Icon(Icons.close),
            ),
          ],
        ),
        Text('Осталось: ${80 - _value.length} из 80'),
      ],
    );
  }
}

class _AnimatedColorTile extends StatefulWidget {
  const _AnimatedColorTile({super.key, required this.entry});

  final _ColorEntry entry;

  @override
  State<_AnimatedColorTile> createState() => _AnimatedColorTileState();
}

class _AnimatedColorTileState extends State<_AnimatedColorTile> {
  bool _selected = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _selected = !_selected),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        height: 42,
        margin: const EdgeInsets.symmetric(vertical: 4),
        color: _selected ? Colors.white : widget.entry.color,
        child: Center(
          child: Text(
            'Блок ${widget.entry.id} · ${_selected ? 'выбран' : 'нажмите'}',
            style: TextStyle(color: _selected ? Colors.black : Colors.white),
          ),
        ),
      ),
    );
  }
}
