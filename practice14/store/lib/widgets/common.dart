import 'package:material_ui/material_ui.dart';

class ExampleCard extends StatelessWidget {
  const ExampleCard({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

class PracticeSection extends StatelessWidget {
  const PracticeSection({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 28),
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        ...children,
      ],
    );
  }
}

class NumberDot extends StatelessWidget {
  const NumberDot({super.key, required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 13,
      child: Text(number, style: const TextStyle(fontSize: 12)),
    );
  }
}
