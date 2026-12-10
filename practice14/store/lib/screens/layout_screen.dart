import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';

class LayoutScreen extends StatefulWidget {
  const LayoutScreen({super.key});

  @override
  State<LayoutScreen> createState() => _LayoutScreenState();
}

class _LayoutScreenState extends State<LayoutScreen> {
  String _timeSlot = '10:00–12:00';

  @override
  Widget build(BuildContext context) {
    return PracticeSection(
      title: 'Строки, колонки и автоперенос',
      children: [
        const ExampleCard(
          title: 'Тема 2. Логотип и профиль по краям',
          child: Row(
            children: [Icon(Icons.shopping_bag, size: 30), Text('Магазин', style: TextStyle(fontWeight: FontWeight.bold)), Spacer(), Icon(Icons.account_circle_outlined, size: 30)],
          ),
        ),
        const ExampleCard(
          title: 'Тема 2. Пропорция колонок 1 к 3',
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                Expanded(flex: 1, child: ColoredBox(color: Color(0xFF9575CD), child: Center(child: Text('25%', style: TextStyle(color: Colors.white))))),
                Expanded(flex: 3, child: ColoredBox(color: Color(0xFFD1C4E9), child: Center(child: Text('75%')))),
              ],
            ),
          ),
        ),
        const ExampleCard(
          title: 'Тема 2. Исправление переполнения через Expanded',
          child: Row(
            children: [
              Icon(Icons.inventory_2_outlined),
              SizedBox(width: 8),
              Expanded(child: Text('Очень длинное название товара, которое теперь корректно занимает доступную ширину строки и не вызывает переполнение')),
            ],
          ),
        ),
        ExampleCard(
          title: 'Тема 2. Баннер: изображение и градиентный слой',
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 132,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(child: Image.asset('assets/images/cover.png', fit: BoxFit.cover)),
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.black.withValues(alpha: 0.72), Colors.transparent],
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                        ),
                      ),
                    ),
                  ),
                  const Positioned(left: 16, bottom: 14, child: Text('Путешествуйте выгодно', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))),
                ],
              ),
            ),
          ),
        ),
        const ExampleCard(
          title: 'Тема 2. Облако из 12 тегов через Wrap',
          child: Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              Chip(label: Text('Новинки')), Chip(label: Text('Одежда')), Chip(label: Text('Электроника')),
              Chip(label: Text('Для дома')), Chip(label: Text('Спорт')), Chip(label: Text('Аксессуары')),
              Chip(label: Text('Красота')), Chip(label: Text('Книги')), Chip(label: Text('Подарки')),
              Chip(label: Text('Распродажа')), Chip(label: Text('Техника')), Chip(label: Text('Детям')),
            ],
          ),
        ),
        ExampleCard(
          title: '11. Чат-сообщение не шире 75% экрана',
          child: Builder(
            builder: (context) => Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.75),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: const Color(0xFFEDE7F6), borderRadius: BorderRadius.circular(16)),
                  child: const Padding(
                    padding: EdgeInsets.all(12),
                    child: Text('Здравствуйте! Ваш заказ уже передан курьеру. Доставим его сегодня до 18:00.'),
                  ),
                ),
              ),
            ),
          ),
        ),
        const ExampleCard(
          title: '12. Строка статуса рейса',
          child: Row(
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('10:40', style: TextStyle(fontWeight: FontWeight.bold)), Text('Лондон')]),
              Expanded(
                child: Stack(
                  alignment: Alignment.center,
                  children: [Divider(), CircleAvatar(radius: 15, backgroundColor: Colors.white, child: Icon(Icons.flight, size: 20, color: Colors.deepPurple))],
                ),
              ),
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [Text('14:15', style: TextStyle(fontWeight: FontWeight.bold)), Text('Париж')]),
            ],
          ),
        ),
        ExampleCard(
          title: '13. Выбор времени доставки через Wrap',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: ['10:00–12:00', '12:00–14:00', '14:00–16:00', '16:00–18:00'].map((slot) {
              return ChoiceChip(
                label: Text(slot),
                selected: _timeSlot == slot,
                onSelected: (_) => setState(() => _timeSlot = slot),
              );
            }).toList(),
          ),
        ),
        const ExampleCard(
          title: '14. Название с обрезкой и фиксированная цена',
          child: Row(
            children: [
              Expanded(child: Text('Наименование товара с очень длинным названием для демонстрации обрезки текста', overflow: TextOverflow.ellipsis, maxLines: 1)),
              SizedBox(width: 12),
              SizedBox(width: 76, child: Text('2 490 ₽', textAlign: TextAlign.end, style: TextStyle(fontWeight: FontWeight.bold))),
            ],
          ),
        ),
        const ExampleCard(
          title: '15. Карточка отзыва со звёздами и датой',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Анна', style: TextStyle(fontWeight: FontWeight.bold)), Text('12.11.2026', style: TextStyle(color: Colors.grey))]),
              SizedBox(height: 6),
              Row(children: [Icon(Icons.star, color: Colors.amber), Icon(Icons.star, color: Colors.amber), Icon(Icons.star, color: Colors.amber), Icon(Icons.star, color: Colors.amber), Icon(Icons.star, color: Colors.amber)]),
              SizedBox(height: 6),
              Text('Всё пришло вовремя, упаковка аккуратная. Покупкой довольна.'),
            ],
          ),
        ),
        const ExampleCard(
          title: '16. Четыре равномерно распределённые кнопки',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [Icon(Icons.favorite_border), Icon(Icons.share), Icon(Icons.bookmark_border), Icon(Icons.more_horiz)],
          ),
        ),
        const ExampleCard(
          title: '17. Колонка профиля с CrossAxisAlignment.start',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text('Александр Иванов', style: TextStyle(fontWeight: FontWeight.bold)), Text('Покупатель с 2024 года'), Text('12 заказов')],
          ),
        ),
        const ExampleCard(
          title: '18. Индикатор трёх этапов заказа',
          child: Row(
            children: [
              _StepNode(number: '1', label: 'Заказ'),
              Expanded(child: Divider(thickness: 2)),
              _StepNode(number: '2', label: 'Оплата'),
              Expanded(child: Divider(thickness: 2)),
              _StepNode(number: '3', label: 'Доставка'),
            ],
          ),
        ),
        const ExampleCard(
          title: '19. Старая и новая цена',
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('3 990 ₽', style: TextStyle(color: Colors.grey, decoration: TextDecoration.lineThrough)),
              SizedBox(width: 10),
              Text('2 490 ₽', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.deepPurple)),
              SizedBox(width: 8),
              Text('−38%', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
            ],
          ),
        ),
        const ExampleCard(
          title: '20. Характеристики автомобиля',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _CarSpec(value: '45 000', label: 'Пробег'),
              SizedBox(height: 34, child: VerticalDivider(width: 1)),
              _CarSpec(value: '2023', label: 'Год'),
              SizedBox(height: 34, child: VerticalDivider(width: 1)),
              _CarSpec(value: '2.0 л', label: 'Мотор'),
            ],
          ),
        ),
      ],
    );
  }
}

class _StepNode extends StatelessWidget {
  const _StepNode({required this.number, required this.label});

  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(radius: 14, child: Text(number)),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}

class _CarSpec extends StatelessWidget {
  const _CarSpec({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}
