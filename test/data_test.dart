import 'package:flutter_test/flutter_test.dart';
import 'package:seribugo/data.dart';
import 'package:seribugo/toko.dart';

void main() {
  test('harga: admin sekali, pulang pergi dua kali tiket', () {
    expect(rupiah(totalBayar(1, pulangPergi: false)), 'Rp 49.000');
    expect(rupiah(totalBayar(2, pulangPergi: false)), 'Rp 93.000');
    expect(rupiah(totalBayar(2, pulangPergi: true)), 'Rp 181.000');
  });

  test('jalur sesuai tujuan, arah pulang 11.00', () {
    final pergi = cariTrip('Muara Angke', 'Pulau Pramuka', 't');
    expect(pergi.map((t) => t.jalur), ['Jalur 2', 'Jalur 3']);
    expect(pergi.first.jam, '08.20');
    expect(pergi.first.tibaPalingLambat, '07.50');

    final antarPulau = cariTrip('Pulau Pramuka', 'Pulau Pari', 't');
    expect(antarPulau.every((t) => t.jam == '11.00'), isTrue);
    expect(antarPulau.first.rute, endsWith('Muara Angke'));

    expect(cariTrip('Muara Angke', 'Pulau Harapan', 't'), isEmpty);
  });

  test('antrean hanya saat ramai', () {
    expect(antreanDidepan(0), 0);
    expect(antreanDidepan(kapasitasPesan - 1), 0);
    expect(antreanDidepan(kapasitasPesan), 1);
    expect(antreanDidepan(kapasitasPesan + 9), 10);
  });

  test('pemesanan ditutup 30 menit sebelum berangkat', () {
    final berangkat = DateTime(2026, 1, 1, 8, 20);
    expect(masihBisaDipesan(berangkat, DateTime(2026, 1, 1, 7, 49)), isTrue);
    expect(masihBisaDipesan(berangkat, DateTime(2026, 1, 1, 7, 50)), isFalse);
  });

  test('rute dari isian admin', () {
    expect(bacaRute('Pari, pulau pramuka'), ['Muara Angke', 'Pulau Pari', 'Pulau Pramuka']);
    expect(bacaRute('Pari, Pari'), isNull);
    expect(bacaRute('Bali'), isNull);
    expect(bacaRute(''), isNull);
    expect(cekJam('08.20'), isTrue);
    expect(cekJam('8:20'), isFalse);
  });

  test('kursi terisi tidak menghitung yang dibatalkan', () {
    final hari = DateTime(2026, 1, 2, 8, 20);
    Tiket t(String? akhir) => Tiket(
        'SBG-1',
        [Perjalanan('Jalur 2', '08.20', 'Muara Angke', 'Pulau Pari', hari)],
        const [Penumpang('A', 'KTP (NIK)', ''), Penumpang('B', 'KTP (NIK)', '')],
        93000,
        akhir);
    expect(kursiTerisi([t(null), t('Dibatalkan')], 'Jalur 2', hari), 2);
    expect(kursiTerisi([t(null)], 'Jalur 1', hari), 0);
  });
}
