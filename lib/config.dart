/// Informasi pembayaran manual. Ubah sesuai rekening/QRIS yang dipakai.
class PaymentConfig {
  PaymentConfig._();
  static const bankName = 'BCA';
  static const accountNumber = '1234567890';
  static const accountHolder = 'LUNGSURAN';
  static const qrisMerchantName = 'LUNGSURAN';
  static const qrisMerchantId = 'LNGSURN2026';
  static const qrisNmid = 'ID102600123456';
  static const note =
      'Transfer sesuai total pesanan, lalu unggah bukti pembayaran di halaman ini. '
      'Admin akan memverifikasi pembayaranmu.';
}
