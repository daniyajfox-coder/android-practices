import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';

class ListsScreen extends StatefulWidget {
  const ListsScreen({super.key});

  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> {
  final ScrollController _topController = ScrollController();
  final ScrollController _pageController = ScrollController();
  final List<int> _pageItems = List.generate(20, (index) => index + 1);
  final List<String> _shopping = ['Молоко', 'Хлеб', 'Кофе', 'Сыр'];
  bool _loading = false;
  int _refreshCount = 0;

  @override
  void initState() {
    super.initState();
    _pageController.addListener(_loadMore);
  }

  void _loadMore() {
    if (_loading || !_pageController.hasClients) return;
    final position = _pageController.position;
    if (position.maxScrollExtent <= 0) return;
    if (position.pixels >= position.maxScrollExtent * 0.9) {
      setState(() => _loading = true);
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        setState(() {
          final next = _pageItems.length;
          _pageItems.addAll(List.generate(10, (index) => next + index + 1));
          _loading = false;
        });
      });
    }
  }

  Future<void> _refresh() async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (mounted) setState(() => _refreshCount++);
  }

  @override
  void dispose() {
    _topController.dispose();
    _pageController
      ..removeListener(_loadMore)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PracticeSection(
      title: 'Списки и прокрутка',
      children: [
        ExampleCard(
          title: 'Тема 3. Форма в SingleChildScrollView (10 полей)',
          child: SizedBox(
            height: 210,
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: Column(
                children: List.generate(
                  10,
                  (index) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: TextField(decoration: InputDecoration(labelText: 'Поле ${index + 1}')),
                  ),
                ),
              ),
            ),
          ),
        ),
        ExampleCard(
          title: 'Тема 3. Виртуализированный список на 10 000 элементов',
          child: SizedBox(
            height: 180,
            child: ListView.builder(
              primary: false,
              itemCount: 10000,
              itemBuilder: (context, index) => ListTile(
                dense: true,
                leading: NumberDot(number: '${index + 1}'),
                title: Text('Элемент каталога ${index + 1}'),
              ),
            ),
          ),
        ),
        ExampleCard(
          title: 'Тема 3. Сетка 3 × 3',
          child: SizedBox(
            height: 300,
            child: GridView.count(
              primary: false,
              crossAxisCount: 3,
              childAspectRatio: 1,
              mainAxisSpacing: 6,
              crossAxisSpacing: 6,
              children: [
                _GalleryTile(number: '1'), _GalleryTile(number: '2'), _GalleryTile(number: '3'),
                _GalleryTile(number: '4'), _GalleryTile(number: '5'), _GalleryTile(number: '6'),
                _GalleryTile(number: '7'), _GalleryTile(number: '8'), _GalleryTile(number: '9'),
              ],
            ),
          ),
        ),
        ExampleCard(
          title: 'Тема 3. Горизонтальный список историй',
          child: SizedBox(
            height: 90,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: 12,
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Column(
                  children: [
                    CircleAvatar(radius: 26, backgroundColor: Colors.deepPurple.shade100, child: Text('${index + 1}')),
                    const SizedBox(height: 4),
                    Text('История ${index + 1}', style: const TextStyle(fontSize: 11)),
                  ],
                ),
              ),
            ),
          ),
        ),
        ExampleCard(
          title: 'Тема 3. Пагинация при 90% прокрутки',
          child: SizedBox(
            height: 190,
            child: ListView.builder(
              controller: _pageController,
              itemCount: _pageItems.length + (_loading ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _pageItems.length) {
                  return const Center(child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()));
                }
                return ListTile(dense: true, title: Text('Загруженный элемент ${_pageItems[index]}'));
              },
            ),
          ),
        ),
        ExampleCard(
          title: '21. Каталог интернет-магазина 2 × 2',
          child: SizedBox(
            height: 220,
            child: GridView.builder(
              primary: false,
              itemCount: 4,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.8,
              ),
              itemBuilder: (context, index) => Container(
                decoration: BoxDecoration(color: Colors.deepPurple.shade50, borderRadius: BorderRadius.circular(12)),
                child: Center(child: Text('Товар ${index + 1}')),
              ),
            ),
          ),
        ),
        ExampleCard(
          title: '22. Контакты с алфавитными заголовками',
          child: SizedBox(
            height: 230,
            child: ListView.separated(
              primary: false,
              itemCount: 6,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                const names = ['Анна', 'Артём', 'Борис', 'Вера', 'Виктор', 'Галина'];
                final name = names[index];
                final showHeader = index == 0 || names[index - 1][0] != name[0];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (showHeader) Padding(padding: const EdgeInsets.only(top: 8, left: 12), child: Text(name[0], style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold))),
                    ListTile(dense: true, title: Text(name), leading: const Icon(Icons.person_outline)),
                  ],
                );
              },
            ),
          ),
        ),
        ExampleCard(
          title: '23. Горизонтальная карусель фиксированной высоты',
          child: SizedBox(
            height: 108,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                _PromoTile(title: '−20%', subtitle: 'На обувь'),
                _PromoTile(title: '2 + 1', subtitle: 'На книги'),
                _PromoTile(title: 'Доставка', subtitle: 'Бесплатно'),
              ],
            ),
          ),
        ),
        ExampleCard(
          title: '24. Удаление позиции свайпом',
          child: Column(
            children: _shopping.map((item) => Dismissible(
              key: ValueKey(item),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 18),
                color: Colors.red,
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              onDismissed: (_) => setState(() => _shopping.remove(item)),
              child: ListTile(dense: true, leading: const Icon(Icons.shopping_basket_outlined), title: Text(item)),
            )).toList(),
          ),
        ),
        ExampleCard(
          title: '25. Кнопка прокрутки списка к началу',
          child: SizedBox(
            height: 160,
            child: Stack(
              children: [
                ListView.builder(
                  controller: _topController,
                  itemCount: 20,
                  itemBuilder: (context, index) => ListTile(dense: true, title: Text('Запись ${index + 1}')),
                ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: FloatingActionButton.small(
                    heroTag: 'scroll-top-fab',
                    onPressed: () => _topController.animateTo(0, duration: const Duration(milliseconds: 350), curve: Curves.easeOut),
                    child: const Icon(Icons.arrow_upward),
                  ),
                ),
              ],
            ),
          ),
        ),
        ExampleCard(
          title: '26. Обновление списка свайпом',
          child: SizedBox(
            height: 150,
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                primary: false,
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  ListTile(title: Text('Обновлений: $_refreshCount')),
                  const ListTile(title: Text('Потяните вниз для обновления')),
                ],
              ),
            ),
          ),
        ),
        ExampleCard(
          title: '27. Адаптивная сетка по максимальной ширине',
          child: SizedBox(
            height: 180,
            child: GridView.builder(
              primary: false,
              itemCount: 8,
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 110,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                childAspectRatio: 1.3,
              ),
              itemBuilder: (context, index) => ColoredBox(
                color: Colors.deepPurple.shade100,
                child: Center(child: Text('Плитка ${index + 1}')),
              ),
            ),
          ),
        ),
        const ExampleCard(
          title: '28. FAQ с ExpansionTile',
          child: Column(
            children: [
              ExpansionTile(title: Text('Как оформить заказ?'), children: [ListTile(title: Text('Добавьте товар в корзину и перейдите к оплате.'))]),
              ExpansionTile(title: Text('Как вернуть товар?'), children: [ListTile(title: Text('Оформите заявку в личном кабинете.'))]),
            ],
          ),
        ),
        const ExampleCard(
          title: '29. Чат с непрочитанными сообщениями',
          child: ListTile(
            leading: CircleAvatar(child: Text('М')),
            title: Text('Мария', style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text('Уже получила посылку, спасибо!'),
            trailing: CircleAvatar(radius: 12, backgroundColor: Colors.green, child: Text('2', style: TextStyle(color: Colors.white, fontSize: 12))),
          ),
        ),
        ExampleCard(
          title: '30. Шапка со сжатием при прокрутке',
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SliverDemoScreen())),
            icon: const Icon(Icons.open_in_new),
            label: const Text('Открыть экран со SliverAppBar'),
          ),
        ),
      ],
    );
  }
}

class _GalleryTile extends StatelessWidget {
  const _GalleryTile({required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.deepPurple.shade100, borderRadius: BorderRadius.circular(8)),
      child: Center(child: Text(number, style: const TextStyle(fontSize: 20))),
    );
  }
}

class _PromoTile extends StatelessWidget {
  const _PromoTile({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      margin: const EdgeInsets.only(right: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: Colors.deepPurple.shade100, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 19)), Text(subtitle)],
      ),
    );
  }
}

class SliverDemoScreen extends StatelessWidget {
  const SliverDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Профиль'),
              background: Image.asset('assets/images/cover.png', fit: BoxFit.cover),
            ),
          ),
          SliverList.builder(
            itemCount: 30,
            itemBuilder: (context, index) => ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person)),
              title: Text('Запись ленты ${index + 1}'),
              subtitle: const Text('Содержимое профиля'),
            ),
          ),
        ],
      ),
    );
  }
}
