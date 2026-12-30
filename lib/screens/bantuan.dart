import 'package:flutter/material.dart';

import '../foto.dart';
import '../theme.dart';
import '../widgets.dart';

const _bantuan = [
  (
    'Identitas dan tiket bayi',
    'Pakai KTP, KIA, KK, atau paspor. Bayi tetap dihitung satu tiket. Bawa identitas asli saat naik kapal.'
  ),
  (
    'Batas 2 tiket per perangkat',
    'Satu HP maksimal memegang 2 tiket aktif. Bisa pesan lagi setelah perjalanan selesai.'
  ),
  (
    'Jam pesan dan kedatangan',
    'Tiket besok dibuka 06.00 sampai 00.00, tiket hari ini 00.00 sampai 06.00. Tiba 30 menit sebelum berangkat.'
  ),
];

// Judul sama dengan hi-fi; penjelasan diringkas, cocokkan lagi dengan ketentuan resmi.
const _ketentuan = [
  ('Maksimal 2 tiket per perangkat', 'Satu perangkat hanya bisa memegang 2 tiket aktif.'),
  ('Pembayaran hanya lewat QRIS', 'Tidak ada pembayaran tunai atau transfer.'),
  ('Refund karena force majeure', 'Dana dikembalikan jika kapal batal karena keadaan di luar kendali, misalnya cuaca buruk.'),
  ('Kuota sesuai kapasitas kapal', 'Jumlah tiket mengikuti kapasitas tiap kapal.'),
  ('Anak usia 0 tahun tetap bayar', 'Bayi tetap membutuhkan satu tiket.'),
  ('Kuota habis, tidak bisa memesan', 'Jika kuota habis, pilih jalur atau tanggal lain.'),
  ('Tiket dikirim ke email', 'Pada versi demo ini e-tiket hanya tersimpan di aplikasi.'),
  ('Tiba 30 menit sebelum berangkat', 'Datang ke dermaga paling lambat 30 menit sebelum jadwal.'),
  ('Wajib bawa kartu identitas', 'Identitas asli diperiksa sebelum naik kapal.'),
];

class BantuanScreen extends StatelessWidget {
  const BantuanScreen({super.key});

  Widget _daftar(List<(String, String)> isi) => Kartu(
        child: Column(
          children: [
            for (final b in isi)
              ExpansionTile(
                shape: const Border(),
                title: Text(b.$1, style: teks(14, tebal: FontWeight.w700)),
                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                expandedCrossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(b.$2, style: teks(13, warna: abu, tinggi: 1.5))],
              ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Bantuan',
      isi: [
        const Judul('Ada yang bisa dibantu?'),
        _daftar(_bantuan),
        const SizedBox(height: 20),
        Text('Ketentuan pemesanan', style: teks(17, tebal: FontWeight.w800)),
        const SizedBox(height: 10),
        _daftar(_ketentuan),
        const SizedBox(height: 16),
        Text('Sumber: ketentuan JaketBoat Dishub DKI (2026). Info resmi: (021) 3501349.',
            style: teks(12, warna: abu)),
        const SizedBox(height: 20),
        Text('Sumber foto', style: teks(17, tebal: FontWeight.w800)),
        const SizedBox(height: 8),
        for (final pulau in fotoPulau.keys)
          Text('$pulau. ${kreditFoto(pulau)}', style: teks(12, warna: abu, tinggi: 1.6)),
        Text(
            'Foto dipotong agar pas di layar. Lisensi foto Wikimedia: creativecommons.org/licenses/by-sa/3.0 dan /4.0',
            style: teks(12, warna: abu, tinggi: 1.6)),
      ],
    );
  }
}
