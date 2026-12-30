import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../foto.dart';
import '../jalankan.dart';
import '../theme.dart';
import '../toko.dart';
import '../widgets.dart';
import 'antrean.dart';
import 'batas.dart';
import 'data_penumpang.dart';
import 'gangguan.dart';
import 'jalur.dart';
import 'jelajah.dart';
import 'profil.dart';
import 'tiket.dart';

const tempat = [
  'Muara Angke',
  'Pulau Pramuka',
  'Pulau Harapan',
  'Pulau Pari',
  'Pulau Tidung',
  'Pulau Panggang',
  'Pulau Untung Jawa',
];

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  String _dari = tempat[0];
  String _ke = tempat[1];
  bool _besok = true;
  bool _pulangPergi = false;
  int _tab = 0;
  late final Timer _detak;

  @override
  void initState() {
    super.initState();
    // Hitung mundur jam pesan diperbarui terus.
    _detak = Timer.periodic(const Duration(seconds: 20), (_) => setState(() {}));
    // Kalau data gagal diambil saat aplikasi dibuka, coba lagi.
    if (toko.masukAkun && !toko.termuat) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
    }
  }

  @override
  void dispose() {
    _detak.cancel();
    super.dispose();
  }

  Future<bool> _muat() async {
    final ok = await jalankan(context, toko.muatAkun);
    if (mounted) setState(() {});
    return ok;
  }

  void _pesanKe(String pulau) => setState(() {
        _dari = tempat.first;
        _ke = pulau;
        _tab = 0;
      });

  Future<void> _buka(Widget halaman) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => halaman));
    // Data penumpang bisa berubah selama di halaman lain.
    if (mounted) setState(() {});
  }

  Pesanan _pesanan() =>
      Pesanan(dari: _dari, ke: _ke, besok: _besok, pulangPergi: _pulangPergi);

  Future<void> _cariTiket() async {
    final koneksi = await Connectivity().checkConnectivity();
    if (!mounted) return;
    if (koneksi.contains(ConnectivityResult.none)) {
      _buka(const TanpaInternetScreen());
      return;
    }
    // Tanpa data akun, penumpang tersimpan bisa tertimpa.
    if (toko.masukAkun && !toko.termuat && !await _muat()) return;
    if (!mounted) return;
    if (toko.sisaKuota == 0) {
      _buka(const BatasScreen());
      return;
    }
    // Admin mungkin baru mengubah jadwal.
    if (toko.masukAkun) await toko.segarkanJadwal();
    final pesanan = _pesanan();
    // Tidak perlu antre kalau tidak ada kapal yang bisa dipesan.
    final adaKapal = cariTrip(_dari, _ke, pesanan.tanggalPergi).any((t) =>
        masihBisaDipesan(waktuBerangkat(pesanan.hariPergi, t.jam)));
    final didepan = adaKapal ? antreanDidepan(await toko.sebelumSaya()) : 0;
    if (!mounted) return;
    _buka(didepan > 0
        ? AntreanScreen(pesanan, didepan: didepan)
        : JalurScreen(pesanan));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (keluar, _) {
        if (!keluar) setState(() => _tab = 0);
      },
      child: Scaffold(
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Beranda'),
            NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: 'Jelajah'),
            NavigationDestination(
                icon: Icon(Icons.confirmation_number_outlined),
                selectedIcon: Icon(Icons.confirmation_number),
                label: 'Tiket'),
            NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Profil'),
          ],
        ),
        body: SafeArea(
          top: _tab != 0,
          bottom: false,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: KeyedSubtree(
              key: ValueKey(_tab),
              child: switch (_tab) {
                1 => JelajahTab(onPesan: _pesanKe),
                2 => const TiketTab(),
                3 => const ProfilTab(),
                _ => _beranda(),
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _beranda() {
    final atas = MediaQuery.paddingOf(context).top;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, atas + 8, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _kepala(),
              const SizedBox(height: 12),
              Muncul(urutan: 1, child: _cari()),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Muncul(urutan: 3, child: _jamPesan()),
              const SizedBox(height: 12),
              const Divider(),
              Muncul(urutan: 4, child: _dataPenumpang()),
              const Divider(),
              const SizedBox(height: 22),
              Text('Jelajahi pulau', style: teks(17, tebal: FontWeight.w800)),
              const SizedBox(height: 10),
              Muncul(urutan: 5, child: _populer()),
            ],
          ),
        ),
      ],
    ),
    );
  }

  Widget _kepala() {
    final nama = toko.penumpang.first.nama;
    final sapaan = nama == 'Tamu' ? '' : ', ${nama.split(' ').first}';
    Widget bulatan(double ukuran) => Container(
          width: ukuran,
          height: ukuran,
          decoration: const BoxDecoration(color: Color(0x1FFFFFFF), shape: BoxShape.circle),
        );
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('SeribuGo', style: teks(18, tebal: FontWeight.w800, warna: dalam)),
            IconButton(
              tooltip: 'Profil',
              onPressed: () => setState(() => _tab = 3),
              icon: Inisial(nama, radius: 20),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: ColoredBox(
            color: laut,
            child: Stack(
              children: [
                Positioned(right: -30, top: -40, child: bulatan(140)),
                Positioned(right: 50, bottom: -50, child: bulatan(90)),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Khusus demo: tekan lama judul untuk melihat antrean.
                      GestureDetector(
                        onLongPress: () => _buka(AntreanScreen(_pesanan(), demo: true)),
                        child: Text('Mau ke pulau\nmana$sapaan?',
                            style: teks(26,
                                tebal: FontWeight.w800, warna: putih, tinggi: 1.2)),
                      ),
                      const SizedBox(height: 8),
                      Text('Kapal Dishub dari Muara Angke', style: teks(13, warna: putih)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _cari() {
    final kini = DateTime.now();
    return Kartu(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.centerRight,
            children: [
              Column(
                children: [
                  _tempat('Berangkat dari', _dari, _ke, laut,
                      (v) => setState(() => _dari = v)),
                  const Divider(indent: 32, endIndent: 56),
                  _tempat('Tujuan', _ke, _dari, pelampung,
                      (v) => setState(() => _ke = v)),
                ],
              ),
              IconButton.outlined(
                tooltip: 'Tukar asal dan tujuan',
                style: IconButton.styleFrom(
                    backgroundColor: putih, side: const BorderSide(color: garis)),
                onPressed: () => setState(() {
                  final lama = _dari;
                  _dari = _ke;
                  _ke = lama;
                }),
                icon: const Icon(Icons.swap_vert, color: laut),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _tanggal('Besok, ${tanggalPendek(kini.add(const Duration(days: 1)))}', true),
              const SizedBox(width: 8),
              _tanggal('Hari ini, ${tanggalPendek(kini)}', false),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('Pulang pergi', style: teks(14, tebal: FontWeight.w700)),
            value: _pulangPergi,
            onChanged: (v) => setState(() => _pulangPergi = v),
          ),
          TombolUtama(label: 'Cari kapal', onTap: _cariTiket),
        ],
      ),
    );
  }

  Widget _tanggal(String label, bool nilai) {
    final dipilih = _besok == nilai;
    return Expanded(
      child: Semantics(
        selected: dipilih,
        button: true,
        child: Material(
          color: dipilih ? lautMuda : putih,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: dipilih ? laut : garis, width: dipilih ? 2 : 1),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => setState(() => _besok = nilai),
            child: SizedBox(
              height: 48,
              child: Center(
                child: Text(label,
                    style: teks(13,
                        tebal: dipilih ? FontWeight.w700 : FontWeight.w500,
                        warna: dipilih ? dalam : abu)),
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _keterangan(String t) {
    if (t == tempat.first) return 'Dermaga';
    final nomor = [
      for (final j in toko.jalur.where((j) => j.aktif))
        if (j.rute.contains(t)) j.nama.replaceFirst('Jalur ', ''),
    ]..sort();
    return nomor.isEmpty ? 'Jadwal Dishub' : 'Jalur ${nomor.join(', ')}';
  }

  Future<void> _pilihTempat(
      String label, String nilai, String seberang, ValueChanged<String> onPilih) async {
    final hasil = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(label, style: teks(18, tebal: FontWeight.w800)),
            ),
            for (final t in tempat)
              if (t != seberang)
                ListTile(
                  leading: Icon(
                      t == tempat.first ? Icons.directions_boat_outlined : Icons.place_outlined,
                      color: laut),
                  title: Text(t, style: teks(15, tebal: FontWeight.w700)),
                  subtitle: Text(_keterangan(t), style: teks(12, warna: abu)),
                  trailing: t == nilai ? const Icon(Icons.check, color: tosca) : null,
                  onTap: () => Navigator.pop(c, t),
                ),
          ],
        ),
      ),
    );
    if (hasil != null && mounted) onPilih(hasil);
  }

  Widget _tempat(String label, String nilai, String seberang, Color warna,
      ValueChanged<String> onPilih) {
    return InkWell(
      onTap: () => _pilihTempat(label, nilai, seberang, onPilih),
      child: SizedBox(
        height: 60,
        child: Row(
          children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                  shape: BoxShape.circle, border: Border.all(color: warna, width: 4)),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: teks(12, warna: abu)),
                  Text(nilai, style: teks(17, tebal: FontWeight.w700)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _jamPesan() {
    final kini = DateTime.now();
    final buka = DateTime(kini.year, kini.month, kini.day, _besok ? 6 : 0);
    final tutup = DateTime(kini.year, kini.month, kini.day, _besok ? 24 : 6);
    final dibuka = !kini.isBefore(buka) && kini.isBefore(tutup);
    final sisa = tutup.difference(kini);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_besok ? 'Pemesanan tiket besok' : 'Pemesanan tiket hari ini',
              style: teks(14, tebal: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(
            dibuka
                ? 'Dibuka sampai ${_besok ? '00.00' : '06.00'}, sisa ${sisa.inHours} jam ${sisa.inMinutes % 60} mnt'
                : 'Di luar jam ${_besok ? '06.00 sampai 00.00' : '00.00 sampai 06.00'} (demo: tetap bisa)',
            style: teks(12, warna: abu),
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: dibuka ? sisa.inMinutes / tutup.difference(buka).inMinutes : 0,
            minHeight: 6,
            color: tosca,
            backgroundColor: garis,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }

  Widget _dataPenumpang() {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      onTap: () => _buka(const DataPenumpangScreen()),
      leading: const Icon(Icons.group_outlined, color: laut),
      title: Text('Data penumpang', style: teks(14, tebal: FontWeight.w800)),
      subtitle: Text(toko.penumpang.map((p) => p.nama).join(', '),
          style: teks(12, warna: abu)),
      trailing: const Icon(Icons.chevron_right, color: abu),
    );
  }

  Widget _populer() {
    const pilihan = ['Pulau Pramuka', 'Pulau Pari', 'Pulau Tidung'];
    return Row(
      children: [
        for (final (i, t) in pilihan.indexed) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: Kartu(
              onTap: () => _pesanKe(t),
              child: FotoJudul(t,
                  judul: namaPendek(t), sub: _keterangan(t), tinggi: 140, kecil: true),
            ),
          ),
        ],
      ],
    );
  }
}
