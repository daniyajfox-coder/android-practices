import 'package:material_ui/material_ui.dart';

import '../models/practice_models.dart';

class SpecialistCard extends StatelessWidget {
  const SpecialistCard({
    super.key,
    required this.name,
    required this.role,
    required this.onContact,
  });

  final String name;
  final String role;
  final VoidCallback onContact;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person)),
        title: Text(name),
        subtitle: Text(role),
        trailing: FilledButton.tonal(
          onPressed: onContact,
          child: const Text('Связаться'),
        ),
      ),
    );
  }
}

class AttributeTile extends StatelessWidget {
  const AttributeTile({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Text(value),
    );
  }
}

class RatingStars extends StatelessWidget {
  const RatingStars({super.key, this.rating = 4.5});

  final double rating;

  @override
  Widget build(BuildContext context) {
    final value = rating.clamp(0, 5).toDouble();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        final icon = value >= index + 1
            ? Icons.star
            : value >= index + 0.5
            ? Icons.star_half
            : Icons.star_border;
        return Icon(icon, color: Colors.amber.shade700, size: 22);
      }),
    );
  }
}

class OrderStatusBadge extends StatelessWidget {
  const OrderStatusBadge({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      OrderStatus.completed => Colors.green,
      OrderStatus.pending => Colors.orange,
      OrderStatus.cancelled => Colors.red,
    };
    final label = switch (status) {
      OrderStatus.completed => 'Завершен',
      OrderStatus.pending => 'Ожидает',
      OrderStatus.cancelled => 'Отменен',
    };
    return Chip(
      label: Text(label),
      backgroundColor: color.withValues(alpha: 0.12),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600),
      side: BorderSide.none,
    );
  }
}

class ProgressPercent extends StatelessWidget {
  const ProgressPercent({super.key, required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final value = progress.clamp(0, 1).toDouble();
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 26,
        child: Stack(
          fit: StackFit.expand,
          children: [
            LinearProgressIndicator(
              value: value,
              backgroundColor: Colors.black12,
            ),
            Center(
              child: Text(
                '${(value * 100).round()}%',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class QuoteCard extends StatelessWidget {
  const QuoteCard({super.key, required this.quote, required this.author});

  final String quote;
  final String author;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(width: 4, color: Theme.of(context).colorScheme.primary),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quote,
                      style: const TextStyle(fontStyle: FontStyle.italic),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      author,
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.owner,
    required this.number,
    required this.balance,
  });

  final String owner;
  final String number;
  final String balance;

  @override
  Widget build(BuildContext context) {
    final masked = number.length > 4
        ? '••••  ••••  ••••  ${number.substring(number.length - 4)}'
        : '••••';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF283B83), Color(0xFF697BD1)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.credit_card, color: Colors.white),
          const SizedBox(height: 20),
          Text(
            masked,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              letterSpacing: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(owner, style: const TextStyle(color: Colors.white70)),
              Text(
                balance,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SettingSwitchTile extends StatelessWidget {
  const SettingSwitchTile({
    super.key,
    required this.title,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(title),
      value: value,
      onChanged: onChanged,
    );
  }
}

class CategoryChip extends StatelessWidget {
  const CategoryChip({
    super.key,
    required this.label,
    required this.count,
    required this.onTap,
  });

  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      onPressed: onTap,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 10,
            backgroundColor: Colors.black12,
            child: Text('$count', style: const TextStyle(fontSize: 11)),
          ),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.onReset});

  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.search_off,
          size: 54,
          color: Theme.of(context).colorScheme.secondary,
        ),
        const SizedBox(height: 12),
        Text(
          'Ничего не найдено',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        OutlinedButton(
          onPressed: onReset,
          child: const Text('Сбросить фильтр'),
        ),
      ],
    );
  }
}

class CourseDiscountCard extends StatelessWidget {
  const CourseDiscountCard({
    super.key,
    required this.title,
    required this.teacher,
    required this.oldPrice,
    required this.price,
  });

  final String title;
  final String teacher;
  final int oldPrice;
  final int price;

  @override
  Widget build(BuildContext context) {
    final discount = oldPrice > 0
        ? ((oldPrice - price) / oldPrice * 100).round()
        : 0;
    return Card(
      child: ListTile(
        title: Text(title),
        subtitle: Text('$teacher · $oldPrice ₽'),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$price ₽',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            Text('−$discount%', style: const TextStyle(color: Colors.green)),
          ],
        ),
      ),
    );
  }
}

class NetworkStatusIndicator extends StatelessWidget {
  const NetworkStatusIndicator({super.key, required this.isOnline});

  final bool isOnline;

  @override
  Widget build(BuildContext context) {
    final color = isOnline ? Colors.green : Colors.grey;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 8),
        Text(isOnline ? 'Онлайн' : 'Офлайн'),
      ],
    );
  }
}

class IconTextButton extends StatelessWidget {
  const IconTextButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
