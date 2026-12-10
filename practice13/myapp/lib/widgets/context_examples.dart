import 'package:material_ui/material_ui.dart';

Future<bool?> showConfirmDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Подтвердить действие?'),
      content: const Text('Изменения будут применены.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(dialogContext, true),
          child: const Text('Подтвердить'),
        ),
      ],
    ),
  );
}

Future<Color?> showColorDialog(BuildContext context) {
  const colors = [Colors.indigo, Colors.teal, Colors.deepOrange, Colors.purple];
  return showDialog<Color>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Выберите цвет'),
      content: Wrap(
        spacing: 12,
        children: colors
            .map(
              (color) => InkWell(
                onTap: () => Navigator.pop(dialogContext, color),
                child: CircleAvatar(backgroundColor: color),
              ),
            )
            .toList(),
      ),
    ),
  );
}

class AdaptiveTitle extends StatelessWidget {
  const AdaptiveTitle({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context).width * 0.05;
    return Text(
      'Адаптивный заголовок',
      style: TextStyle(fontSize: size, fontWeight: FontWeight.bold),
    );
  }
}

class ConfirmActionButton extends StatelessWidget {
  const ConfirmActionButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: () async {
        final result = await showConfirmDialog(context);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result == true ? 'Подтверждено' : 'Отменено')),
        );
      },
      child: const Text('Открыть диалог'),
    );
  }
}

class UndoActionButton extends StatefulWidget {
  const UndoActionButton({super.key});

  @override
  State<UndoActionButton> createState() => _UndoActionButtonState();
}

class _UndoActionButtonState extends State<UndoActionButton> {
  bool _actionApplied = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FilledButton.tonal(
          onPressed: () {
            setState(() => _actionApplied = true);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Действие выполнено'),
                action: SnackBarAction(
                  label: 'Отменить',
                  onPressed: () {
                    if (!mounted) return;
                    setState(() => _actionApplied = false);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Действие отменено')),
                    );
                  },
                ),
              ),
            );
          },
          child: const Text('Показать SnackBar'),
        ),
        Text(_actionApplied ? 'Состояние: выполнено' : 'Состояние: отменено'),
      ],
    );
  }
}

class ThemeBrightnessLabel extends StatelessWidget {
  const ThemeBrightnessLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    return Text(dark ? 'Активна темная тема' : 'Активна светлая тема');
  }
}

class FormResetButton extends StatelessWidget {
  const FormResetButton({super.key});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () => Form.maybeOf(context)?.reset(),
      child: const Text('Сбросить вложенную форму'),
    );
  }
}

class SafeAreaMetrics extends StatelessWidget {
  const SafeAreaMetrics({super.key, required this.topInset});

  final double topInset;

  @override
  Widget build(BuildContext context) {
    return Text(
      'Верхний системный отступ: ${topInset.toStringAsFixed(1)} логических px',
    );
  }
}

class KeyboardDismissPanel extends StatelessWidget {
  const KeyboardDismissPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusScope.of(context).unfocus(),
      child: const Padding(
        padding: EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(decoration: InputDecoration(labelText: 'Поле ввода')),
            SizedBox(height: 8),
            Text('Нажмите на свободную область, чтобы закрыть клавиатуру.'),
          ],
        ),
      ),
    );
  }
}

class LocalThemeCard extends StatelessWidget {
  const LocalThemeCard({super.key});

  @override
  Widget build(BuildContext context) {
    final local = Theme.of(context).copyWith(
      colorScheme: Theme.of(context).colorScheme
          .copyWith(primary: Colors.deepOrange),
    );
    return Theme(
      data: local,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Локальная тема карточки'),
              ElevatedButton(
                onPressed: () {},
                child: const Text('Кнопка локальной темы'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OrientationLabel extends StatelessWidget {
  const OrientationLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final orientation = MediaQuery.orientationOf(context);
    return Text(
      orientation == Orientation.landscape
          ? 'Альбомная ориентация'
          : 'Портретная ориентация',
    );
  }
}

class TimestampSnackButton extends StatelessWidget {
  const TimestampSnackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () {
        final time = TimeOfDay.now().format(context);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Нажатие: $time')));
      },
      child: const Text('Показать время нажатия'),
    );
  }
}

class FormValidateButton extends StatelessWidget {
  const FormValidateButton({super.key});

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: () => Form.maybeOf(context)?.validate(),
      child: const Text('Проверить email'),
    );
  }
}

class EmailValidationForm extends StatelessWidget {
  const EmailValidationForm({super.key});

  @override
  Widget build(BuildContext context) {
    return Form(
      child: Column(
        children: [
          TextFormField(
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email'),
            validator: (value) =>
                value != null && RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value)
                ? null
                : 'Введите корректный email',
          ),
          const Row(
            children: [
              Expanded(child: FormValidateButton()),
              SizedBox(width: 8),
              FormResetButton(),
            ],
          ),
        ],
      ),
    );
  }
}
