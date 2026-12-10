import 'package:clock/clock.dart';
import 'package:core_utils/core_utils.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final initials = initialsFor(title);
    final year = DateFormat('yyyy').format(clock.now());
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(initials)),
        title: Text(title),
        subtitle: Text('$subtitle · $year'),
      ),
    );
  }
}
