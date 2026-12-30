import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../theme.dart';
import '../toko.dart';
import '../widgets.dart';
import 'admin.dart';
import 'akun.dart';
import 'beranda.dart';

Widget halamanUtama() => toko.admin ? const AdminScreen() : const BerandaScreen();

/// Halaman berikutnya setelah splash, sesuai keadaan akun.
Widget halamanAwal() {
  if (!toko.sudahKenalan) return const OnboardingScreen();
  return toko.masukAkun ? halamanUtama() : const MasukScreen();
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1500), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => halamanAwal()),
      );
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: dalam,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1000),
              curve: Curves.elasticOut,
              builder: (_, v, anak) => Transform.scale(scale: v, child: anak),
              child: Container(
                width: 108,
                height: 108,
                decoration: BoxDecoration(
                    color: pelampung, borderRadius: BorderRadius.circular(32)),
                child: const Icon(Icons.sailing, size: 60, color: putih),
              ),
            ),
            const SizedBox(height: 24),
            Text('SeribuGo', style: teks(34, tebal: FontWeight.w800, warna: putih)),
            const SizedBox(height: 6),
            Text('Pesan kapal ke Kepulauan Seribu', style: teks(14, warna: lautMuda)),
          ],
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _isi = [
    (
      'Pilih pulau tujuan',
      'Lihat pulau, jalur, dan jadwal kapal Dishub dalam satu aplikasi.'
    ),
    (
      'Catat jamnya',
      'Tiket besok dibuka pukul 06.00, tiket hari ini pukul 00.00. Maksimal 2 tiket.'
    ),
    (
      'Tunjukkan e-tiket',
      'Tiba 30 menit sebelum berangkat, lalu pindai QR di dermaga Muara Angke.'
    ),
  ];
  final _geser = PageController();
  int _i = 0;

  @override
  void dispose() {
    _geser.dispose();
    super.dispose();
  }

  /// Pilihan pulau, rute kapal, lalu tiket QR.
  Widget _gambar(int i) => Container(
        height: 260,
        width: double.infinity,
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: dalam, borderRadius: BorderRadius.circular(28)),
        child: switch (i) {
          0 => _lembar([
              for (final (n, pulau) in ['Pramuka', 'Pari', 'Tidung'].indexed)
                Container(
                  margin: EdgeInsets.only(top: n == 0 ? 0 : 8),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    color: n == 1 ? lautMuda : putih,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: n == 1 ? laut : garis),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.place_outlined, color: n == 1 ? pelampung : abu),
                      const SizedBox(width: 10),
                      Expanded(
                          child: Text('Pulau $pulau',
                              style: teks(14, tebal: FontWeight.w700))),
                      if (n == 1) const Icon(Icons.check_circle, color: tosca, size: 20),
                    ],
                  ),
                ),
            ]),
          1 => _lembar([
              Text('08.20', style: teks(40, tebal: FontWeight.w800)),
              Text('Jalur 2', style: teks(13, warna: abu)),
              const SizedBox(height: 18),
              const PetaJalur(
                ['Muara Angke', 'Pulau Untung Jawa', 'Pulau Pari', 'Pulau Pramuka'],
                dari: 'Muara Angke',
                ke: 'Pulau Pramuka',
              ),
            ]),
          _ => _lembar([
              QrImageView(data: 'SeribuGo', size: 140),
              const SizedBox(height: 8),
              Text('E-tiket', style: teks(14, tebal: FontWeight.w800)),
            ]),
        },
      );

  Widget _lembar(List<Widget> isi) => Padding(
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: putih, borderRadius: BorderRadius.circular(20)),
          child: Column(mainAxisSize: MainAxisSize.min, children: isi),
        ),
      );

  Widget _halaman(int i) => SingleChildScrollView(
        child: Column(
          children: [
            _gambar(i),
            const SizedBox(height: 28),
            Text(_isi[i].$1,
                textAlign: TextAlign.center, style: teks(24, tebal: FontWeight.w800)),
            const SizedBox(height: 10),
            Text(_isi[i].$2,
                textAlign: TextAlign.center, style: teks(14, warna: abu, tinggi: 1.6)),
          ],
        ),
      );

  Future<void> _selesai() async {
    await toko.selesaiKenalan();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => halamanAwal()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final akhir = _i == _isi.length - 1;
    return Halaman(
      isi: [
        Align(
          alignment: Alignment.centerRight,
          child: akhir
              ? const SizedBox(height: 48)
              : TextButton(onPressed: _selesai, child: const Text('Lewati')),
        ),
        SizedBox(
          height: 450,
          child: PageView(
            controller: _geser,
            onPageChanged: (i) => setState(() => _i = i),
            children: [for (var i = 0; i < _isi.length; i++) _halaman(i)],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var d = 0; d < _isi.length; d++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: d == _i ? 32 : 8,
                height: 8,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: d == _i ? laut : garis,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
          ],
        ),
      ],
      bawah: [
        TombolUtama(
          label: akhir ? 'Mulai' : 'Lanjut',
          onTap: akhir
              ? _selesai
              : () {
                  _geser.nextPage(
                      duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
                },
        ),
      ],
    );
  }
}
