import 'package:material_ui/material_ui.dart';

import '../models/practice_models.dart';
import '../widgets/stateless_examples.dart';

class BankScreen extends StatefulWidget {
  const BankScreen({super.key});

  @override
  State<BankScreen> createState() => _BankScreenState();
}

class _BankScreenState extends State<BankScreen> {
  int _nextTransactionId = 5;

  final List<BankTransaction> _transactions = [
    const BankTransaction(
      id: 1,
      title: 'Продукты',
      date: 'Сегодня, 09:42',
      amount: '−2 450 ₽',
      icon: Icons.shopping_basket,
    ),
    const BankTransaction(
      id: 2,
      title: 'Кофейня',
      date: 'Вчера, 18:20',
      amount: '−390 ₽',
      icon: Icons.coffee,
    ),
    const BankTransaction(
      id: 3,
      title: 'Зарплата',
      date: '3 декабря',
      amount: '+85 000 ₽',
      icon: Icons.account_balance_wallet,
    ),
    const BankTransaction(
      id: 4,
      title: 'Такси',
      date: '2 декабря',
      amount: '−740 ₽',
      icon: Icons.local_taxi,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: BankAppBar(
        onNotifications: () => _showMessage('Новых уведомлений: 3'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(top: 16, bottom: 24),
          children: [
            const BankCardsSection(),
            QuickActionsSection(onAction: _showMessage),
            RecentTransactionsSection(
              transactions: _transactions,
              onRepeat: _repeatTransaction,
            ),
          ],
        ),
      ),
    );
  }

  void _repeatTransaction(BankTransaction transaction) {
    final repeated = BankTransaction(
      id: _nextTransactionId++,
      title: transaction.title,
      date: 'Только что',
      amount: transaction.amount,
      icon: transaction.icon,
    );
    setState(() => _transactions.insert(0, repeated));
    _showMessage('Платеж повторен: ${transaction.title}');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}

class BankAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BankAppBar({super.key, required this.onNotifications});

  final VoidCallback onNotifications;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text(
        'Мой банк',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
      foregroundColor: Colors.white,
      flexibleSpace: const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF263A82), Color(0xFF6579D1)],
          ),
        ),
      ),
      actions: [
        IconButton(
          onPressed: onNotifications,
          icon: const Badge(
            label: Text('3'),
            child: Icon(Icons.notifications_outlined),
          ),
        ),
      ],
    );
  }
}

class BankCardsSection extends StatelessWidget {
  const BankCardsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Мои карты', style: Theme.of(context).textTheme.titleLarge),
              TextButton(onPressed: () {}, child: const Text('Все карты')),
            ],
          ),
        ),
        SizedBox(
          height: 178,
          child: PageView(
            children: const [
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: BalanceCard(
                  owner: 'A. IVANOV',
                  number: '2200123412345678',
                  balance: '₽ 245 890',
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 6),
                child: BalanceCard(
                  owner: 'A. IVANOV',
                  number: '5200111198765432',
                  balance: '₽ 38 420',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class QuickActionsSection extends StatelessWidget {
  const QuickActionsSection({super.key, required this.onAction});

  final ValueChanged<String> onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 22, 16, 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Быстрые действия',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        Row(
          children: [
            _QuickAction(
              icon: Icons.swap_horiz,
              label: 'Перевод',
              onTap: () => onAction('Перевод'),
            ),
            _QuickAction(
              icon: Icons.phone_android,
              label: 'Телефон',
              onTap: () => onAction('Пополнение телефона'),
            ),
            _QuickAction(
              icon: Icons.receipt_long,
              label: 'Платежи',
              onTap: () => onAction('Платежи'),
            ),
            _QuickAction(
              icon: Icons.qr_code_scanner,
              label: 'Оплата',
              onTap: () => onAction('Оплата по QR'),
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                child: Icon(icon),
              ),
              const SizedBox(height: 6),
              Text(label, style: Theme.of(context).textTheme.labelMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class RecentTransactionsSection extends StatelessWidget {
  const RecentTransactionsSection({
    super.key,
    required this.transactions,
    required this.onRepeat,
  });

  final List<BankTransaction> transactions;
  final ValueChanged<BankTransaction> onRepeat;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Последние операции',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              TextButton(onPressed: () {}, child: const Text('История')),
            ],
          ),
        ),
        ...transactions.map(
          (transaction) => TransactionTile(
            key: ValueKey(transaction.id),
            transaction: transaction,
            onRepeat: onRepeat,
          ),
        ),
      ],
    );
  }
}

class TransactionTile extends StatelessWidget {
  const TransactionTile({
    super.key,
    required this.transaction,
    required this.onRepeat,
  });

  final BankTransaction transaction;
  final ValueChanged<BankTransaction> onRepeat;

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey('dismiss-${transaction.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        color: Colors.green.shade100,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [Icon(Icons.replay), SizedBox(width: 8), Text('Повторить')],
        ),
      ),
      confirmDismiss: (_) async {
        onRepeat(transaction);
        return false;
      },
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: Colors.indigo.shade50,
            child: Icon(transaction.icon, color: Colors.indigo),
          ),
          title: Text(transaction.title),
          subtitle: Text(transaction.date),
          trailing: Text(
            transaction.amount,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}
