import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:lungsuran/qris.dart';

void main() {
  test('CRC16-CCITT-FALSE cocok dengan vektor standar 123456789', () {
    expect(crc16Ccitt('123456789'), 0x29B1);
  });

  test('Payload QRIS memuat tag nominal 54, mata uang IDR, dan CRC16 valid', () {
    final payload = buildQrisPayload(amount: 85000, orderRef: 'LNS-00003');
    expect(payload, startsWith('000201010212'));
    expect(payload, contains('5303360'));
    expect(payload, contains('540585000'));
    expect(payload, contains('5802ID'));

    // Verifikasi checksum: crc16 dari payload tanpa 4 karakter CRC harus sama.
    final body = payload.substring(0, payload.length - 4);
    expect(body.endsWith('6304'), isTrue);
    final expectedCrc =
        crc16Ccitt(body).toRadixString(16).toUpperCase().padLeft(4, '0');
    expect(payload.substring(payload.length - 4), expectedCrc);
  });

  testWidgets('QrisPaymentCard menampilkan QR code, nominal, dan tombol bayar',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: QrisPaymentCard(
          orderId: 3,
          total: 85000,
          busy: false,
            onSimulatePaid: () {},
            onUploadProof: () {},
          ),
        ),
      ),
    ));
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('IDR 85.000'), findsOneWidget);
    expect(find.textContaining('Ref LNS-00003'), findsOneWidget);
    expect(find.text('Sudah Scan & Bayar (Simulasi QRIS)'), findsOneWidget);
  });
}
