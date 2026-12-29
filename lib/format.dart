/// Format angka menjadi rupiah, contoh: 150000 -> "Rp 150.000".
String rupiah(num value) {
  final s = value.round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return 'Rp $buf';
}

/// Format tanggal lokal: dd/MM/yyyy HH:mm.
String fmtDate(DateTime d) {
  final l = d.toLocal();
  String t(int n) => n.toString().padLeft(2, '0');
  return '${t(l.day)}/${t(l.month)}/${l.year} ${t(l.hour)}:${t(l.minute)}';
}
