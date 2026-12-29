import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app_state.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  String? url;
  String? key;
  try {
    await dotenv.load(fileName: '.env');
    url = dotenv.env['SUPABASE_URL'];
    key = dotenv.env['SUPABASE_ANON_KEY'];
  } catch (_) {
    // .env tidak ditemukan; ditangani di bawah.
  }

  final isPlaceholder = (url?.contains('xxxxxxxx') ?? false) ||
      (key?.contains('isi-') ?? false) ||
      (key?.contains('...') ?? false);

  if (url == null || url.isEmpty || key == null || key.isEmpty || isPlaceholder) {
    runApp(const _ConfigErrorApp());
    return;
  }

  await Supabase.initialize(url: url, publishableKey: key);
  AppState.I.refresh();
  runApp(const LungsuranApp());
}

class LungsuranApp extends StatelessWidget {
  const LungsuranApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'LUNGSURAN',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const HomeShell(),
      );
}

class _ConfigErrorApp extends StatelessWidget {
  const _ConfigErrorApp();

  @override
  Widget build(BuildContext context) => const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'Konfigurasi Supabase belum diisi.\n\n'
                'Salin .env.example menjadi .env lalu isi SUPABASE_URL dan '
                'SUPABASE_ANON_KEY.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
}
