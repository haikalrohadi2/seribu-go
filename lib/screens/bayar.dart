import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../data.dart';
import '../jalankan.dart';
import '../theme.dart';
import '../toko.dart';
import '../widgets.dart';
import 'etiket.dart';
import 'gangguan.dart';

class BayarScreen extends StatefulWidget {
  const BayarScreen(this.pesanan, {super.key});

  final Pesanan pesanan;

  @override
  State<BayarScreen> createState() => _BayarScreenState();
}

class _BayarScreenState extends State<BayarScreen> {
  int _detik = 300;
  bool _sibuk = false;
  late final Timer _timer;

  Pesanan get p => widget.pesanan;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      setState(() => _detik--);
      // Saat pesanan sedang disimpan, waktu habis tidak membatalkannya.
      if (_detik > 0 || _sibuk) return;
      t.cancel();
      _gagal();
    });
  }

  void _gagal() {
    _timer.cancel();
    final pesanan = p;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => BayarGagalScreen(pesanan)),
      (r) => r.isFirst,
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _bayar() async {
    // Ketukan ganda tidak boleh membuat dua tiket.
    if (_sibuk || !_timer.isActive) return;
    final tiket = _buatTiket();
    if (tiket.perjalanan.any((t) => !masihBisaDipesan(t.waktu))) {
      _gagal();
      return;
    }
    _sibuk = true;
    final kapasitas = {for (final t in p.trips) t.jalur: t.sisa};
    final ok = await jalankan(context, () => toko.pesan(tiket, kapasitas));
    _sibuk = false;
    if (!ok || !mounted) return;
    _timer.cancel();
    toko.keluarAntrean();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => BerhasilScreen(tiket)),
      (r) => r.isFirst,
    );
  }

  // shortcut: pembayaran dianggap lunas; pasang gateway pembayaran saat ada server.
  Tiket _buatTiket() {
    final kini = DateTime.now();
    return Tiket(
      'SBG-${kini.millisecondsSinceEpoch ~/ 1000}',
      [
        for (final (i, t) in p.trips.indexed)
          Perjalanan(t.jalur, t.jam, t.dari, t.ke,
              waktuBerangkat(i == 0 ? p.hariPergi : p.hariPulang, t.jam)),
      ],
      p.ikut,
      p.total,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sisa =
        '${(_detik ~/ 60).toString().padLeft(2, '0')}:${(_detik % 60).toString().padLeft(2, '0')}';
    return Halaman(
      judul: 'Pembayaran',
      isi: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
              color: pelampung.withValues(alpha: .1), borderRadius: BorderRadius.circular(14)),
          child: Row(
            children: [
              const Icon(Icons.timer_outlined, color: pelampung),
              const SizedBox(width: 10),
              Expanded(child: Text('Kursi ditahan', style: teks(14, tebal: FontWeight.w700))),
              Text(sisa, style: teks(18, tebal: FontWeight.w800, warna: pelampung)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Kartu(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Text('Scan QRIS', style: teks(15, tebal: FontWeight.w800)),
              const SizedBox(height: 14),
              QrImageView(data: 'SIMULASI QRIS SeribuGo ${p.total}', size: 180),
              const SizedBox(height: 10),
              const Pil('QRIS simulasi, jangan dibayar', warna: pelampung),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Kartu(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              for (final t in p.trips) ...[
                Baris(t.jalur, '${t.tanggal}, ${t.jam}'),
                Baris('Rute', t.arah),
              ],
              const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Divider()),
              Baris('Penumpang', p.namaPenumpang),
              Baris('Tiket', rupiah(p.total - biayaAdmin)),
              Baris('Biaya admin', rupiah(biayaAdmin)),
            ],
          ),
        ),
      ],
      bawah: [
        // Khusus demo: tekan lama total untuk melihat "Bayar gagal".
        GestureDetector(
          onLongPress: _gagal,
          behavior: HitTestBehavior.opaque,
          child: Row(
            children: [
              Expanded(child: Text('Total bayar', style: teks(13, warna: abu))),
              Text(rupiah(p.total), style: teks(24, tebal: FontWeight.w800)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        TombolUtama(label: 'Cek status pembayaran', onTap: _bayar),
      ],
    );
  }
}

class BerhasilScreen extends StatelessWidget {
  const BerhasilScreen(this.tiket, {super.key});

  final Tiket tiket;

  @override
  Widget build(BuildContext context) {
    return Halaman(
      gelap: true,
      isi: [
        const SizedBox(height: 120),
        Center(
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            curve: Curves.elasticOut,
            builder: (_, v, anak) => Transform.scale(scale: v, child: anak),
            child: const CircleAvatar(
              radius: 60,
              backgroundColor: tosca,
              child: Icon(Icons.check_rounded, size: 72, color: putih),
            ),
          ),
        ),
        const SizedBox(height: 32),
        Text('Pembayaran berhasil',
            textAlign: TextAlign.center,
            style: teks(26, tebal: FontWeight.w800, warna: putih)),
        const SizedBox(height: 10),
        Text('E-tiket tersimpan di tab Tiket.',
            textAlign: TextAlign.center, style: teks(14, warna: lautMuda)),
      ],
      bawah: [
        TombolUtama(
          label: 'Lihat e-tiket',
          onTap: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => EtiketScreen(tiket)),
            );
          },
        ),
      ],
    );
  }
}
