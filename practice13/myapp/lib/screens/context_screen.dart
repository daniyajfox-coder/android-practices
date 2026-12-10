import 'package:material_ui/material_ui.dart';

import '../widgets/context_examples.dart';

class ContextScreen extends StatefulWidget {
  const ContextScreen({super.key});

  @override
  State<ContextScreen> createState() => _ContextScreenState();
}

class _ContextScreenState extends State<ContextScreen> {
  Color _selectedColor = Colors.indigo;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Scaffold(
      appBar: AppBar(title: const Text('BuildContext и темы')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const AdaptiveTitle(),
          const SizedBox(height: 12),
          const ThemeBrightnessLabel(),
          const OrientationLabel(),
          SafeAreaMetrics(topInset: topInset),
          const Text(
            'SafeArea сохраняет контент внутри безопасной области экрана и не дает ему попадать под системные панели и вырезы.',
          ),
          Container(
            height: 36,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: const Text(
              'Цвет из Theme.of(context)',
              style: TextStyle(color: Colors.white),
            ),
          ),
          const Divider(height: 28),
          const Text('Диалог подтверждения и Snackbar'),
          const Wrap(
            spacing: 8,
            children: [
              ConfirmActionButton(),
              UndoActionButton(),
              TimestampSnackButton(),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Поиск и сброс родительской формы'),
          const EmailValidationForm(),
          const Divider(height: 28),
          const KeyboardDismissPanel(),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => Navigator.pushNamed(
              context,
              '/route-details',
              arguments: 'Параметры из ContextScreen',
            ),
            child: const Text('Открыть маршрут с аргументами'),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              CircleAvatar(backgroundColor: _selectedColor),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Цвет: ${_selectedColor.toARGB32().toRadixString(16)}',
                ),
              ),
              FilledButton.tonal(
                onPressed: () async {
                  final color = await showColorDialog(context);
                  if (color != null && mounted)
                    setState(() => _selectedColor = color);
                },
                child: const Text('Выбрать'),
              ),
            ],
          ),
          const LocalThemeCard(),
        ],
      ),
    );
  }
}
