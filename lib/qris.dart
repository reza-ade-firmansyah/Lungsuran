import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'config.dart';
import 'format.dart';
import 'theme.dart';

/// CRC16/CCITT-FALSE (poly 0x1021, init 0xFFFF) untuk checksum tag 63 QRIS/EMVCo.
int crc16Ccitt(String input) {
  int crc = 0xFFFF;
  for (final byte in input.codeUnits) {
    crc ^= (byte << 8) & 0xFFFF;
    for (int i = 0; i < 8; i++) {
      if ((crc & 0x8000) != 0) {
        crc = ((crc << 1) ^ 0x1021) & 0xFFFF;
      } else {
        crc = (crc << 1) & 0xFFFF;
      }
    }
  }
  return crc;
}

String _tlv(String tag, String value) =>
    '$tag${value.length.toString().padLeft(2, '0')}$value';

/// Menyusun string payload EMVCo QRIS untuk nominal dan nomor pesanan tertentu.
/// Kode yang dihasilkan dapat dipindai aplikasi QR reader dan menampilkan nominal tag 54.
String buildQrisPayload({
  required int amount,
  required String orderRef,
  String merchantName = PaymentConfig.qrisMerchantName,
  String merchantCity = 'JAKARTA',
}) {
  String clean(String s, int max) {
    final cleaned = s.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9 .\-]'), '').trim();
    return cleaned.length > max ? cleaned.substring(0, max).trim() : cleaned;
  }

  final merchantAccount = _tlv('00', 'com.lungsuran.qris') +
      _tlv('01', PaymentConfig.qrisMerchantId) +
      _tlv('02', PaymentConfig.qrisNmid);

  final additionalData = _tlv('01', orderRef.length > 25 ? orderRef.substring(0, 25) : orderRef);

  final base = _tlv('00', '01') + // Payload format indicator
      _tlv('01', '12') + // Point of initiation: dynamic (12)
      _tlv('26', merchantAccount) + // Merchant account information (QRIS)
      _tlv('52', '5651') + // Merchant Category Code: pakaian
      _tlv('53', '360') + // Currency numeric code: IDR
      _tlv('54', amount.toString()) + // Nominal transaksi
      _tlv('58', 'ID') + // Country code Indonesia
      _tlv('59', clean(merchantName, 25)) +
      _tlv('60', clean(merchantCity, 15)) +
      _tlv('62', additionalData) +
      '6304';

  final crc = crc16Ccitt(base).toRadixString(16).toUpperCase().padLeft(4, '0');
  return base + crc;
}

/// Kartu pembayaran QRIS yang tampil setelah checkout (status menunggu_pembayaran).
class QrisPaymentCard extends StatelessWidget {
  const QrisPaymentCard({
    super.key,
    required this.orderId,
    required this.total,
    required this.busy,
    required this.onSimulatePaid,
    required this.onUploadProof,
  });

  final int orderId;
  final int total;
  final bool busy;
  final VoidCallback onSimulatePaid;
  final VoidCallback onUploadProof;

  @override
  Widget build(BuildContext context) {
    final orderRef = 'LNS-${orderId.toString().padLeft(5, '0')}';
    final payload = buildQrisPayload(amount: total, orderRef: orderRef);

    return Container(
      decoration: BoxDecoration(
        color: kPaper,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kInk, width: 1.4),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: kInk,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: kAccent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('QRIS',
                      style: TextStyle(
                          color: kInk,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1)),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text('Pembayaran Scan QRIS',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 15)),
                ),
                const Icon(Icons.qr_code_2, color: kAccent, size: 22),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                const Text('Scan pakai GoPay, DANA, OVO, ShopeePay, LinkAja, atau m-Banking',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: kMuted, height: 1.4)),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.black12),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x11000000),
                          blurRadius: 8,
                          offset: Offset(0, 3))
                    ],
                  ),
                  child: QrImageView(
                    data: payload,
                    version: QrVersions.auto,
                    size: 220,
                    gapless: true,
                    backgroundColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 12),
                Text('a.n. ${PaymentConfig.qrisMerchantName}',
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                Text('NMID ${PaymentConfig.qrisNmid}  •  Ref $orderRef',
                    style: const TextStyle(fontSize: 11, color: kMuted)),
                const SizedBox(height: 12),
                Text(rupiah(total).replaceFirst('Rp ', 'IDR '),
                    style: const TextStyle(
                        fontSize: 24, fontWeight: FontWeight.w900, color: kPrice)),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: kSand,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    '1. Buka aplikasi pembayaran di HP\n'
                    '2. Pilih menu Scan QR / QRIS lalu arahkan ke kode di atas\n'
                    '3. Pastikan nominal sesuai, selesaikan pembayaran\n'
                    '4. Setelah itu tap tombol konfirmasi di bawah',
                    style: TextStyle(fontSize: 12, height: 1.5, color: kInk),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: kAccent,
                      foregroundColor: kInk,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text('Sudah Scan & Bayar (Simulasi QRIS)',
                        style: TextStyle(fontWeight: FontWeight.w900)),
                    onPressed: busy ? null : onSimulatePaid,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.upload_file),
                    label: const Text('Unggah Bukti Scan / Screenshot'),
                    onPressed: busy ? null : onUploadProof,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Simulasi QRIS untuk demo tugas (tanpa uang asli). Opsi unggah bukti tetap diverifikasi admin.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
