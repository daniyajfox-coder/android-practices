import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../widgets/common.dart';

class InteractionsScreen extends StatefulWidget {
  const InteractionsScreen({super.key});

  @override
  State<InteractionsScreen> createState() => _InteractionsScreenState();
}

class _InteractionsScreenState extends State<InteractionsScreen> {
  int _likes = 0;
  int _longPressLikes = 0;
  int _selectedPlan = 0;
  bool _favorite = false;
  bool _paymentLoading = false;
  bool _barrierVisible = false;
  bool _locked = false;
  bool _dragAccepted = false;
  Offset _markerOffset = Offset.zero;
  double _slideValue = 0;
  bool _slidePaid = false;

  Future<void> _pay() async {
    if (_paymentLoading) return;
    setState(() => _paymentLoading = true);
    await Future<void>.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => _paymentLoading = false);
  }

  Future<void> _lockButton() async {
    if (_locked) return;
    setState(() => _locked = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _locked = false);
  }

  @override
  Widget build(BuildContext context) {
    return PracticeSection(
      title: 'Интерактивность и жесты',
      children: [
        ExampleCard(
          title: 'Тема 4. Группа кнопок Material 3',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              FilledButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Действие «Купить»')),
                ),
                child: const Text('Купить'),
              ),
              OutlinedButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Товар добавлен в корзину')),
                ),
                child: const Text('В корзину'),
              ),
              TextButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Открыта информация о товаре')),
                ),
                child: const Text('Подробнее'),
              ),
              IconButton(
                onPressed: () => setState(() => _favorite = !_favorite),
                icon: Icon(_favorite ? Icons.favorite : Icons.favorite_border),
                tooltip: 'Добавить в избранное',
              ),
            ],
          ),
        ),
        ExampleCard(
          title: 'Тема 4. InkWell с чернильным эффектом',
          child: Material(
            color: Colors.deepPurple.shade50,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Карточка нажата'))),
              child: const Padding(
                padding: EdgeInsets.all(18),
                child: Row(children: [Icon(Icons.touch_app), SizedBox(width: 10), Text('Нажмите на карточку')]),
              ),
            ),
          ),
        ),
        ExampleCard(
          title: 'Тема 4. Счётчик двойного тапа',
          child: GestureDetector(
            onDoubleTap: () => setState(() => _likes++),
            child: Container(
              height: 100,
              width: double.infinity,
              decoration: BoxDecoration(color: Colors.pink.shade50, borderRadius: BorderRadius.circular(14)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [const Icon(Icons.favorite, color: Colors.pink, size: 34), Text('Двойное нажатие: $_likes')],
              ),
            ),
          ),
        ),
        ExampleCard(
          title: 'Тема 4. FloatingActionButton.extended',
          child: Align(
            alignment: Alignment.centerRight,
            child: FloatingActionButton.extended(
              heroTag: 'message-fab',
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Открыт новый диалог'))),
              icon: const Icon(Icons.message),
              label: const Text('Написать сообщение'),
            ),
          ),
        ),
        ExampleCard(
          title: 'Тема 4. Перетаскиваемый маркер',
          child: SizedBox(
            height: 130,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(12)),
              child: Stack(
                children: [
                  Positioned(
                    left: 20 + _markerOffset.dx,
                    top: 20 + _markerOffset.dy,
                    child: GestureDetector(
                      onPanUpdate: (details) => setState(() {
                        _markerOffset = Offset(
                          (_markerOffset.dx + details.delta.dx).clamp(0, 180).toDouble(),
                          (_markerOffset.dy + details.delta.dy).clamp(0, 55).toDouble(),
                        );
                      }),
                      child: const CircleAvatar(backgroundColor: Colors.deepPurple, child: Icon(Icons.location_on, color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        ExampleCard(
          title: '31. Кнопка оплаты с индикатором прогресса',
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _paymentLoading ? null : _pay,
              child: _paymentLoading
                  ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Оплатить'),
            ),
          ),
        ),
        ExampleCard(
          title: '32. Масштабирование изображения двумя пальцами',
          child: SizedBox(
            height: 180,
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 4,
              child: Center(child: Image.asset('assets/images/cover.png', fit: BoxFit.contain)),
            ),
          ),
        ),
        ExampleCard(
          title: '33. Переключатель тарифа SegmentedButton',
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('День')),
              ButtonSegment(value: 1, label: Text('Месяц')),
              ButtonSegment(value: 2, label: Text('Год')),
            ],
            selected: {_selectedPlan},
            onSelectionChanged: (value) => setState(() => _selectedPlan = value.first),
          ),
        ),
        ExampleCard(
          title: '34. Перетаскивание товара в корзину',
          child: Column(
            children: [
              Draggable<String>(
                data: 'Кроссовки',
                feedback: Material(color: Colors.transparent, child: Chip(label: Text('Кроссовки'), avatar: Icon(Icons.shopping_bag))),
                childWhenDragging: const Chip(label: Text('Перемещается...')),
                child: const Chip(label: Text('Перетащите товар'), avatar: Icon(Icons.shopping_bag_outlined)),
              ),
              const SizedBox(height: 8),
              DragTarget<String>(
                onAcceptWithDetails: (details) => setState(() => _dragAccepted = true),
                builder: (context, candidates, rejected) => Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: candidates.isNotEmpty ? Colors.green.shade100 : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green),
                  ),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.shopping_cart), const SizedBox(width: 8), Text(_dragAccepted ? 'Товар добавлен' : 'Перетащите сюда')]),
                ),
              ),
            ],
          ),
        ),
        ExampleCard(
          title: '35. HapticFeedback при нажатии',
          child: Material(
            color: Colors.deepPurple.shade50,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                HapticFeedback.lightImpact();
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Лёгкий тактильный отклик запрошен')));
              },
              child: const Padding(padding: EdgeInsets.all(16), child: Center(child: Text('Нажмите для тактильного отклика'))),
            ),
          ),
        ),
        ExampleCard(
          title: '36. Лайки: тап +1, удержание +10',
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              GestureDetector(
                onTap: () => setState(() => _longPressLikes++),
                onLongPress: () => setState(() => _longPressLikes += 10),
                child: const Icon(Icons.favorite, color: Colors.red, size: 38),
              ),
              const SizedBox(width: 14),
              Text('$_longPressLikes лайков'),
            ],
          ),
        ),
        ExampleCard(
          title: '37. Подтверждение платежа свайпом',
          child: LayoutBuilder(
            builder: (context, constraints) {
              final max = (constraints.maxWidth - 52).clamp(0.0, double.infinity).toDouble();
              return Container(
                height: 54,
                decoration: BoxDecoration(color: _slidePaid ? Colors.green : Colors.deepPurple.shade100, borderRadius: BorderRadius.circular(30)),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Text(_slidePaid ? 'Платёж подтверждён' : 'Сдвиньте для оплаты', style: TextStyle(color: _slidePaid ? Colors.white : Colors.deepPurple, fontWeight: FontWeight.bold)),
                    Positioned(
                      left: _slideValue,
                      child: GestureDetector(
                        onHorizontalDragUpdate: _slidePaid ? null : (details) => setState(() => _slideValue = (_slideValue + details.delta.dx).clamp(0, max).toDouble()),
                        onHorizontalDragEnd: (_) => setState(() {
                          if (_slideValue >= max * 0.85) {
                            _slidePaid = true;
                          } else {
                            _slideValue = 0;
                          }
                        }),
                        child: const CircleAvatar(radius: 24, backgroundColor: Colors.deepPurple, child: Icon(Icons.chevron_right, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        ExampleCard(
          title: '38. ModalBarrier блокирует фон',
          child: SizedBox(
            height: 108,
            child: Stack(
              children: [
                Center(child: FilledButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Фон нажимается'))), child: const Text('Нажать фон'))),
                if (!_barrierVisible)
                  Align(
                    alignment: Alignment.topRight,
                    child: TextButton(onPressed: () => setState(() => _barrierVisible = true), child: const Text('Показать барьер')),
                  ),
                if (_barrierVisible) ...[
                  const ModalBarrier(color: Color(0x99000000), dismissible: false),
                  Center(child: FilledButton(onPressed: () => setState(() => _barrierVisible = false), child: const Text('Закрыть слой'))),
                ],
              ],
            ),
          ),
        ),
        ExampleCard(
          title: '39. Блокировка повторных нажатий на 2 секунды',
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _locked ? null : _lockButton,
              child: Text(_locked ? 'Подождите 2 секунды' : 'Нажать один раз'),
            ),
          ),
        ),
        ExampleCard(
          title: '40. Свайп от левого края для возврата',
          child: OutlinedButton.icon(
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SwipeBackDemoScreen())),
            icon: const Icon(Icons.swipe),
            label: const Text('Открыть страницу со свайпом назад'),
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class SwipeBackDemoScreen extends StatelessWidget {
  const SwipeBackDemoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var start = Offset.zero;
    return Scaffold(
      appBar: AppBar(title: const Text('Свайп назад')),
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (details) => start = details.globalPosition,
        onHorizontalDragEnd: (details) {
          if (start.dx < 32 && (details.primaryVelocity ?? 0) > 150) {
            Navigator.of(context).maybePop();
          }
        },
        child: const Center(child: Text('Проведите вправо от левого края экрана')),
      ),
    );
  }
}
