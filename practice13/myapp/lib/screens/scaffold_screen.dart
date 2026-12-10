import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class ScaffoldExamplesScreen extends StatefulWidget {
  const ScaffoldExamplesScreen({super.key});

  @override
  State<ScaffoldExamplesScreen> createState() => _ScaffoldExamplesScreenState();
}

class _ScaffoldExamplesScreenState extends State<ScaffoldExamplesScreen> {
  bool _loading = false;

  Future<void> _startLoading() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(title: const Text('Scaffold и композиция')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text('41 · Растягивающаяся шапка профиля'),
              const SizedBox(height: 8),
              const ProfileSliverDemo(),
              const Divider(height: 28),
              const Text('42 · Закрепленная панель плеера'),
              const PersistentPlayerDemo(),
              const Divider(height: 28),
              const Text('43 · Две плавающие кнопки'),
              const TwoFabDemo(),
              const Divider(height: 28),
              const Text('44 · Группированные настройки'),
              const GroupedSettingsDemo(),
              const Divider(height: 28),
              const Text('45 · AppBar с волнообразной границей'),
              const WaveAppBarDemo(),
              const Divider(height: 28),
              const Text(
                'Прозрачный AppBar, темные системные иконки и FAB по центру',
              ),
              const TransparentCenterDockedDemo(),
              const Divider(height: 28),
              const ModalSheetDemo(),
              const Divider(height: 28),
              const Text('46 · Заказ с закрепленным подвалом'),
              const CheckoutDemo(),
              const Divider(height: 28),
              const Text('47 · Полноэкранный загрузочный слой'),
              LoadingOverlayDemo(onSend: _startLoading),
              const Divider(height: 28),
              const Text('48 · Drawer с анимацией профиля'),
              const DrawerAnimationDemo(),
              const Divider(height: 28),
              const Text('49 · Вложенный Navigator'),
              const NestedNavigationDemo(),
              const SizedBox(height: 24),
            ],
          ),
        ),
        if (_loading)
          const Positioned.fill(
            child: AbsorbPointer(
              child: ColoredBox(
                color: Colors.black45,
                child: Center(
                  child: CircularProgressIndicator(color: Colors.white),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class ProfileSliverDemo extends StatelessWidget {
  const ProfileSliverDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 150,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Профиль'),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF344A9A), Color(0xFF7C8CE0)],
                  ),
                ),
                child: const Center(
                  child: CircleAvatar(
                    radius: 35,
                    child: Icon(Icons.person, size: 36),
                  ),
                ),
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) =>
                  ListTile(title: Text('Пункт профиля ${index + 1}')),
              childCount: 4,
            ),
          ),
        ],
      ),
    );
  }
}

class PersistentPlayerDemo extends StatelessWidget {
  const PersistentPlayerDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: Scaffold(
        body: const Center(child: Text('Контент экрана')),
        bottomSheet: Material(
          elevation: 8,
          child: SizedBox(
            height: 54,
            child: Row(
              children: [
                const Icon(Icons.music_note),
                const SizedBox(width: 8),
                const Expanded(child: Text('Сейчас играет · Flutter Basics')),
                IconButton(onPressed: () {}, icon: const Icon(Icons.pause)),
              ],
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          height: 52,
          destinations: [
            NavigationDestination(icon: Icon(Icons.home), label: 'Домой'),
            NavigationDestination(
              icon: Icon(Icons.library_music),
              label: 'Музыка',
            ),
          ],
        ),
      ),
    );
  }
}

class TwoFabDemo extends StatelessWidget {
  const TwoFabDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      child: Scaffold(
        body: const Center(child: Text('Экран с двумя действиями')),
        floatingActionButton: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FloatingActionButton.small(
              heroTag: 'fab_add',
              onPressed: () {},
              child: const Icon(Icons.add),
            ),
            const SizedBox(width: 12),
            FloatingActionButton.small(
              heroTag: 'fab_edit',
              onPressed: () {},
              child: const Icon(Icons.edit),
            ),
          ],
        ),
      ),
    );
  }
}

class GroupedSettingsDemo extends StatelessWidget {
  const GroupedSettingsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SettingsGroup(
          title: 'Основные',
          children: const [
            ListTile(leading: Icon(Icons.person), title: Text('Профиль')),
            ListTile(leading: Icon(Icons.language), title: Text('Язык')),
          ],
        ),
        _SettingsGroup(
          title: 'Безопасность',
          children: const [
            ListTile(leading: Icon(Icons.lock), title: Text('Пароль')),
            ListTile(
              leading: Icon(Icons.fingerprint),
              title: Text('Биометрия'),
            ),
          ],
        ),
      ],
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.grey.shade100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Text(title, style: Theme.of(context).textTheme.labelLarge),
          ),
          ...children,
        ],
      ),
    );
  }
}

class WaveShape extends ShapeBorder {
  const WaveShape();

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path()
      ..moveTo(rect.left, rect.top)
      ..lineTo(rect.right, rect.top)
      ..lineTo(rect.right, rect.bottom - 18)
      ..quadraticBezierTo(
        rect.left + rect.width * 0.75,
        rect.bottom + 12,
        rect.left + rect.width * 0.5,
        rect.bottom - 5,
      )
      ..quadraticBezierTo(
        rect.left + rect.width * 0.25,
        rect.bottom - 22,
        rect.left,
        rect.bottom - 5,
      )
      ..close();
  }

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      getOuterPath(rect, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {}

  @override
  ShapeBorder scale(double t) => this;
}

