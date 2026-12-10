import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../widgets/common.dart';

class FormsScreen extends StatefulWidget {
  const FormsScreen({super.key});

  @override
  State<FormsScreen> createState() => _FormsScreenState();
}

class _FormsScreenState extends State<FormsScreen> {
  final _registrationKey = GlobalKey<FormState>();
  final _passwordDemoKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  final _styledController = TextEditingController();
  final _amountController = TextEditingController();
  final _reviewController = TextEditingController();
  final _searchController = TextEditingController();
  final _addressController = TextEditingController();
  final _termController = TextEditingController(text: '12');
  final _feedbackEmailController = TextEditingController();
  final _pinControllers = List.generate(4, (_) => TextEditingController());
  final _pinFocusNodes = List.generate(4, (_) => FocusNode());
  bool _pushEnabled = true;
  bool _accepted = false;
  bool _urgent = false;
  bool _photoAttached = false;
  String? _city;
  String? _paymentMethod;
  String? _checkoutPaymentMethod;
  String? _deliveryTime;
  String? _feedbackCategory;
  DateTime? _birthDate;
  double _loanAmount = 150000;
  int _rating = 4;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _styledController.dispose();
    _amountController.dispose();
    _reviewController.dispose();
    _searchController.dispose();
    _addressController.dispose();
    _termController.dispose();
    _feedbackEmailController.dispose();
    for (final controller in _pinControllers) {
      controller.dispose();
    }
    for (final node in _pinFocusNodes) {
      node.dispose();
    }
    super.dispose();
  }

  bool _isValidEmail(String value) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value.trim());
  }

  String? _passwordValidator(String? value) {
    final password = value ?? '';
    if (password.length < 8) return 'Минимум 8 символов';
    if (!RegExp(r'\d').hasMatch(password)) return 'Добавьте хотя бы одну цифру';
    return null;
  }

  void _submitRegistration() {
    final valid = _registrationKey.currentState?.validate() ?? false;
    if (!valid) return;
    if (!_accepted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Необходимо принять оферту')));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Регистрация проверена')));
  }

  @override
  Widget build(BuildContext context) {
    return PracticeSection(
      title: 'Формы и валидация',
      children: [
        ExampleCard(
          title: 'Тема 5. Поле пароля: 8 символов и цифра',
          child: Form(
            key: _passwordDemoKey,
            child: Column(
              children: [
                TextFormField(
                  obscureText: true,
                  validator: _passwordValidator,
                  decoration: const InputDecoration(labelText: 'Пароль', prefixIcon: Icon(Icons.lock_outline)),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      final valid = _passwordDemoKey.currentState?.validate() ?? false;
                      if (valid) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Пароль соответствует требованиям')),
                        );
                      }
                    },
                    child: const Text('Проверить пароль'),
                  ),
                ),
              ],
            ),
          ),
        ),
        ExampleCard(
          title: 'Тема 5. Поле с рамкой, подсказкой и очисткой',
          child: TextField(
            controller: _styledController,
            decoration: InputDecoration(
              hintText: 'Введите текст',
              prefixIcon: const Icon(Icons.edit),
              suffixIcon: _styledController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () => setState(_styledController.clear),
                      icon: const Icon(Icons.clear),
                    ),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        ExampleCard(
          title: 'Тема 5. Переключатель push-уведомлений',
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Push-уведомления'),
            value: _pushEnabled,
            onChanged: (value) => setState(() => _pushEnabled = value),
          ),
        ),
        ExampleCard(
          title: 'Тема 5. Город доставки через DropdownMenu',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownMenu<String>(
                initialSelection: _city,
                expandedInsets: EdgeInsets.zero,
                label: const Text('Город'),
                dropdownMenuEntries: const [
                  DropdownMenuEntry(value: 'Лондон', label: 'Лондон'),
                  DropdownMenuEntry(value: 'Манчестер', label: 'Манчестер'),
                  DropdownMenuEntry(value: 'Бирмингем', label: 'Бирмингем'),
                  DropdownMenuEntry(value: 'Ливерпуль', label: 'Ливерпуль'),
                ],
                onSelected: (value) => setState(() => _city = value),
              ),
              if (_city != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text('Выбран город: $_city')),
            ],
          ),
        ),
        ExampleCard(
          title: 'Тема 5. Сумма только цифрами',
          child: TextField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(labelText: 'Сумма платежа', suffixText: '₽'),
          ),
        ),
        ExampleCard(
          title: '41. Регистрация с комплексной валидацией',
          child: Form(
            key: _registrationKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'ФИО'),
                  validator: (value) {
                    final parts = (value ?? '').trim().split(RegExp(r'\s+')).where((part) => part.isNotEmpty);
                    return parts.length < 2 ? 'Введите имя и фамилию' : null;
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Телефон'),
                  validator: (value) => (value == null || value.replaceAll(RegExp(r'\D'), '').length < 10) ? 'Введите корректный телефон' : null,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Пароль'),
                  validator: _passwordValidator,
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _confirmController,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Повторите пароль'),
                  validator: (value) => value != _passwordController.text ? 'Пароли не совпадают' : null,
                ),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _accepted,
                  onChanged: (value) => setState(() => _accepted = value ?? false),
                  title: const Text('Принимаю условия оферты'),
                  controlAffinity: ListTileControlAffinity.leading,
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(onPressed: _submitRegistration, child: const Text('Зарегистрироваться')),
                ),
              ],
            ),
          ),
        ),
        ExampleCard(
          title: '42. Способ оплаты через RadioListTile',
          child: RadioGroup<String>(
            groupValue: _paymentMethod,
            onChanged: (value) => setState(() => _paymentMethod = value),
            child: Column(
              children: [
                for (final method in ['Карта', 'СБП', 'Наличные'])
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(method),
                    value: method,
                  ),
              ],
            ),
          ),
        ),
        ExampleCard(
          title: '43. PIN-код из четырёх полей с автопереходом',
          child: Row(
            children: List.generate(4, (index) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: index == 3 ? 0 : 8),
                child: TextFormField(
                  controller: _pinControllers[index],
                  focusNode: _pinFocusNodes[index],
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  maxLength: 1,
                  obscureText: true,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(counterText: '', border: OutlineInputBorder()),
                  onChanged: (value) {
                    if (value.isNotEmpty && index < 3) _pinFocusNodes[index + 1].requestFocus();
                    if (value.isEmpty && index > 0) _pinFocusNodes[index - 1].requestFocus();
                  },
                ),
              ),
            )),
          ),
        ),
        ExampleCard(
          title: '44. Отзыв с рейтингом и прикреплением фото',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: List.generate(5, (index) => IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => setState(() => _rating = index + 1),
                  icon: Icon(index < _rating ? Icons.star : Icons.star_border, color: Colors.amber),
                )),
              ),
              TextField(controller: _reviewController, maxLines: 5, decoration: const InputDecoration(labelText: 'Ваш отзыв')),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () => setState(() => _photoAttached = !_photoAttached),
                  icon: Icon(_photoAttached ? Icons.check_circle : Icons.add_a_photo),
                  label: Text(_photoAttached ? 'Фото прикреплено' : 'Прикрепить фото'),
                ),
              ),
            ],
          ),
        ),
        ExampleCard(
          title: '45. Поиск с появляющейся кнопкой очистки',
          child: TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: 'Поиск товаров',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {});
                      },
                      icon: const Icon(Icons.close),
                    ),
            ),
          ),
        ),
        ExampleCard(
          title: '46. Калькулятор кредита с Slider',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Сумма: ${_loanAmount.round()} ₽', style: const TextStyle(fontWeight: FontWeight.bold)),
              Slider(
                min: 50000,
                max: 500000,
                divisions: 45,
                value: _loanAmount,
                label: '${_loanAmount.round()} ₽',
                onChanged: (value) => setState(() => _loanAmount = value),
              ),
              TextField(
                controller: _termController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Срок выплат (месяцев)'),
              ),
            ],
          ),
        ),
        ExampleCard(
          title: '47. Дата рождения через системный календарь',
          child: InkWell(
            onTap: () async {
              final selected = await showDatePicker(
                context: context,
                initialDate: DateTime(2000),
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              );
              if (selected != null) setState(() => _birthDate = selected);
            },
            child: InputDecorator(
              decoration: const InputDecoration(labelText: 'Дата рождения', suffixIcon: Icon(Icons.calendar_month)),
              child: Text(_birthDate == null ? 'Выберите дату' : '${_birthDate!.day.toString().padLeft(2, '0')}.${_birthDate!.month.toString().padLeft(2, '0')}.${_birthDate!.year}'),
            ),
          ),
        ),
        ExampleCard(
          title: '48. Оформление заказа с проверкой обязательных полей',
          child: Column(
            children: [
              TextField(controller: _addressController, decoration: const InputDecoration(labelText: 'Адрес доставки'), onChanged: (_) => setState(() {})),
              const SizedBox(height: 10),
              DropdownMenu<String>(
                expandedInsets: EdgeInsets.zero,
                label: const Text('Время доставки'),
                dropdownMenuEntries: const [
                  DropdownMenuEntry(value: '10:00–12:00', label: '10:00–12:00'),
                  DropdownMenuEntry(value: '12:00–14:00', label: '12:00–14:00'),
                  DropdownMenuEntry(value: '18:00–20:00', label: '18:00–20:00'),
                ],
                onSelected: (value) => setState(() => _deliveryTime = value),
              ),
              const SizedBox(height: 8),
              DropdownMenu<String>(
                expandedInsets: EdgeInsets.zero,
                label: const Text('Способ оплаты'),
                dropdownMenuEntries: const [
                  DropdownMenuEntry(value: 'Карта', label: 'Карта'),
                  DropdownMenuEntry(value: 'Наличные', label: 'Наличные'),
                  DropdownMenuEntry(value: 'СБП', label: 'СБП'),
                ],
                onSelected: (value) => setState(() => _checkoutPaymentMethod = value),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _addressController.text.trim().isEmpty || _deliveryTime == null || _checkoutPaymentMethod == null
                      ? null
                      : () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Заказ готов к оформлению'))),
                  child: const Text('Оформить заказ'),
                ),
              ),
            ],
          ),
        ),
        ExampleCard(
          title: '49. Обратная связь: категория, email и срочность',
          child: Column(
            children: [
              DropdownMenu<String>(
                expandedInsets: EdgeInsets.zero,
                label: const Text('Категория проблемы'),
                dropdownMenuEntries: const [
                  DropdownMenuEntry(value: 'Оплата', label: 'Оплата'),
                  DropdownMenuEntry(value: 'Доставка', label: 'Доставка'),
                  DropdownMenuEntry(value: 'Возврат', label: 'Возврат'),
                ],
                onSelected: (value) => setState(() => _feedbackCategory = value),
              ),
              const SizedBox(height: 10),
              TextField(controller: _feedbackEmailController, keyboardType: TextInputType.emailAddress, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Email')),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Срочный вопрос'),
                value: _urgent,
                onChanged: (value) => setState(() => _urgent = value),
              ),
              FilledButton(
                onPressed: _feedbackCategory == null || !_isValidEmail(_feedbackEmailController.text)
                    ? null
                    : () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Обращение подготовлено'))),
                child: const Text('Отправить обращение'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
