import 'package:flutter/material.dart';

import '../app_state.dart';
import '../format.dart';
import '../models.dart';
import '../repository.dart';
import '../theme.dart';
import '../utils.dart';
import 'order_detail_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.items, required this.total});
  final List<CartItem> items;
  final int total;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: AppState.I.name);
  final _phone = TextEditingController();
  final _address = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final id = await Repo.checkout(
        '${_name.text.trim()} | ${_phone.text.trim()}\n${_address.text.trim()}',
      );
      await AppState.I.refreshCart();
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: id)),
      );
    } catch (e) {
      if (mounted) showSnack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Ringkasan', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          for (final it in widget.items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(
                      child: Text(it.product.title,
                          maxLines: 1, overflow: TextOverflow.ellipsis)),
                  Text(rupiah(it.product.price)),
                ],
              ),
            ),
          const Divider(height: 24),
          Row(
            children: [
              const Expanded(
                  child: Text('Total', style: TextStyle(fontWeight: FontWeight.w800))),
              Text(rupiah(widget.total),
                  style: const TextStyle(
                      fontWeight: FontWeight.w900, color: kPrice, fontSize: 18)),
            ],
          ),
          const SizedBox(height: 24),
          const Text('Alamat pengiriman', style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Form(
            key: _form,
            child: Column(
              children: [
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Nama penerima'),
                  validator: (v) =>
                      (v?.trim().length ?? 0) < 3 ? 'Nama minimal 3 karakter' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'No. HP'),
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (!RegExp(r'^[0-9+]{9,15}$').hasMatch(s)) {
                      return 'No. HP tidak valid (9-15 digit)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _address,
                  maxLines: 3,
                  decoration: const InputDecoration(
                      labelText: 'Alamat lengkap', alignLabelWithHint: true),
                  validator: (v) =>
                      (v?.trim().length ?? 0) < 10 ? 'Alamat minimal 10 karakter' : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : const Text('Buat pesanan'),
          ),
        ],
      ),
    );
  }
}
