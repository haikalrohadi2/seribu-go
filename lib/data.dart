import 'toko.dart';

class Jalur {
  const Jalur(this.nama, this.jam, this.kursi, this.rute,
      {this.jamPulang = '11.00', this.harga = hargaTiket, this.aktif = true});

  Jalur.dariJson(Map<String, dynamic> j)
      : nama = j['nama'] as String,
        jam = j['jam'] as String,
        jamPulang = j['jamPulang'] as String,
        kursi = j['kursi'] as int,
        harga = j['harga'] as int,
        aktif = j['aktif'] as bool,
        rute = List<String>.from(j['rute'] as List);

  final String nama, jam, jamPulang;
  final int kursi, harga;
  final bool aktif;

  /// Urut dari Muara Angke.
  final List<String> rute;

  Map<String, dynamic> toJson() => {
        'nama': nama,
        'jam': jam,
        'jamPulang': jamPulang,
        'kursi': kursi,
        'harga': harga,
        'aktif': aktif,
        'rute': rute,
      };
}

/// Jadwal awal. Setelah admin membukanya, jadwal dibaca dari database.
const jalurAwal = [
  Jalur('Jalur 1', '08.30', 24,
      ['Muara Angke', 'Pulau Untung Jawa', 'Pulau Lancang', 'Pulau Payung', 'Pulau Tidung']),
  Jalur('Jalur 2', '08.20', 5,
      ['Muara Angke', 'Pulau Untung Jawa', 'Pulau Pari', 'Pulau Panggang', 'Pulau Pramuka']),
  Jalur('Jalur 3', '08.10', 12,
      ['Muara Angke', 'Pulau Untung Jawa', 'Pulau Pari', 'Pulau Pramuka', 'Pulau Kelapa']),
];

const pelabuhan = 'Muara Angke';
const daftarPulau = [
  'Untung Jawa', 'Lancang', 'Payung', 'Tidung', 'Pari', 'Panggang', 'Pramuka', 'Kelapa', 'Harapan',
];

/// "Pari, Pramuka" menjadi rute lengkap dari Muara Angke; null kalau ada nama yang salah.
List<String>? bacaRute(String isian) {
  final hasil = <String>[pelabuhan];
  for (final bagian in isian.split(',')) {
    final nama = bagian.trim().toLowerCase().replaceFirst('pulau ', '');
    if (nama.isEmpty) continue;
    final cocok = daftarPulau.where((p) => p.toLowerCase() == nama);
    if (cocok.isEmpty || hasil.contains('Pulau ${cocok.first}')) return null;
    hasil.add('Pulau ${cocok.first}');
  }
  return hasil.length > 1 ? hasil : null;
}

bool cekJam(String jam) => RegExp(r'^([01]\d|2[0-3])\.[0-5]\d$').hasMatch(jam);

/// Kursi terisi pada satu jalur di satu hari, tanpa pesanan yang dibatalkan.
int kursiTerisi(Iterable<Tiket> tiket, String jalur, DateTime hari) {
  var n = 0;
  for (final t in tiket) {
    if (t.akhir == 'Dibatalkan') continue;
    for (final p in t.perjalanan) {
      final w = p.waktu;
      if (p.jalur == jalur && w.year == hari.year && w.month == hari.month && w.day == hari.day) {
        n += t.orang.length;
      }
    }
  }
  return n;
}

const hargaTiket = 44000;
const biayaAdmin = 5000;

/// Admin hanya sekali per transaksi.
int totalBayar(int orang, {required bool pulangPergi}) =>
    orang * hargaTiket * (pulangPergi ? 2 : 1) + biayaAdmin;

String rupiah(int n) =>
    'Rp ${n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => '.')}';

const _hari = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
const _bulan = ['Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun', 'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des'];

String tanggalPendek(DateTime t) => '${t.day} ${_bulan[t.month - 1]}';
String tanggalPanjang(DateTime t) => '${_hari[t.weekday - 1]}, ${tanggalPendek(t)}';

