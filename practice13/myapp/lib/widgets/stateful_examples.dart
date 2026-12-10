import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

class LikeButton extends StatefulWidget {
  const LikeButton({super.key});

  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton> {
  bool _liked = false;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => setState(() => _liked = !_liked),
      icon: AnimatedScale(
        scale: _liked ? 1.25 : 1,
        duration: const Duration(milliseconds: 180),
        child: Icon(
          _liked ? Icons.favorite : Icons.favorite_border,
          color: _liked ? Colors.red : Colors.grey,
          size: 30,
        ),
      ),
    );
  }
}

class StopwatchPanel extends StatefulWidget {
  const StopwatchPanel({super.key});

  @override
  State<StopwatchPanel> createState() => _StopwatchPanelState();
}

class _StopwatchPanelState extends State<StopwatchPanel> {
  Timer? _timer;
  int _seconds = 0;

  void _start() {
    if (_timer != null) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _seconds++);
    });
  }

  void _pause() {
    _timer?.cancel();
    _timer = null;
  }

  void _reset() {
    _pause();
    setState(() => _seconds = 0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_seconds % 60).toString().padLeft(2, '0');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$minutes:$seconds',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        Wrap(
          spacing: 8,
          children: [
            FilledButton(onPressed: _start, child: const Text('Старт')),
            OutlinedButton(onPressed: _pause, child: const Text('Пауза')),
            TextButton(onPressed: _reset, child: const Text('Сброс')),
          ],
        ),
      ],
    );
  }
}

class AccordionPanel extends StatefulWidget {
  const AccordionPanel({super.key});

  @override
  State<AccordionPanel> createState() => _AccordionPanelState();
}

class _AccordionPanelState extends State<AccordionPanel> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            title: const Text('Что такое StatefulWidget?'),
            trailing: Icon(_expanded ? Icons.expand_less : Icons.expand_more),
            onTap: () => setState(() => _expanded = !_expanded),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: const Padding(
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                'StatefulWidget хранит конфигурацию, а объект State сохраняет изменяемые данные между перестроениями.',
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 250),
          ),
        ],
      ),
    );
  }
}

class PhoneInput extends StatefulWidget {
  const PhoneInput({super.key});

  @override
  State<PhoneInput> createState() => _PhoneInputState();
}

class _PhoneInputState extends State<PhoneInput> {
  late final TextEditingController _controller;
  bool _formatting = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
    _controller.addListener(_formatPhone);
  }

  void _formatPhone() {
    if (_formatting) return;
    final digits = _controller.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 11 ? digits.substring(0, 11) : digits;
    final buffer = StringBuffer();
    if (limited.isNotEmpty) buffer.write('+${limited[0]}');
    if (limited.length > 1)
      buffer.write(
        ' ${limited.substring(1, limited.length.clamp(1, 4).toInt())}',
      );
    if (limited.length > 4)
      buffer.write(
        ' ${limited.substring(4, limited.length.clamp(4, 7).toInt())}',
      );
    if (limited.length > 7)
      buffer.write(
        '-${limited.substring(7, limited.length.clamp(7, 9).toInt())}',
      );
    if (limited.length > 9) buffer.write('-${limited.substring(9)}');
    final formatted = buffer.toString();
    if (formatted != _controller.text) {
      _formatting = true;
      _controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
      _formatting = false;
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_formatPhone);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      keyboardType: TextInputType.phone,
      decoration: const InputDecoration(
        labelText: 'Телефон',
        hintText: '+7 999 123-45-67',
      ),
    );
  }
}

class LifecyclePanel extends StatefulWidget {
  const LifecyclePanel({super.key});

  @override
  State<LifecyclePanel> createState() => _LifecyclePanelState();
}

class _LifecyclePanelState extends State<LifecyclePanel>
    with WidgetsBindingObserver {
  String _state = 'Приложение активно';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    setState(() => _state = 'Состояние: ${state.name}');
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListTile(
    leading: const Icon(Icons.phone_android),
    title: const Text('Жизненный цикл приложения'),
    subtitle: Text(_state),
  );
}

class ReviewCounter extends StatefulWidget {
  const ReviewCounter({super.key});

  @override
  State<ReviewCounter> createState() => _ReviewCounterState();
}

class _ReviewCounterState extends State<ReviewCounter> {
  static const _limit = 200;
  int _length = 0;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        TextField(
          maxLength: _limit,
          maxLines: 3,
          onChanged: (value) => setState(() => _length = value.length),
          decoration: const InputDecoration(labelText: 'Ваш отзыв'),
        ),
        Text('Осталось ${_limit - _length} из $_limit'),
      ],
    );
  }
}

