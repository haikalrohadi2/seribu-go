import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';

const jenisIdentitas = ['KTP (NIK)', 'KIA', 'Kartu Keluarga (KK)', 'Paspor'];
const maksTiket = 2;

/// Nomor identitas disamarkan sebelum disimpan, jadi nomor asli tidak pernah disimpan.
String samarkan(String n) {
  final tampak = n.length >= 12 ? 4 : 2;
  return '${n.substring(0, tampak)}********${n.substring(n.length - tampak)}';
}

/// Mengembalikan pesan kesalahan, atau null kalau nomornya benar.
String? cekNomor(String jenis, String nomor) {
  if (jenis == 'Paspor') {
    return RegExp(r'^[A-Za-z0-9]{6,12}$').hasMatch(nomor)
        ? null
        : 'Isi nomor paspor (huruf dan angka)';
  }
  return RegExp(r'^\d{16}$').hasMatch(nomor) ? null : 'Isi nomor identitas (16 digit)';
}

class Penumpang {
  const Penumpang(this.nama, this.jenis, this.identitas);

  Penumpang.dariJson(Map<String, dynamic> j)
      : nama = j['nama'] as String,
        jenis = j['jenis'] as String,
        identitas = j['identitas'] as String;

  final String nama, jenis, identitas;

  String get label => identitas.isEmpty
      ? 'Identitas belum diisi'
      : '${jenis.startsWith('KTP') ? 'KTP' : jenis}  $identitas';

  Map<String, dynamic> toJson() => {'nama': nama, 'jenis': jenis, 'identitas': identitas};
}

class Akun {
  const Akun(this.nama, this.email, this.hp);

  final String nama, email, hp;
}

class Perjalanan {
  Perjalanan(this.jalur, this.jam, this.dari, this.ke, this.waktu);

  Perjalanan.dariJson(Map<String, dynamic> j)
      : jalur = j['jalur'] as String,
        jam = j['jam'] as String,
        dari = j['dari'] as String,
        ke = j['ke'] as String,
        waktu = DateTime.parse(j['waktu'] as String);

  final String jalur, jam, dari, ke;
  final DateTime waktu;

  Map<String, dynamic> toJson() =>
      {'jalur': jalur, 'jam': jam, 'dari': dari, 'ke': ke, 'waktu': waktu.toIso8601String()};
}

/// Pesanan yang sudah dibayar.
class Tiket {
  Tiket(this.kode, this.perjalanan, this.orang, this.total, [this.akhir, this.naik = false]);

  Tiket.dariJson(Map<String, dynamic> j)
      : kode = j['kode'] as String,
        perjalanan = [for (final p in j['perjalanan'] as List) Perjalanan.dariJson(p)],
        orang = [for (final o in j['orang'] as List) Penumpang.dariJson(o)],
        total = j['total'] as int,
        akhir = j['akhir'] as String?,
        naik = j['naik'] as bool? ?? false;

  final String kode;
  final List<Perjalanan> perjalanan;
  final List<Penumpang> orang;
  final int total;

  /// Status yang dipaksa (dibatalkan admin, atau demo), null berarti mengikuti jam.
  String? akhir;

  /// Ditandai admin saat penumpang naik kapal.
  bool naik;

  String get status =>
      akhir ?? (perjalanan.last.waktu.isAfter(DateTime.now()) ? 'Aktif' : 'Selesai');

  Map<String, dynamic> toJson() => {
        'kode': kode,
        'perjalanan': perjalanan,
        'orang': orang,
        'total': total,
        'akhir': akhir,
        'naik': naik,
      };
}

typedef Pesan = ({DocumentReference<Map<String, dynamic>> ref, Tiket tiket});

/// Kursi habis saat pesanan disimpan.
class KursiHabis implements Exception {}

/// Objek biasa (Map/List) yang bisa disimpan ke Firestore.
Map<String, dynamic> _polos(Object o) => jsonDecode(jsonEncode(o)) as Map<String, dynamic>;

