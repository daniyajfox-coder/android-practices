import 'package:material_ui/material_ui.dart';

enum OrderStatus { completed, pending, cancelled }

class TodoTask {
  const TodoTask({required this.id, required this.title});

  final int id;
  final String title;
}

class CatalogRecord {
  const CatalogRecord({required this.name, required this.price});

  final String name;
  final int price;
}

class BankTransaction {
  const BankTransaction({
    required this.id,
    required this.title,
    required this.date,
    required this.amount,
    required this.icon,
  });

  final int id;
  final String title;
  final String date;
  final String amount;
  final IconData icon;
}