class WaveAppBarDemo extends StatelessWidget {
  const WaveAppBarDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 140,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Волна'),
          shape: const WaveShape(),
          clipBehavior: Clip.antiAlias,
          flexibleSpace: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF374D9C), Color(0xFF8292E8)],
              ),
            ),
          ),
        ),
        body: const Center(
          child: Text('Форма AppBar задана через ShapeBorder'),
        ),
      ),
    );
  }
}

class CheckoutDemo extends StatelessWidget {
  const CheckoutDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 310,
      child: Scaffold(
        appBar: AppBar(title: const Text('Оформление заказа')),
        body: ListView.builder(
          itemCount: 8,
          itemBuilder: (context, index) => ListTile(
            title: Text('Товар ${index + 1}'),
            trailing: Text('${(index + 1) * 500} ₽'),
          ),
        ),
        bottomSheet: Material(
          elevation: 10,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Итого: 18 000 ₽',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  FilledButton(onPressed: () {}, child: const Text('Оплатить')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TransparentCenterDockedDemo extends StatelessWidget {
  const TransparentCenterDockedDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 190,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Прозрачная шапка'),
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.black,
          elevation: 0,
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
        ),
        body: const SafeArea(
          child: Center(child: Text('Контент в безопасной области')),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: FloatingActionButton(
          onPressed: () {},
          child: const Icon(Icons.add),
        ),
        bottomNavigationBar: const BottomAppBar(child: SizedBox(height: 42)),
      ),
    );
  }
}

class ModalSheetDemo extends StatelessWidget {
  const ModalSheetDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () => showModalBottomSheet<void>(
        context: context,
        builder: (context) => const SafeArea(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(Icons.photo),
                  title: Text('Выбрать фото'),
                ),
                ListTile(
                  leading: Icon(Icons.camera_alt),
                  title: Text('Сделать снимок'),
                ),
              ],
            ),
          ),
        ),
      ),
      child: const Text('Открыть модальный BottomSheet'),
    );
  }
}

class LoadingOverlayDemo extends StatelessWidget {
  const LoadingOverlayDemo({super.key, required this.onSend});

  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 110,
      child: Card(
        child: Center(
          child: FilledButton(
            onPressed: onSend,
            child: const Text('Отправить данные'),
          ),
        ),
      ),
    );
  }
}

class DrawerAnimationDemo extends StatefulWidget {
  const DrawerAnimationDemo({super.key});

  @override
  State<DrawerAnimationDemo> createState() => _DrawerAnimationDemoState();
}

class _DrawerAnimationDemoState extends State<DrawerAnimationDemo> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 230,
      child: Scaffold(
        drawer: Drawer(
          child: SafeArea(
            child: ListView(
              children: [
                const UserAccountsDrawerHeader(
                  accountName: Text('Александр Иванов'),
                  accountEmail: Text('alex.ivanov@myapp.app'),
                  currentAccountPicture: CircleAvatar(
                    child: Icon(Icons.person),
                  ),
                ),
                const ListTile(
                  leading: Icon(Icons.home),
                  title: Text('Главная'),
                ),
                const ListTile(
                  leading: Icon(Icons.person),
                  title: Text('Профиль'),
                ),
                const ListTile(
                  leading: Icon(Icons.settings),
                  title: Text('Настройки'),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: _expanded ? 28 : 56,
                        height: _expanded ? 28 : 56,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0xFF5369B8),
                        ),
                        child: const Icon(Icons.person, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(child: Text('Александр Иванов')),
                    ],
                  ),
                ),
                ExpansionTile(
                  title: const Text('Параметры профиля'),
                  onExpansionChanged: (value) =>
                      setState(() => _expanded = value),
                  children: const [
                    ListTile(title: Text('Личные данные')),
                    ListTile(title: Text('Безопасность')),
                  ],
                ),
              ],
            ),
          ),
        ),
        body: Builder(
          builder: (innerContext) => Center(
            child: FilledButton(
              onPressed: () => Scaffold.of(innerContext).openDrawer(),
              child: const Text('Открыть Drawer'),
            ),
          ),
        ),
      ),
    );
  }
}

class NestedNavigationDemo extends StatelessWidget {
  const NestedNavigationDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 270,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Navigator(
          initialRoute: '/',
          onGenerateRoute: (settings) {
            if (settings.name == '/details') {
              return MaterialPageRoute<void>(
                builder: (context) => Scaffold(
                  appBar: AppBar(title: const Text('Вложенный экран')),
                  body: Center(
                    child: FilledButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Назад'),
                    ),
                  ),
                ),
              );
            }
            return MaterialPageRoute<void>(
              builder: (context) => Scaffold(
                appBar: AppBar(title: const Text('Внутренняя навигация')),
                body: Center(
                  child: FilledButton(
                    onPressed: () => Navigator.pushNamed(context, '/details'),
                    child: const Text('Открыть детали'),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