String _idKursi(String jalur, DateTime waktu) => '${jalur}_${waktu.toIso8601String()}';

/// Akun, penumpang, dan tiket ada di Firebase. Perangkat hanya mencatat
/// status onboarding dan jatah tiket yang sudah dipakai di HP ini.
class Toko {
  // Dibaca saat dibutuhkan, supaya tes widget tidak perlu Firebase.
  FirebaseFirestore get _db => FirebaseFirestore.instance;
  FirebaseAuth get _auth => FirebaseAuth.instance;
  DocumentReference<Map<String, dynamic>> get _saya =>
      _db.collection('users').doc(_auth.currentUser!.uid);

  static const _tamu = [Penumpang('Tamu', 'KTP (NIK)', '')];

  Akun? akun;
  bool sudahKenalan = false;

  /// Akun ini terdaftar di koleksi `admin`.
  bool admin = false;

  List<Jalur> jalur = jalurAwal;

  /// false selama data akun belum berhasil diambil dari server.
  bool termuat = false;

  /// Urutan pertama adalah pemesan dan tidak bisa dihapus.
  List<Penumpang> penumpang = List.of(_tamu);

  /// Tiket akun ini, terbaru di urutan pertama.
  List<Tiket> tiket = [];

  /// Tiket yang dibuat dari HP ini oleh akun mana pun.
  List<Tiket> tiketHp = [];

  bool get masukAkun => akun != null;

  /// Batas 2 tiket berlaku per akun dan per perangkat.
  int get terpakai => {
        for (final t in [...tiketHp, ...tiket]) t.kode: t,
      }.values.where((t) => t.status == 'Aktif').fold(0, (n, t) => n + t.orang.length);

  int get sisaKuota => (maksTiket - terpakai).clamp(0, maksTiket);

  Future<void> muat() async {
    final prefs = await SharedPreferences.getInstance();
    sudahKenalan = prefs.getBool('kenalan') ?? false;
    final hp = prefs.getString('tiketHp');
    tiketHp = hp == null ? [] : [for (final j in jsonDecode(hp) as List) Tiket.dariJson(j)];
  }

