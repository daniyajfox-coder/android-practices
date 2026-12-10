import 'package:material_ui/material_ui.dart';

import '../models/practice_models.dart';
import '../widgets/stateful_examples.dart';
import '../widgets/stateless_examples.dart';

class WidgetsScreen extends StatefulWidget {
  const WidgetsScreen({super.key});

  @override
  State<WidgetsScreen> createState() => _WidgetsScreenState();
}

class _WidgetsScreenState extends State<WidgetsScreen> {
  bool _notifications = true;
  bool _empty = true;
  Color _buttonColor = Colors.indigo;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Stateless и Stateful')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Три дерева Flutter',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.account_tree_outlined),
                    title: Text('Widget Tree'),
                    subtitle: Text('Неизменяемая конфигурация интерфейса.'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.device_hub),
                    title: Text('Element Tree'),
                    subtitle: Text(
                      'Связывает конфигурации с объектами и хранит State.',
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.layers_outlined),
                    title: Text('RenderObject Tree'),
                    subtitle: Text(
                      'Отвечает за layout, hit testing и отрисовку.',
                    ),
                  ),
                  Text(
                    'При сверке Flutter повторно использует Element, если совпадают runtimeType и key; иначе заменяет соответствующую ветвь.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Блок 1 · Декларативные виджеты',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          SpecialistCard(
            name: 'Анна Смирнова',
            role: 'Ведущий дизайнер',
            onContact: () => _message('Связь с Анной'),
          ),
          const CourseDiscountCard(
            title: 'Flutter с нуля',
            teacher: 'Иван Петров',
            oldPrice: 5000,
            price: 3990,
          ),
          const NetworkStatusIndicator(isOnline: true),
          IconTextButton(
            icon: Icons.send,
            label: 'Кнопка связи',
            onPressed: () => _message('Нажатие кнопки'),
          ),
          const Text(
            'Декомпозиция на отдельные StatelessWidget упрощает повторное использование и позволяет Flutter переиспользовать неизменившиеся поддеревья.',
          ),
          const Card(
            child: Column(
              children: [
                AttributeTile(
                  icon: Icons.memory,
                  title: 'Процессор',
                  value: '8 ядер',
                ),
                AttributeTile(
                  icon: Icons.storage,
                  title: 'Память',
                  value: '256 ГБ',
                ),
              ],
            ),
          ),
          const Row(
            children: [
              Text('Рейтинг'),
              SizedBox(width: 8),
              RatingStars(rating: 4.5),
            ],
          ),
          const Wrap(
            spacing: 8,
            children: [
              OrderStatusBadge(status: OrderStatus.completed),
              OrderStatusBadge(status: OrderStatus.pending),
              OrderStatusBadge(status: OrderStatus.cancelled),
            ],
          ),
          const ProgressPercent(progress: 0.72),
          const QuoteCard(
            quote: 'Простота — это высшая форма утонченности.',
            author: 'Леонардо да Винчи',
          ),
          const BalanceCard(
            owner: 'A. SMIRNOVA',
            number: '2200123412345678',
            balance: '₽ 125 400',
          ),
          SettingSwitchTile(
            title: 'Уведомления',
            icon: Icons.notifications,
            value: _notifications,
            onChanged: (value) => setState(() => _notifications = value),
          ),
          CategoryChip(
            label: 'Технологии',
            count: 12,
            onTap: () => _message('Категория выбрана'),
          ),
          if (_empty)
            EmptyState(onReset: () => setState(() => _empty = false))
          else
            TextButton(
              onPressed: () => setState(() => _empty = true),
              child: const Text('Показать пустое состояние'),
            ),
          const Divider(height: 32),
          Text(
            'Блок 2 · Управление состоянием',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          const Row(children: [Text('Нравится'), LikeButton()]),
          const StopwatchPanel(),
          const AccordionPanel(),
          DidUpdateColorButton(
            color: _buttonColor,
            onPressed: _switchButtonColor,
          ),
          TextButton(
            onPressed: _switchButtonColor,
            child: const Text('Изменить цвет родителя'),
          ),
          const DelayedMountedUpdate(),
          const PhoneInput(),
          const LifecyclePanel(),
          const ReviewCounter(),
          const CustomTabs(),
          const VolumeControl(),
          const PasswordVisibilityField(),
          const Text('SMS-код'),
          const SmsCodeInput(),
        ],
      ),
    );
  }

  void _switchButtonColor() {
    setState(
      () => _buttonColor = _buttonColor == Colors.indigo
          ? Colors.teal
          : Colors.indigo,
    );
  }

  void _message(String value) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }
}
