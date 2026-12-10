import 'package:material_ui/material_ui.dart';

import '../widgets/keys_examples.dart';

class KeysScreen extends StatelessWidget {
  const KeysScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ключи и сохранение State')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          Text('Перестановка с ValueKey'),
          SizedBox(height: 8),
          ReorderTasks(),
          Divider(height: 28),
          Text('Сохранение состояния при перестановке'),
          ColorKeyExperiment(),
          Divider(height: 28),
          Text('Удаление свайпом с уникальным ключом'),
          DismissibleTasks(),
          Divider(height: 28),
          Text('Сброс пяти полей через GlobalKey<FormState>'),
          FiveFieldResetForm(),
          Divider(height: 28),
          Text('Позиция прокрутки и PageStorageKey'),
          ScrollStorageTabs(),
          Divider(height: 28),
          SwitchIconDemo(),
          Text('ObjectKey для записей каталога'),
          ObjectKeyCatalog(),
          Divider(height: 28),
          CalculatorResetDemo(),
          Text('Сброс состояния секундомера через UniqueKey'),
          TimerResetDemo(),
          MeasuredCard(),
          CoordinateProbe(),
          Text('Каждая форма получает отдельный GlobalKey'),
          DistinctGlobalKeys(),
          Text(
            'Перемещение StatefulWidget с сохранением состояния через GlobalKey',
          ),
          MovablePlayerDemo(),
        ],
      ),
    );
  }
}
