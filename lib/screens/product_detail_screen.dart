import 'package:flutter/material.dart';

import '../app_state.dart';
import '../format.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets.dart';
import 'auth_screens.dart';
import 'cart_screen.dart';
import 'product_form_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});
  final int productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late Future<Product> _future;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _future = Repo.product(widget.productId);
  }

  void _reload() => setState(() => _future = Repo.product(widget.productId));

  Future<bool> _addToCart(Product p) async {
    if (!await requireLogin(context)) return false;
    setState(() => _busy = true);
    try {
      await Repo.addToCart(p.id);
      await AppState.I.refreshCart();
      return true;
    } catch (e) {
      if (mounted) showSnack(context, errMsg(e), error: true);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: kSand, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: const TextStyle(fontSize: 13)),
      );

  Widget _actions(Product p) {
    final mine = p.sellerId == Repo.uid;
    Widget child;
    if (mine) {
      child = OutlinedButton.icon(
        icon: const Icon(Icons.edit_outlined),
        label: const Text('Edit barang ini'),
        onPressed: () async {
          await Navigator.push(context,
              MaterialPageRoute(builder: (_) => ProductFormScreen(product: p)));
          _reload();
        },
      );
    } else if (p.isSold) {
      child = const FilledButton(onPressed: null, child: Text('Sudah terjual'));
    } else {
      child = Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: _busy
                  ? null
                  : () async {
                      if (await _addToCart(p) && mounted) {
                        showSnack(context, 'Ditambahkan ke keranjang');
                      }
                    },
              child: const Text('Keranjang'),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              onPressed: _busy
                  ? null
                  : () async {
                      if (await _addToCart(p) && mounted) {
                        await Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const CartScreen()));
                      }
                    },
              child: const Text('Beli sekarang'),
            ),
          ),
        ],
      );
    }
    return SafeArea(
      child: Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: child),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Product>(
      future: _future,
      builder: (context, snap) {
        final p = snap.data;
        return Scaffold(
          appBar: AppBar(),
          body: () {
            if (snap.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snap.hasError) {
              return ErrorView(message: errMsg(snap.error!), onRetry: _reload);
            }
            return ListView(
              children: [
                AspectRatio(aspectRatio: 1, child: NetImage(p!.imageUrl)),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.title,
                          style: const TextStyle(
                              fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: -0.3)),
                      const SizedBox(height: 8),
                      Text(
                          [
                            rupiah(p.price).replaceFirst('Rp ', 'IDR '),
                            if ((p.size ?? '').isNotEmpty) 'Size ${p.size}',
                            if ((p.condition ?? '').isNotEmpty) p.condition!,
                          ].join(' • '),
                          style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: kPrice,
                              letterSpacing: 0.1)),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          if ((p.categoryName ?? '').isNotEmpty) _chip(p.categoryName!),
                          if ((p.size ?? '').isNotEmpty) _chip('Size ${p.size}'),
                        ],
                      ),
                      const Divider(height: 32),
                      const Text('Deskripsi',
                          style: TextStyle(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text(p.description.isEmpty ? '-' : p.description),
                      const Divider(height: 32),
                      Row(
                        children: [
                          const Icon(Icons.storefront_outlined, color: kMuted),
                          const SizedBox(width: 8),
                          Text('Dijual oleh ${p.sellerName ?? '-'}'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          }(),
          bottomNavigationBar: p == null ? null : _actions(p),
        );
      },
    );
  }
}
