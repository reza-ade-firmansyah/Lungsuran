import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'theme.dart';

void showSnack(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(message),
      backgroundColor: error ? Colors.red.shade700 : kInk,
      behavior: SnackBarBehavior.floating,
    ));
}

/// Mengubah error Supabase/jaringan menjadi pesan yang mudah dipahami.
String errMsg(Object e) {
  if (e is AuthException) {
    final m = e.message;
    if (m.contains('Invalid login credentials')) {
      return 'Email atau kata sandi salah';
    }
    if (m.contains('already registered')) return 'Email sudah terdaftar';
    if (m.contains('Email not confirmed')) {
      return 'Email belum dikonfirmasi. Cek kotak masuk emailmu';
    }
    return m;
  }
  if (e is PostgrestException) return e.message;
  if (e is StorageException) return e.message;
  final s = e.toString();
  if (s.contains('SocketException') || s.contains('ClientException')) {
    return 'Tidak dapat terhubung. Periksa koneksi internet';
  }
  return s.replaceFirst('Exception: ', '');
}

Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String yes = 'Ya',
}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(yes)),
      ],
    ),
  );
  return r ?? false;
}

Future<XFile?> pickImage() => ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1280,
      imageQuality: 80,
    );
