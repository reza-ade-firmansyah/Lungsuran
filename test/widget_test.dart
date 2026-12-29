import 'package:flutter_test/flutter_test.dart';
import 'package:lungsuran/format.dart';

void main() {
  test('rupiah memformat ribuan dengan titik', () {
    expect(rupiah(999), 'Rp 999');
    expect(rupiah(150000), 'Rp 150.000');
    expect(rupiah(1250000), 'Rp 1.250.000');
  });
}
