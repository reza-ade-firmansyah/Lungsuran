import 'package:flutter/material.dart';

import '../format.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets.dart';
import 'order_detail_screen.dart';

/// Daftar pesanan. [adminAll] = true menampilkan seluruh pesanan (khusus admin).
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key, this.adminAll = false});
  final bool adminAll;

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  late Future<List<AppOrder>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<AppOrder>> _load() => widget.adminAll ? Repo.allOrders() : Repo.myOrders();
  void _reload() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.adminAll ? 'Semua pesanan' : 'Pesanan saya')),
      body: FutureBuilder<List<AppOrder>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return ErrorView(message: errMsg(snap.error!), onRetry: _reload);
          }
          final orders = snap.data!;
          if (orders.isEmpty) {
            return const EmptyState(
                icon: Icons.receipt_long_outlined, text: 'Belum ada pesanan.');
          }
          return RefreshIndicator(
            onRefresh: () async {
              _reload();
              await _future;
            },
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: orders.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final o = orders[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id)),
                    );
                    _reload();
                  },
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: kSand.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text('Pesanan #${o.id}',
                                  style: const TextStyle(fontWeight: FontWeight.w800)),
                            ),
                            StatusChip(o.status),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          o.items.map((e) => e.title).join(', '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                widget.adminAll
                                    ? '${o.buyerName ?? '-'} · ${fmtDate(o.createdAt)}'
                                    : fmtDate(o.createdAt),
                                style: const TextStyle(color: kMuted, fontSize: 12),
                              ),
                            ),
                            Text(rupiah(o.total),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w800, color: kPrice)),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
