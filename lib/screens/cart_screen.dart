import 'package:flutter/material.dart';

import '../app_state.dart';
import '../format.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late Future<List<CartItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = Repo.cart();
  }

  void _reload() {
    setState(() => _future = Repo.cart());
    AppState.I.refreshCart();
  }

  Future<void> _remove(CartItem item) async {
    try {
      await Repo.removeFromCart(item.id);
      _reload();
    } catch (e) {
      if (mounted) showSnack(context, errMsg(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Keranjang')),
      body: FutureBuilder<List<CartItem>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return ErrorView(message: errMsg(snap.error!), onRetry: _reload);
          }
          final items = snap.data!;
          if (items.isEmpty) {
            return const EmptyState(
                icon: Icons.shopping_bag_outlined, text: 'Keranjangmu masih kosong.');
          }
          final total = items.fold<int>(0, (s, e) => s + e.product.price);
          final hasSold = items.any((e) => e.product.isSold);
          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, i) {
                    final it = items[i];
                    final p = it.product;
                    return Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                              width: 72, height: 72, child: NetImage(p.imageUrl)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(p.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w600)),
                              const SizedBox(height: 2),
                              Text(rupiah(p.price),
                                  style: const TextStyle(
                                      color: kPrice, fontWeight: FontWeight.w800)),
                              if (p.isSold)
                                const Text('Barang ini sudah terjual',
                                    style: TextStyle(color: Colors.red, fontSize: 12)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline),
                          onPressed: () => _remove(it),
                        ),
                      ],
                    );
                  },
                ),
              ),
              SafeArea(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  decoration: const BoxDecoration(
                    border: Border(top: BorderSide(color: Color(0xFFE5E0D8))),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Total', style: TextStyle(color: kMuted)),
                            Text(rupiah(total),
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.w900)),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 160,
                        child: FilledButton(
                          onPressed: hasSold
                              ? null
                              : () async {
                                  await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                        builder: (_) =>
                                            CheckoutScreen(items: items, total: total)),
                                  );
                                  _reload();
                                },
                          child: const Text('Checkout'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
