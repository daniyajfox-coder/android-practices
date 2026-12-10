import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../widgets/common.dart';

class BasicsScreen extends StatelessWidget {
  const BasicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return PracticeSection(
      title: 'Контейнеры и геометрия',
      children: [
        const ExampleCard(
          title: 'Тема 1. Градиентный квадрат 120 × 120',
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue, Colors.deepPurple],
                ),
                borderRadius: BorderRadius.all(Radius.circular(24)),
              ),
              child: SizedBox(width: 120, height: 120),
            ),
          ),
        ),
        const ExampleCard(
          title: 'Тема 1. Отступ через Padding',
          child: ColoredBox(
            color: Color(0xFFEDE7F6),
            child: Padding(
              padding: EdgeInsets.all(8),
              child: Text('Отступ задаётся родителем, а не margin дочернего элемента'),
            ),
          ),
        ),
        const ExampleCard(
          title: 'Тема 1. Align — бейдж в углу',
          child: SizedBox(
            height: 84,
            width: double.infinity,
            child: DecoratedBox(
              decoration: BoxDecoration(color: Color(0xFFF3F0F8)),
              child: Align(
                alignment: Alignment.topRight,
                child: CircleAvatar(
                  radius: 10,
                  backgroundColor: Colors.red,
                  child: Text('3', style: TextStyle(fontSize: 10, color: Colors.white)),
                ),
              ),
            ),
          ),
        ),
        ExampleCard(
          title: 'Тема 1. SizedBox между полями',
          child: Column(
            children: const [
              TextField(decoration: InputDecoration(labelText: 'Имя')),
              SizedBox(height: 24),
              TextField(decoration: InputDecoration(labelText: 'Фамилия')),
            ],
          ),
        ),
        ExampleCard(
          title: 'Тема 1. Круглый аватар через BoxShape.circle',
          child: Center(
            child: Container(
              width: 88,
              height: 88,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                image: DecorationImage(
                  image: AssetImage('assets/images/avatar.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
        ExampleCard(
          title: '1. Карточка баланса с неоновым свечением',
          child: Center(
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF34236F), Color(0xFF7455D9)],
                ),
                borderRadius: BorderRadius.all(Radius.circular(18)),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x887B61FF),
                    spreadRadius: 4,
                    blurRadius: 16,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Доступный баланс', style: TextStyle(color: Colors.white70)),
                  SizedBox(height: 8),
                  Text('₽ 84 520,00', style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ),
        ExampleCard(
          title: '2. Аватар поверх обложки профиля',
          child: SizedBox(
            height: 150,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.bottomCenter,
              children: [
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset('assets/images/cover.png', fit: BoxFit.cover),
                  ),
                ),
                Positioned(
                  bottom: -24,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                    child: const CircleAvatar(
                      radius: 34,
                      backgroundImage: AssetImage('assets/images/avatar.png'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const ExampleCard(
          title: '3. Квадратная плитка AspectRatio',
          child: Center(
            child: SizedBox(
              width: 120,
              child: AspectRatio(
                aspectRatio: 1,
                child: ColoredBox(
                  color: Color(0xFFDCD3F5),
                  child: Center(child: Icon(Icons.qr_code, size: 42)),
                ),
              ),
            ),
          ),
        ),
        const ExampleCard(
          title: '4. Область загрузки с пунктирной рамкой',
          child: CustomPaint(
            painter: DottedBorderPainter(),
            child: SizedBox(
              width: double.infinity,
              height: 100,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Icon(Icons.cloud_upload_outlined), SizedBox(height: 6), Text('Перетащите файл сюда')],
              ),
            ),
          ),
        ),
        Builder(
          builder: (context) => ExampleCard(
            title: '5. Нижний адаптивный отступ',
            child: Padding(
              padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
              child: const Text('Высота нижнего системного отступа учитывается через MediaQuery.'),
            ),
          ),
        ),
        ExampleCard(
          title: '6. Максимальная ширина карточки 400 px',
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 400),
              child: ListTile(
                tileColor: Color(0xFFEDE7F6),
                leading: Icon(Icons.credit_card),
                title: Text('Карточка с ограниченной шириной'),
              ),
            ),
          ),
        ),
        const ExampleCard(
          title: '7. Индикатор онлайн в Stack',
          child: Center(
            child: Stack(
              children: [
                CircleAvatar(radius: 32, backgroundImage: AssetImage('assets/images/avatar.png')),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: CircleAvatar(radius: 8, backgroundColor: Colors.green, child: CircleAvatar(radius: 5, backgroundColor: Colors.white)),
                ),
              ],
            ),
          ),
        ),
        const ExampleCard(
          title: '8. Заголовок по центру, версия снизу',
          child: SizedBox(
            height: 130,
            child: Column(
              children: [
                Spacer(),
                Center(child: Text('Личный кабинет', style: TextStyle(fontWeight: FontWeight.bold))),
                Spacer(),
                Align(alignment: Alignment.bottomCenter, child: Text('Версия 1.0.0', style: TextStyle(color: Colors.grey))),
              ],
            ),
          ),
        ),
        ExampleCard(
          title: '9. Карточка тарифа с ярлыком «Хит»',
          child: SizedBox(
            height: 110,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                Positioned.fill(
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(color: const Color(0xFFF1EDFA), borderRadius: BorderRadius.circular(16)),
                    child: const Text('Премиум\n499 ₽ / месяц'),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: -28,
                  child: Transform.rotate(
                    angle: 0.785398,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 34, vertical: 5),
                      color: Colors.deepOrange,
                      child: const Text('ХИТ', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        ExampleCard(
          title: '10. Эффект матового стекла',
          child: Container(
            height: 120,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              image: DecorationImage(image: AssetImage('assets/images/cover.png'), fit: BoxFit.cover),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  color: Colors.white.withValues(alpha: 0.28),
                  child: const Text('Frosted glass', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class DottedBorderPainter extends CustomPainter {
  const DottedBorderPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.deepPurple
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    const dash = 6.0;
    const gap = 4.0;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(12)));
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + dash).clamp(0.0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