class CustomTabs extends StatefulWidget {
  const CustomTabs({super.key});

  @override
  State<CustomTabs> createState() => _CustomTabsState();
}

class _CustomTabsState extends State<CustomTabs> {
  int _selected = 0;
  static const _labels = ['Обзор', 'Детали', 'Отзывы'];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: List.generate(
            3,
            (index) => Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: FilledButton.tonal(
                  onPressed: () => setState(() => _selected = index),
                  style: FilledButton.styleFrom(
                    backgroundColor: _selected == index
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                  ),
                  child: Text(_labels[index]),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Text('Выбрана вкладка: ${_labels[_selected]}'),
        ),
      ],
    );
  }
}

class VolumeControl extends StatefulWidget {
  const VolumeControl({super.key});

  @override
  State<VolumeControl> createState() => _VolumeControlState();
}

class _VolumeControlState extends State<VolumeControl> {
  double _value = 0.5;

  @override
  Widget build(BuildContext context) {
    final icon = _value == 0
        ? Icons.volume_off
        : _value < 0.5
        ? Icons.volume_down
        : Icons.volume_up;
    return Row(
      children: [
        Icon(icon),
        Expanded(
          child: Slider(
            value: _value,
            onChanged: (value) => setState(() => _value = value),
          ),
        ),
        Text('${(_value * 100).round()}%'),
      ],
    );
  }
}

class PasswordVisibilityField extends StatefulWidget {
  const PasswordVisibilityField({super.key});

  @override
  State<PasswordVisibilityField> createState() =>
      _PasswordVisibilityFieldState();
}

class _PasswordVisibilityFieldState extends State<PasswordVisibilityField> {
  bool _visible = false;

  @override
  Widget build(BuildContext context) {
    return TextField(
      obscureText: !_visible,
      decoration: InputDecoration(
        labelText: 'Пароль',
        suffixIcon: IconButton(
          icon: Icon(_visible ? Icons.visibility_off : Icons.visibility),
          onPressed: () => setState(() => _visible = !_visible),
        ),
      ),
    );
  }
}

class SmsCodeInput extends StatefulWidget {
  const SmsCodeInput({super.key});

  @override
  State<SmsCodeInput> createState() => _SmsCodeInputState();
}

class _SmsCodeInputState extends State<SmsCodeInput> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _focusNodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(4, (_) => TextEditingController());
    _focusNodes = List.generate(4, (_) => FocusNode());
  }

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.dispose();
    }
    for (final node in _focusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(
        4,
        (index) => SizedBox(
          width: 52,
          child: TextField(
            controller: _controllers[index],
            focusNode: _focusNodes[index],
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            textAlign: TextAlign.center,
            maxLength: 1,
            decoration: const InputDecoration(counterText: ''),
            onChanged: (value) {
              if (value.isNotEmpty && index < 3)
                _focusNodes[index + 1].requestFocus();
              if (value.isEmpty && index > 0)
                _focusNodes[index - 1].requestFocus();
            },
          ),
        ),
      ),
    );
  }
}

class DidUpdateColorButton extends StatefulWidget {
  const DidUpdateColorButton({
    super.key,
    required this.color,
    required this.onPressed,
  });

  final Color color;
  final VoidCallback onPressed;

  @override
  State<DidUpdateColorButton> createState() => _DidUpdateColorButtonState();
}

class _DidUpdateColorButtonState extends State<DidUpdateColorButton> {
  late Color _color;

  @override
  void initState() {
    super.initState();
    _color = widget.color;
  }

  @override
  void didUpdateWidget(covariant DidUpdateColorButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.color != widget.color) _color = widget.color;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextButton(
        onPressed: widget.onPressed,
        child: const Text(
          'Цвет меняется через didUpdateWidget',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}

class DelayedMountedUpdate extends StatefulWidget {
  const DelayedMountedUpdate({super.key});

  @override
  State<DelayedMountedUpdate> createState() => _DelayedMountedUpdateState();
}

class _DelayedMountedUpdateState extends State<DelayedMountedUpdate> {
  bool _finished = false;
  bool _loading = false;

  Future<void> _wait() async {
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() {
      _loading = false;
      _finished = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            _finished
                ? 'Асинхронное обновление завершено'
                : 'Обновление после задержки',
          ),
        ),
        FilledButton.tonal(
          onPressed: _loading ? null : _wait,
          child: Text(_loading ? 'Ожидание' : 'Запустить'),
        ),
      ],
    );
  }
}
