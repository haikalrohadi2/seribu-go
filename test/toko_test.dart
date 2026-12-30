import 'package:flutter_test/flutter_test.dart';
import 'package:seribugo/toko.dart';

Tiket tiket(String kode, DateTime waktu, int orang) => Tiket(
      kode,
      [Perjalanan('Jalur 2', '08.20', 'Muara Angke', 'Pulau Pari', waktu)],
      List.filled(orang, const Penumpang('A', 'KTP (NIK)', '3273********0001')),
      49000,
    );

void main() {
  final besok = DateTime.now().add(const Duration(days: 1));
  final kemarin = DateTime.now().subtract(const Duration(days: 1));

  test('jatah dihitung sekali per tiket, hanya yang masih aktif', () {
    final t = Toko()
      ..tiket = [tiket('SBG-1', besok, 1), tiket('SBG-0', kemarin, 1)]
      ..tiketHp = [tiket('SBG-1', besok, 1)];
    expect(t.sisaKuota, 1);
  });

  test('tiket tetap sama setelah diubah ke JSON', () {
    final a = tiket('SBG-1', besok, 2);
    final b = Tiket.dariJson({
      ...a.toJson(),
      'perjalanan': [for (final p in a.perjalanan) p.toJson()],
      'orang': [for (final o in a.orang) o.toJson()],
    });
    expect(b.status, 'Aktif');
    expect(b.orang.length, 2);
  });

  test('nomor identitas dicek dan disamarkan', () {
    expect(cekNomor('KTP (NIK)', '123'), isNotNull);
    expect(cekNomor('KTP (NIK)', '3273000000000009'), isNull);
    expect(cekNomor('Paspor', 'A1234567'), isNull);
    expect(samarkan('3273000000000009'), '3273********0009');
    expect(samarkan('A12345'), 'A1********45');
  });
}
