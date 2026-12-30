import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../data.dart';
import '../theme.dart';
import '../toko.dart';
import '../widgets.dart';

class EtiketScreen extends StatelessWidget {
  const EtiketScreen(this.tiket, {super.key});

  final Tiket tiket;

  @override
  Widget build(BuildContext context) {
    return Halaman(
      gelap: true,
      judul: 'E-tiket',
      isi: [
        // Pulang pergi mendapat dua tiket, masing-masing dengan QR sendiri.
        for (final (i, t) in tiket.perjalanan.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _kartu(t, '${tiket.kode}-${i + 1}'),
          ),
      ],
      bawah: [
        TombolGaris(
          label: 'Kembali ke beranda',
          onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
      ],
    );
  }

  Widget _info(String label, String nilai) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: teks(12, warna: abu)),
          Text(nilai, style: teks(15, tebal: FontWeight.w700)),
        ],
      );

  Widget _ujung(String tempat, String bawah, CrossAxisAlignment rata) => Expanded(
        child: Column(
          crossAxisAlignment: rata,
          children: [
            Text(namaPendek(tempat), style: teks(22, tebal: FontWeight.w800)),
            Text(bawah, style: teks(13, warna: abu)),
          ],
        ),
      );

  /// Garis putus-putus dengan coakan di kiri dan kanan, seperti sobekan tiket.
  Widget _sobek() {
    const coak = DecoratedBox(
      decoration: BoxDecoration(color: dalam, shape: BoxShape.circle),
      child: SizedBox.square(dimension: 24),
    );
    return SizedBox(
      height: 24,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 22,
            right: 22,
            top: 11,
            child: Row(
              children: List.generate(
                24,
                (i) => Expanded(child: Container(height: 2, color: i.isEven ? garis : null)),
              ),
            ),
          ),
          const Positioned(left: -12, child: coak),
          const Positioned(right: -12, child: coak),
        ],
      ),
    );
  }

  Widget _kartu(Perjalanan t, String kode) {
    final tiba = t.waktu.subtract(const Duration(minutes: 30));
    String dua(int v) => v.toString().padLeft(2, '0');
    return Container(
      decoration: BoxDecoration(color: putih, borderRadius: BorderRadius.circular(24)),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _ujung(t.dari, t.jam, CrossAxisAlignment.start),
                    const Icon(Icons.directions_boat_filled, color: laut, size: 28),
                    _ujung(t.ke, t.jalur, CrossAxisAlignment.end),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(child: _info('Tanggal', tanggalPanjang(t.waktu))),
                    Expanded(
                        child: _info(
                            'Tiba paling lambat', '${dua(tiba.hour)}.${dua(tiba.minute)}')),
                  ],
                ),
                const SizedBox(height: 14),
                for (final o in tiket.orang) _info(o.nama, o.identitas),
              ],
            ),
          ),
          _sobek(),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 14, 22, 24),
            child: Column(
              children: [
                QrImageView(data: kode, size: 180),
                const SizedBox(height: 8),
                Text(kode, style: teks(14, tebal: FontWeight.w800)),
                const SizedBox(height: 4),
                Text('Tunjukkan di dermaga dan bawa identitas asli',
                    textAlign: TextAlign.center, style: teks(12, warna: abu)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
