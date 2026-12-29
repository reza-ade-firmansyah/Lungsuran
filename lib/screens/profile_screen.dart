import 'package:flutter/material.dart';

import '../app_state.dart';
import '../repository.dart';
import '../theme.dart';
import '../utils.dart';
import 'admin_screens.dart';
import 'auth_screens.dart';
import 'orders_screen.dart';

class _MenuItem {
  const _MenuItem({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.title, required this.items});
  final String title;
  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(title,
                style: const TextStyle(
                    color: kMuted,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.6)),
          ),
          Container(
            decoration: BoxDecoration(
              color: kSand,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                for (var i = 0; i < items.length; i++) ...[
                  if (i > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: Divider(height: 1),
                    ),
                  InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: items[i].onTap,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: kPaper,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(items[i].icon, size: 18, color: kInk),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(items[i].label,
                                style: const TextStyle(
                                    fontSize: 14, fontWeight: FontWeight.w700)),
                          ),
                          const Icon(Icons.arrow_forward_ios_rounded,
                              size: 12, color: kMuted),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      );
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.I,
      builder: (context, _) {
        final app = AppState.I;
        if (!app.loggedIn) {
          return const LoginPrompt(message: 'Masuk untuk melihat profil dan pesananmu.');
        }
        return Scaffold(
          appBar: AppBar(title: const Text('Profil')),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: kInk,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: kAccent,
                        child: Text(
                          app.name.isEmpty ? '?' : app.name[0].toUpperCase(),
                          style: const TextStyle(
                              fontSize: 24, fontWeight: FontWeight.w900, color: kInk),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(app.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white)),
                            const SizedBox(height: 2),
                            Text(app.email,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(color: Colors.white60, fontSize: 12)),
                            if (app.isAdmin)
                              const Padding(
                                padding: EdgeInsets.only(top: 6),
                                child: Text('ADMIN',
                                    style: TextStyle(
                                        color: kAccent,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: 1.4)),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              _MenuSection(
                title: 'AKUN',
                items: [
                  _MenuItem(
                    icon: Icons.receipt_long_outlined,
                    label: 'Pesanan saya',
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const OrdersScreen())),
                  ),
                  _MenuItem(
                    icon: Icons.edit_outlined,
                    label: 'Ubah nama',
                    onTap: () => _editName(context),
                  ),
                ],
              ),
              if (app.isAdmin) ...[
                const SizedBox(height: 18),
                _MenuSection(
                  title: 'ADMIN',
                  items: [
                    _MenuItem(
                      icon: Icons.category_outlined,
                      label: 'Kelola kategori',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const AdminCategoriesScreen())),
                    ),
                    _MenuItem(
                      icon: Icons.view_carousel_outlined,
                      label: 'Kelola banner beranda',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const AdminBannersScreen())),
                    ),
                    _MenuItem(
                      icon: Icons.fact_check_outlined,
                      label: 'Semua pesanan',
                      onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const OrdersScreen(adminAll: true))),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 24),
              OutlinedButton.icon(
                onPressed: () => _logout(context),
                icon: const Icon(Icons.logout, color: Colors.red),
                label: const Text('Keluar', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _logout(BuildContext context) async {
    final ok = await confirmDialog(context,
        title: 'Keluar?', message: 'Kamu akan keluar dari akun ini.', yes: 'Keluar');
    if (!ok) return;
    try {
      await Repo.signOut();
      await AppState.I.refresh();
    } catch (e) {
      if (context.mounted) showSnack(context, errMsg(e), error: true);
    }
  }

  Future<void> _editName(BuildContext context) async {
    final ctrl = TextEditingController(text: AppState.I.name);
    final formKey = GlobalKey<FormState>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ubah nama'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: ctrl,
            validator: (v) =>
                (v?.trim().length ?? 0) < 3 ? 'Nama minimal 3 karakter' : null,
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
          TextButton(
            onPressed: () {
              if (formKey.currentState!.validate()) Navigator.pop(ctx, true);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await Repo.updateName(ctrl.text.trim());
      await AppState.I.refresh();
    } catch (e) {
      if (context.mounted) showSnack(context, errMsg(e), error: true);
    }
  }
}
