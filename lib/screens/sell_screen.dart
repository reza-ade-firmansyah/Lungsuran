import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets.dart';
import 'product_form_screen.dart';

class SellScreen extends StatefulWidget {
  const SellScreen({super.key});
  @override
  State<SellScreen> createState() => _SellScreenState();
}

class _SellScreenState extends State<SellScreen> {
  int _version = 0;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Toko saya'),
          bottom: const TabBar(
            labelColor: kInk,
            indicatorColor: kInk,
            tabs: [Tab(text: 'Barang'), Tab(text: 'Penjualan')],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: kInk,
          foregroundColor: kAccent,
          icon: const Icon(Icons.add),
          label: const Text('Jual barang'),
          onPressed: () async {
            await Navigator.push(
                context, MaterialPageRoute(builder: (_) => const ProductFormScreen()));
            setState(() => _version++);
          },
        ),
        body: TabBarView(
          children: [
            _MyProducts(key: ValueKey('p$_version')),
            _MySales(key: ValueKey('s$_version')),
          ],
        ),
      ),
    );
  }
}

class _MyProducts extends StatefulWidget {
  const _MyProducts({super.key});
  @override
  State<_MyProducts> createState() => _MyProductsState();
}

class _MyProductsState extends State<_MyProducts> {
  late Future<List<Product>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<Product>> _load() => Repo.products(sellerId: Repo.uid, onlyActive: false);
  void _reload() => setState(() => _future = _load());

  Future<void> _delete(Product p) async {
    final ok = await confirmDialog(
      context,
      title: 'Hapus barang?',
      message: '"${p.title}" akan dihapus permanen.',
      yes: 'Hapus',
    );
    if (!ok) return;
    try {
      await Repo.deleteProduct(p.id);
      if (mounted) showSnack(context, 'Barang dihapus');
      _reload();
    } catch (e) {
      if (mounted) showSnack(context, errMsg(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Product>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return ErrorView(message: errMsg(snap.error!), onRetry: _reload);
        }
        final list = snap.data!;
        if (list.isEmpty) {
          return const EmptyState(
              icon: Icons.sell_outlined,
              text: 'Kamu belum menjual apa pun.\nTekan "Jual barang" untuk mulai.');
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final p = list[i];
            return Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(width: 72, height: 72, child: NetImage(p.imageUrl)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(rupiah(p.price),
                          style: const TextStyle(
                              color: kPrice, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(p.isSold ? 'Terjual' : 'Aktif',
                          style: TextStyle(
                              fontSize: 12,
                              color: p.isSold ? Colors.red.shade700 : Colors.green.shade700,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  onSelected: (v) async {
                    if (v == 'edit') {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ProductFormScreen(product: p)),
                      );
                      _reload();
                    } else {
                      _delete(p);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'delete', child: Text('Hapus')),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _MySales extends StatefulWidget {
  const _MySales({super.key});
  @override
  State<_MySales> createState() => _MySalesState();
}

class _MySalesState extends State<_MySales> {
  late Future<List<SaleItem>> _future;

  @override
  void initState() {
    super.initState();
    _future = Repo.mySales();
  }

  void _reload() => setState(() => _future = Repo.mySales());

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SaleItem>>(
      future: _future,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return ErrorView(message: errMsg(snap.error!), onRetry: _reload);
        }
        final list = snap.data!;
        if (list.isEmpty) {
          return const EmptyState(
              icon: Icons.receipt_long_outlined, text: 'Belum ada barang yang terjual.');
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: list.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (_, i) {
            final s = list[i];
            return Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(width: 56, height: 56, child: NetImage(s.imageUrl)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(s.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(fmtDate(s.createdAt),
                          style: const TextStyle(color: kMuted, fontSize: 12)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(rupiah(s.price),
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    StatusChip(s.orderStatus),
                  ],
                ),
              ],
            );
          },
        );
      },
    );
  }
}
