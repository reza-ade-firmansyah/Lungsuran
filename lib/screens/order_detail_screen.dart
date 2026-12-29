import 'package:flutter/material.dart';

import '../app_state.dart';
import '../config.dart';
import '../format.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import '../utils.dart';
import '../widgets.dart';
import '../qris.dart';

class OrderDetailScreen extends StatefulWidget {
  const OrderDetailScreen({super.key, required this.orderId});
  final int orderId;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  late Future<AppOrder> _future;
  bool _busy = false;
  String? _newStatus;

  static const _adminStatuses = [
    'menunggu_pembayaran',
    'menunggu_verifikasi',
    'dibayar',
    'dikirim',
    'selesai',
    'dibatalkan',
  ];

  @override
  void initState() {
    super.initState();
    _future = Repo.orderById(widget.orderId);
  }

  void _reload() => setState(() {
        _future = Repo.orderById(widget.orderId);
        _newStatus = null;
      });

  Future<void> _run(Future<void> Function() action, String okMessage) async {
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) showSnack(context, okMessage);
      _reload();
    } catch (e) {
      if (mounted) showSnack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _uploadProof(AppOrder o) async {
    final file = await pickImage();
    if (file == null) return;
    await _run(() async {
      final path = await Repo.uploadImage(
          bucket: 'payments', folder: Repo.uid!, file: file);
      await Repo.submitPayment(o.id, path);
    }, 'Bukti pembayaran terkirim');
  }

  Future<void> _payQrisDemo(AppOrder o) async {
    await _run(() => Repo.confirmQrisPayment(o.id),
        'Pembayaran QRIS berhasil (simulasi). Status pesanan jadi Dibayar.');
  }

  Future<void> _showProof(String path) async {
    try {
      final url = await Repo.proofUrl(path);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          child: InteractiveViewer(child: NetImage(url, fit: BoxFit.contain)),
        ),
      );
    } catch (e) {
      if (mounted) showSnack(context, errMsg(e), error: true);
    }
  }

  Future<void> _cancel(AppOrder o) async {
    final ok = await confirmDialog(
      context,
      title: 'Batalkan pesanan?',
      message: 'Barang akan dikembalikan ke katalog.',
      yes: 'Batalkan',
    );
    if (ok) await _run(() => Repo.cancelOrder(o.id), 'Pesanan dibatalkan');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Pesanan #${widget.orderId}')),
      body: FutureBuilder<AppOrder>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return ErrorView(message: errMsg(snap.error!), onRetry: _reload);
          }
          final o = snap.data!;
          final isBuyer = o.buyerId == Repo.uid;
          final isAdmin = AppState.I.isAdmin;
          final canCancel = isBuyer &&
              (o.status == 'menunggu_pembayaran' || o.status == 'menunggu_verifikasi');

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  StatusChip(o.status),
                  const Spacer(),
                  Text(fmtDate(o.createdAt),
                      style: const TextStyle(color: kMuted, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 16),
              for (final it in o.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                            width: 56, height: 56, child: NetImage(it.imageUrl)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(it.title)),
                      Text(rupiah(it.price),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              const Divider(height: 24),
              Row(
                children: [
                  const Expanded(
                      child: Text('Total', style: TextStyle(fontWeight: FontWeight.w800))),
                  Text(rupiah(o.total),
                      style: const TextStyle(
                          fontWeight: FontWeight.w900, color: kPrice, fontSize: 18)),
                ],
              ),
              const SizedBox(height: 20),
              if (isAdmin) ...[
                Text('Pembeli: ${o.buyerName ?? '-'}'),
                const SizedBox(height: 8),
              ],
              const Text('Dikirim ke', style: TextStyle(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(o.address),
              const SizedBox(height: 20),
              if (o.paymentMethod != null) ...[
                const SizedBox(height: 8),
                Text(
                    'Metode pembayaran: ${o.paymentMethod == 'qris' ? 'QRIS' : 'Transfer bank'}',
                    style: const TextStyle(fontWeight: FontWeight.w700, color: kMuted)),
              ],
              if (isBuyer && o.status == 'menunggu_pembayaran') ...[
                QrisPaymentCard(
                  orderId: o.id,
                  total: o.total,
                  busy: _busy,
                  onSimulatePaid: () => _payQrisDemo(o),
                  onUploadProof: () => _uploadProof(o),
                ),
                const SizedBox(height: 12),
                ExpansionTile(
                  tilePadding: EdgeInsets.zero,
                  title: const Text('Metode lain: Transfer bank manual',
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: kSand,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${PaymentConfig.bankName} ${PaymentConfig.accountNumber}\n'
                        'a.n. ${PaymentConfig.accountHolder}\n\n'
                        '${PaymentConfig.note}',
                        style: const TextStyle(fontSize: 12, color: kMuted, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ],
              if ((o.paymentProof ?? '').isNotEmpty && (isBuyer || isAdmin)) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  icon: const Icon(Icons.image_outlined),
                  label: const Text('Lihat bukti pembayaran'),
                  onPressed: () => _showProof(o.paymentProof!),
                ),
              ],
              if (canCancel) ...[
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _busy ? null : () => _cancel(o),
                  child: const Text('Batalkan pesanan',
                      style: TextStyle(color: Colors.red)),
                ),
              ],
              if (isAdmin) ...[
                const Divider(height: 32),
                const Text('Kelola status (admin)',
                    style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  value: _newStatus ?? o.status,
                  items: [
                    for (final s in _adminStatuses)
                      DropdownMenuItem(value: s, child: Text(orderStatusLabels[s]!)),
                  ],
                  onChanged: (v) => setState(() => _newStatus = v),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _busy || _newStatus == null || _newStatus == o.status
                      ? null
                      : () => _run(
                          () => Repo.setOrderStatus(o.id, _newStatus!), 'Status diperbarui'),
                  child: const Text('Simpan status'),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}