  Future<void> _simpanHp() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('kenalan', sudahKenalan);
    await prefs.setString('tiketHp', jsonEncode(tiketHp));
  }

  Future<void> selesaiKenalan() {
    sudahKenalan = true;
    return _simpanHp();
  }

  /// Ambil data akun yang sedang login. Tidak melakukan apa pun kalau belum login.
  Future<void> muatAkun() async {
    final user = _auth.currentUser;
    if (user == null) return;
    akun = Akun(user.displayName ?? 'Tamu', user.email ?? '', '');
    final data = (await _saya.get()).data();
    final nama = data?['nama'] as String? ?? akun!.nama;
    akun = Akun(nama, akun!.email, data?['hp'] as String? ?? '');
    final daftarOrang = data?['penumpang'] as List?;
    penumpang = daftarOrang == null || daftarOrang.isEmpty
        ? [Penumpang(nama, jenisIdentitas.first, '')]
        : [for (final j in daftarOrang) Penumpang.dariJson(j)];
    final hasil = await _saya.collection('tiket').get();
    tiket = [for (final d in hasil.docs) Tiket.dariJson(d.data())]
      ..sort((a, b) => b.kode.compareTo(a.kode));
    termuat = true;
    try {
      admin = (await _db.collection('admin').doc(user.uid).get()).exists;
    } on FirebaseException {
      admin = false;
    }
    await segarkanJadwal();
  }

  /// Seperti [muatJadwal], tapi kalau gagal tetap memakai jadwal yang ada.
  Future<void> segarkanJadwal() async {
    try {
      await muatJadwal().timeout(const Duration(seconds: 5));
    } catch (_) {
      // Pesanan tetap dicek lagi ke server saat dibayar.
    }
  }

  Future<void> muatJadwal() async {
    final hasil = await _db.collection('jadwal').get();
    if (hasil.docs.isEmpty) return;
    jalur = [for (final d in hasil.docs) Jalur.dariJson(d.data())]
      ..sort((a, b) => a.nama.compareTo(b.nama));
  }

  // ---- Khusus admin ----

  /// Database yang masih kosong diisi jadwal awal.
  Future<void> siapkanJadwal() async {
    final hasil = await _db.collection('jadwal').get();
    if (hasil.docs.isEmpty) {
      for (final j in jalurAwal) {
        await simpanJalur(j);
      }
    }
    await muatJadwal();
  }

  Future<void> simpanJalur(Jalur j) => _db.collection('jadwal').doc(j.nama).set(j.toJson());

  Future<void> hapusJalur(String nama) => _db.collection('jadwal').doc(nama).delete();

  /// Pesanan semua pengguna, terbaru di urutan pertama.
  // shortcut: semua pesanan diambil sekaligus; beri batas kalau sudah ribuan.
  Future<List<Pesan>> semuaPesanan() async {
    final hasil = await _db.collectionGroup('tiket').get();
    return [for (final d in hasil.docs) (ref: d.reference, tiket: Tiket.dariJson(d.data()))]
      ..sort((a, b) => b.tiket.kode.compareTo(a.tiket.kode));
  }

  Future<void> tandaiNaik(Pesan p) => p.ref.update({'naik': true});

  /// Membatalkan pesanan sekaligus mengembalikan kursinya.
  Future<void> batalkan(Pesan p) => _db.runTransaction((tx) async {
        final lama = (await tx.get(p.ref)).data();
        if (lama == null || lama['akhir'] == 'Dibatalkan') return;
        final t = Tiket.dariJson(lama);
        final baru = <DocumentReference<Map<String, dynamic>>, int>{};
        for (final j in t.perjalanan) {
          final ref = _db.collection('kursi').doc(_idKursi(j.jalur, j.waktu));
          final n = ((await tx.get(ref)).data()?['terpesan'] as int? ?? 0) - t.orang.length;
          baru[ref] = n < 0 ? 0 : n;
        }
        for (final e in baru.entries) {
          tx.set(e.key, {'terpesan': e.value});
        }
        tx.update(p.ref, {'akhir': 'Dibatalkan'});
      });

  DocumentReference<Map<String, dynamic>> get _antre =>
      _db.collection('antrean').doc(_auth.currentUser!.uid);

  /// Jumlah pemesan lain yang masuk lebih dulu dalam 5 menit terakhir.
  /// Kalau server tidak menjawab, pemesan tidak ditahan.
  // shortcut: antrean dihitung di HP (bergantung jam HP, bisa diakali);
  // pindahkan ke server kalau tiketnya sudah sungguhan.
  Future<int> sebelumSaya({bool baru = true}) async {
    const batas = Duration(seconds: 5);
    try {
      if (baru) await _antre.set({'masuk': FieldValue.serverTimestamp()}).timeout(batas);
      final saya = (await _antre.get().timeout(batas)).data()?['masuk'] as Timestamp?;
      if (saya == null) return 0;
      final hasil = await _db
          .collection('antrean')
          .where('masuk',
              isGreaterThan: Timestamp.fromDate(
                  DateTime.now().subtract(const Duration(minutes: 5))),
              isLessThan: saya)
          .count()
          .get()
          .timeout(batas);
      return hasil.count ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<void> keluarAntrean() async {
    try {
      await _antre.delete().timeout(const Duration(seconds: 5));
    } catch (_) {
      // Catatan antrean kedaluwarsa sendiri setelah 5 menit.
    }
  }

  Future<void> daftar(String nama, String email, String hp, String sandi) async {
    final hasil = await _auth.createUserWithEmailAndPassword(email: email, password: sandi);
    await hasil.user!.updateDisplayName(nama);
    await _saya.set({
      'nama': nama,
      'hp': hp,
      'penumpang': [Penumpang(nama, jenisIdentitas.first, '').toJson()],
    });
    await muatAkun();
  }

  Future<void> masuk(String email, String sandi) async {
    await _auth.signInWithEmailAndPassword(email: email, password: sandi);
    await muatAkun();
  }

  Future<void> keluar() async {
    await _auth.signOut();
    akun = null;
    admin = false;
    termuat = false;
    penumpang = List.of(_tamu);
    tiket = [];
  }

  /// Email berisi tautan; kata sandi baru dibuat di halaman Firebase.
  Future<void> kirimReset(String email) => _auth.sendPasswordResetEmail(email: email);

  Future<void> _simpanPenumpang(List<Penumpang> baru) async {
    await _saya.set(
        {'penumpang': [for (final p in baru) p.toJson()]}, SetOptions(merge: true));
    penumpang = baru;
  }

  /// [index] null berarti penumpang baru.
  Future<void> simpanPenumpang(Penumpang p, [int? index]) {
    final baru = List.of(penumpang);
    if (index != null) {
      baru[index] = p;
    } else if (baru.length < maksTiket) {
      baru.add(p);
    }
    return _simpanPenumpang(baru);
  }

  Future<void> hapus(int index) =>
      _simpanPenumpang([for (final (i, p) in penumpang.indexed) if (i != index || i == 0) p]);

  Future<void> ubahProfil(String nama, String hp) async {
    final lama = penumpang.first;
    final baru = [Penumpang(nama, lama.jenis, lama.identitas), ...penumpang.skip(1)];
    await _saya.set({
      'nama': nama,
      'hp': hp,
      'penumpang': [for (final p in baru) p.toJson()],
    }, SetOptions(merge: true));
    penumpang = baru;
    akun = Akun(nama, akun!.email, hp);
  }

  /// Kursi yang sudah dipesan semua pengguna untuk satu keberangkatan.
  Future<int> kursiTerpesan(String jalur, DateTime waktu) async {
    final d = await _db.collection('kursi').doc(_idKursi(jalur, waktu)).get();
    return d.data()?['terpesan'] as int? ?? 0;
  }

  /// Menyimpan tiket dan mengurangi kursi dalam satu transaksi.
  Future<void> pesan(Tiket t, Map<String, int> kapasitas) async {
    await _db.runTransaction((tx) async {
      // Firestore mewajibkan semua pembacaan selesai sebelum menulis.
      final baru = <DocumentReference<Map<String, dynamic>>, int>{};
      for (final p in t.perjalanan) {
        final ref = _db.collection('kursi').doc(_idKursi(p.jalur, p.waktu));
        final n = ((await tx.get(ref)).data()?['terpesan'] as int? ?? 0) + t.orang.length;
        // Admin bisa saja baru mengubah kursi atau menutup jalur.
        final jadwal = (await tx.get(_db.collection('jadwal').doc(p.jalur))).data();
        if (jadwal?['aktif'] == false) throw KursiHabis();
        if (n > (jadwal?['kursi'] as int? ?? kapasitas[p.jalur]!)) throw KursiHabis();
        baru[ref] = n;
      }
      for (final e in baru.entries) {
        tx.set(e.key, {'terpesan': e.value});
      }
      tx.set(_saya.collection('tiket').doc(t.kode), _polos(t));
    });
    tiket.insert(0, t);
    tiketHp.insert(0, t);
    await _simpanHp();
  }

  /// Hanya untuk demo: mengakhiri semua tiket aktif ('Selesai' atau 'Dibatalkan').
  Future<void> akhiriSemua(String status) async {
    for (final t in tiket.where((t) => t.status == 'Aktif')) {
      await _saya.collection('tiket').doc(t.kode).update({'akhir': status});
      t.akhir = status;
    }
    for (final t in tiketHp.where((t) => t.status == 'Aktif')) {
      t.akhir = status;
    }
    await _simpanHp();
  }
}

final toko = Toko();