/// Waktu berangkat dari tanggal dan jam berbentuk '08.20'.
DateTime waktuBerangkat(DateTime hari, String jam) {
  final b = jam.split('.');
  return DateTime(hari.year, hari.month, hari.day, int.parse(b[0]), int.parse(b[1]));
}

/// Pemesanan ditutup 30 menit sebelum berangkat, sama dengan batas tiba.
bool masihBisaDipesan(DateTime berangkat, [DateTime? kini]) =>
    berangkat.difference(kini ?? DateTime.now()) > const Duration(minutes: 30);

/// Pemesan yang boleh memilih jadwal bersamaan sebelum antrean muncul.
const kapasitasPesan = 50;

/// Jumlah orang di depan dalam antrean; 0 berarti langsung masuk.
int antreanDidepan(int sebelum) =>
    sebelum < kapasitasPesan ? 0 : sebelum - kapasitasPesan + 1;

/// Satu perjalanan satu arah.
class Trip {
  const Trip(this.jalur, this.jam, this.sisa, this.rute, this.dari, this.ke, this.tanggal,
      {this.harga = hargaTiket});

  final String jalur, jam, rute, dari, ke, tanggal;
  final int sisa, harga;

  String get arah => '$dari ke $ke';

  /// 30 menit sebelum berangkat.
  String get tibaPalingLambat {
    final bagian = jam.split('.');
    final menit = int.parse(bagian[0]) * 60 + int.parse(bagian[1]) - 30;
    String dua(int v) => v.toString().padLeft(2, '0');
    return '${dua(menit ~/ 60)}.${dua(menit % 60)}';
  }
}

/// Semua kapal yang melewati [dari] lalu [ke].
/// Arah menuju Muara Angke (rute dibalik) berangkat pada jam pulang. Jalur nonaktif dilewati.
List<Trip> cariTrip(String dari, String ke, String tanggal) {
  final hasil = <Trip>[];
  for (final j in toko.jalur.where((j) => j.aktif)) {
    final a = j.rute.indexOf(dari);
    final b = j.rute.indexOf(ke);
    if (a < 0 || b < 0 || a == b) continue;
    final pulang = b < a;
    final rute = (pulang ? j.rute.reversed : j.rute)
        .map((p) => p.replaceFirst('Pulau ', ''))
        .join(' - ');
    hasil.add(Trip(j.nama, pulang ? j.jamPulang : j.jam, j.kursi, rute, dari, ke, tanggal,
        harga: j.harga));
  }
  return hasil;
}

class Pesanan {
  Pesanan({required this.dari, required this.ke, required this.besok, required this.pulangPergi});

  final String dari, ke;
  final bool besok, pulangPergi;
  Trip? pergi, pulang;
  int jumlahOrang = 1;

  /// Sisa kursi paling sedikit dari jadwal yang dipilih.
  int sisaKursi = 99;

  /// Salinan penumpang yang ikut, diisi saat lanjut bayar.
  List<Penumpang> ikut = [];

  final DateTime _dibuat = DateTime.now();

  DateTime get hariPergi =>
      DateTime(_dibuat.year, _dibuat.month, _dibuat.day + (besok ? 1 : 0));
  DateTime get hariPulang =>
      DateTime(hariPergi.year, hariPergi.month, hariPergi.day + 1);
  String get tanggalPergi => tanggalPanjang(hariPergi);
  String get tanggalPulang => tanggalPanjang(hariPulang);
  List<Trip> get trips => [if (pergi != null) pergi!, if (pulang != null) pulang!];
  int get total => trips.isEmpty
      ? totalBayar(jumlahOrang, pulangPergi: pulangPergi)
      : jumlahOrang * trips.fold<int>(0, (n, t) => n + t.harga) + biayaAdmin;
  String get namaPenumpang => ikut.map((p) => p.nama).join(', ');
}
