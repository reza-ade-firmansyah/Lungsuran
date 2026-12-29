import 'package:flutter/material.dart';

import '../app_state.dart';
import '../repository.dart';
import '../theme.dart';
import '../utils.dart';

const _authRoute = RouteSettings(name: 'auth');

/// Membuka layar login bila belum login. Mengembalikan true jika sudah login.
Future<bool> requireLogin(BuildContext context) async {
  if (AppState.I.loggedIn) return true;
  await Navigator.push(
    context,
    MaterialPageRoute(settings: _authRoute, builder: (_) => const LoginScreen()),
  );
  return AppState.I.loggedIn;
}

/// Tampilan pengganti halaman yang membutuhkan login.
class LoginPrompt extends StatelessWidget {
  const LoginPrompt({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: kInk,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: kAccent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.lock_outline_rounded, size: 30, color: kInk),
                  ),
                  const SizedBox(height: 20),
                  const Text('Khusus member',
                      style: TextStyle(
                          color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 8),
                  Text(message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70, fontSize: 13.5)),
                  const SizedBox(height: 24),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: kAccent,
                      foregroundColor: kInk,
                    ),
                    onPressed: () => requireLogin(context),
                    child: const Text('Masuk'),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                          settings: _authRoute, builder: (_) => const RegisterScreen()),
                    ),
                    child: const Text('Belum punya akun? Daftar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

void _closeAuth(BuildContext context) =>
    Navigator.of(context).popUntil((r) => r.settings.name != 'auth');

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  bool _hide = true;
  bool _busy = false;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await Repo.signIn(_email.text.trim(), _pass.text);
      await AppState.I.refresh();
      if (!mounted) return;
      _closeAuth(context);
    } catch (e) {
      if (mounted) showSnack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const _AuthHeader(kicker: 'WELCOME BACK', title: 'Masuk'),
            const SizedBox(height: 6),
            const Text('Masuk untuk membeli dan menjual barang.',
                style: TextStyle(color: kMuted)),
            const SizedBox(height: 24),
            Form(
              key: _form,
              child: Column(
                children: [
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) {
                      final s = v?.trim() ?? '';
                      if (s.isEmpty) return 'Email wajib diisi';
                      if (!_emailRe.hasMatch(s)) return 'Format email tidak valid';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _pass,
                    obscureText: _hide,
                    decoration: InputDecoration(
                      labelText: 'Kata sandi',
                      suffixIcon: IconButton(
                        icon: Icon(_hide ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                    validator: (v) =>
                        (v == null || v.isEmpty) ? 'Kata sandi wajib diisi' : null,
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
                  : const Text('Masuk'),
            ),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                    settings: _authRoute, builder: (_) => const RegisterScreen()),
              ),
              child: const Text('Belum punya akun? Daftar'),
            ),
          ],
        ),
      );
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _pass2 = TextEditingController();
  bool _hide = true;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _pass.dispose();
    _pass2.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final res = await Repo.signUp(
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _pass.text,
      );
      await AppState.I.refresh();
      if (!mounted) return;
      if (res.session == null) {
        await showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Akun dibuat'),
            content: const Text(
                'Kami mengirim email konfirmasi. Konfirmasi dulu emailmu, lalu masuk.'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
            ],
          ),
        );
        if (mounted) _closeAuth(context);
      } else {
        _closeAuth(context);
        showSnack(context, 'Registrasi berhasil. Selamat datang!');
      }
    } catch (e) {
      if (mounted) showSnack(context, errMsg(e), error: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const _AuthHeader(kicker: 'GABUNG GRATIS', title: 'Buat akun'),
            const SizedBox(height: 24),
            Form(
              key: _form,
              child: Column(
                children: [
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nama lengkap'),
                    validator: (v) =>
                        (v?.trim().length ?? 0) < 3 ? 'Nama minimal 3 karakter' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) {
                      final s = v?.trim() ?? '';
                      if (s.isEmpty) return 'Email wajib diisi';
                      if (!_emailRe.hasMatch(s)) return 'Format email tidak valid';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _pass,
                    obscureText: _hide,
                    decoration: InputDecoration(
                      labelText: 'Kata sandi',
                      suffixIcon: IconButton(
                        icon: Icon(_hide ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _hide = !_hide),
                      ),
                    ),
                    validator: (v) =>
                        (v?.length ?? 0) < 6 ? 'Kata sandi minimal 6 karakter' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _pass2,
                    obscureText: _hide,
                    decoration: const InputDecoration(labelText: 'Ulangi kata sandi'),
                    validator: (v) => v != _pass.text ? 'Kata sandi tidak sama' : null,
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
                  : const Text('Daftar'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Sudah punya akun? Masuk'),
            ),
          ],
        ),
      );
}


class _AuthHeader extends StatelessWidget {
  const _AuthHeader({required this.kicker, required this.title});
  final String kicker;
  final String title;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: kInk,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(Icons.recycling_rounded, color: kAccent, size: 19),
              ),
              const SizedBox(width: 10),
              const Text('LUNGSURAN',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, letterSpacing: 2.4)),
            ],
          ),
          const SizedBox(height: 22),
          Text(kicker,
              style: const TextStyle(
                  color: kAccentDark,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.8)),
          const SizedBox(height: 4),
          Text(title,
              style: const TextStyle(
                  fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: -0.8)),
        ],
      );
}
