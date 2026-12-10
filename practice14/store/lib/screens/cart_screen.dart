import 'package:material_ui/material_ui.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _promoController = TextEditingController();
  final List<_CartProduct> _products = [
    _CartProduct(id: 'bag', name: 'Городской рюкзак', price: 2490),
    _CartProduct(id: 'shoes', name: 'Кроссовки', price: 4590),
    _CartProduct(id: 'watch', name: 'Наручные часы', price: 3290),
  ];
  bool _promoApplied = false;

  int get _subtotal => _products.fold(0, (sum, item) => sum + item.price * item.quantity);
  int get _discount => _promoApplied ? 500 : 0;
  int get _delivery => _products.isEmpty ? 0 : 250;
  int get _total => (_subtotal - _discount + _delivery).clamp(0, 1 << 30).toInt();

  @override
  void dispose() {
    _promoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Корзина')),
      body: _products.isEmpty
          ? const Center(child: Text('Корзина пуста'))
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              children: [
                SizedBox(
                  height: 250,
                  child: ListView.builder(
                    primary: false,
                    itemCount: _products.length,
                    itemBuilder: (context, index) {
                      final product = _products[index];
                      return Dismissible(
                        key: ValueKey(product.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          color: Colors.red,
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) => setState(() => _products.removeWhere((item) => item.id == product.id)),
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.asset('assets/images/cover.png', width: 64, height: 64, fit: BoxFit.cover),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                                      const SizedBox(height: 5),
                                      Text('${product.price} ₽', style: const TextStyle(color: Colors.deepPurple, fontWeight: FontWeight.bold)),
                                      Row(
                                        children: [
                                          IconButton(
                                            visualDensity: VisualDensity.compact,
                                            onPressed: () => setState(() => product.quantity = (product.quantity - 1).clamp(1, 999).toInt()),
                                            icon: const Icon(Icons.remove_circle_outline),
                                          ),
                                          Text('${product.quantity}'),
                                          IconButton(
                                            visualDensity: VisualDensity.compact,
                                            onPressed: () => setState(() => product.quantity++),
                                            icon: const Icon(Icons.add_circle_outline),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Удалить',
                                  onPressed: () => setState(() => _products.removeWhere((item) => item.id == product.id)),
                                  icon: const Icon(Icons.delete_outline),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _promoController,
                        decoration: const InputDecoration(labelText: 'Промокод', isDense: true),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () => setState(() => _promoApplied = _promoController.text.trim().toUpperCase() == 'SALE500'),
                      child: const Text('Применить'),
                    ),
                  ],
                ),
                if (_promoApplied) const Padding(padding: EdgeInsets.only(top: 6), child: Text('Промокод SALE500 применён', style: TextStyle(color: Colors.green))),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        _PriceLine(label: 'Товары', value: _subtotal),
                        const SizedBox(height: 8),
                        _PriceLine(label: 'Скидка', value: -_discount),
                        const SizedBox(height: 8),
                        _PriceLine(label: 'Доставка', value: _delivery),
                        const Divider(height: 22),
                        _PriceLine(label: 'Итого', value: _total, bold: true),
                      ],
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: FilledButton(
          onPressed: _products.isEmpty
              ? null
              : () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Переход к оплате'))),
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          child: const Text('Перейти к оплате'),
        ),
      ),
    );
  }
}

class _CartProduct {
  _CartProduct({required this.id, required this.name, required this.price});

  final String id;
  final String name;
  final int price;
  int quantity = 1;
}

class _PriceLine extends StatelessWidget {
  const _PriceLine({required this.label, required this.value, this.bold = false});

  final String label;
  final int value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.normal, fontSize: bold ? 17 : 14);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text('${value < 0 ? '−' : ''}${value.abs()} ₽', style: style),
      ],
    );
  }
}
