import 'dart:async';

import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../toko.dart';
import '../widgets.dart';
import 'gangguan.dart';
import 'jalur.dart';

/// Hanya tampil kalau pemesan sedang banyak.
class AntreanScreen extends StatefulWidget {
  const AntreanScreen(this.pesanan, {super.key, this.didepan = 10, this.demo = false});

  final Pesanan pesanan;
  final int didepan;

  /// Simulasi untuk presentasi: hitung mundur tanpa server.
  final bool demo;

  @override
  State<AntreanScreen> createState() => _AntreanScreenState();
}

class _AntreanScreenState extends State<AntreanScreen> {
  late int _didepan = widget.didepan;
  late final Timer _timer;
  bool _memeriksa = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      widget.demo ? const Duration(milliseconds: 500) : const Duration(seconds: 5),
      (_) => _perbarui(),
    );
  }

  Future<void> _perbarui() async {
    // Saat dialog keluar terbuka, antrean berhenti dulu.
    if (_memeriksa || !mounted || ModalRoute.of(context)?.isCurrent != true) return;
    _memeriksa = true;
    final n = widget.demo
        ? _didepan - 1
        : antreanDidepan(await toko.sebelumSaya(baru: false));
    _memeriksa = false;
    if (!mounted || !_timer.isActive || ModalRoute.of(context)?.isCurrent != true) return;
    setState(() => _didepan = n);
    if (n > 0) return;
    _timer.cancel();
    final pesanan = widget.pesanan;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => JalurScreen(pesanan)),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _keluar() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Keluar dari antrean?'),
        content: const Text('Nomor antrean Anda akan hilang.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Keluar')),
        ],
      ),
    );
    if (ya != true || !mounted) return;
    _timer.cancel();
    if (!widget.demo) toko.keluarAntrean();
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      gelap: true,
      judul: 'Antrean',
      isi: [
        const SizedBox(height: 24),
        Center(
          // Khusus demo: tekan lama angka untuk melihat "Antrean penuh".
          child: GestureDetector(
            onLongPress: () {
              _timer.cancel();
              final pesanan = widget.pesanan;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => AntreanPenuhScreen(pesanan)),
              );
            },
            child: SizedBox.square(
              dimension: 220,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const SizedBox.square(
                    dimension: 220,
                    child: CircularProgressIndicator(
                      strokeWidth: 10,
                      strokeCap: StrokeCap.round,
                      color: Color(0xFFF7B267),
                      backgroundColor: Color(0xFF154666),
                      semanticsLabel: 'Menunggu giliran',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(36),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      transitionBuilder: (anak, a) => FadeTransition(
                        opacity: a,
                        child: ScaleTransition(scale: a, child: anak),
                      ),
                      child: FittedBox(
                        key: ValueKey(_didepan),
                        fit: BoxFit.scaleDown,
                        child: Text('$_didepan',
                            style: teks(72, tebal: FontWeight.w800, warna: putih)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 28),
        Text('Sedang ramai, $_didepan orang di depan Anda',
            textAlign: TextAlign.center,
            style: teks(20, tebal: FontWeight.w800, warna: putih, tinggi: 1.3)),
        const SizedBox(height: 8),
        Text('Halaman ini terbuka sendiri saat giliran Anda.',
            textAlign: TextAlign.center, style: teks(14, warna: lautMuda)),
        const SizedBox(height: 24),
        Butir('Sambil menunggu', [
          '${toko.penumpang.length} data penumpang sudah siap',
          'Siapkan aplikasi pembayaran QRIS',
          'Nomor antrean belum menjamin tiket',
        ]),
      ],
      bawah: [TombolGaris(label: 'Keluar dari antrean', onTap: _keluar)],
    );
  }
}
