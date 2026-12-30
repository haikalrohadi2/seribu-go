import 'dart:math';

import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../toko.dart';
import '../widgets.dart';
import 'penumpang.dart';

class JalurScreen extends StatelessWidget {
  const JalurScreen(this.pesanan, {super.key, this.tahapPulang = false});

  final Pesanan pesanan;
  final bool tahapPulang;

  void _pilih(BuildContext context, Trip trip, int sisa) {
    pesanan.sisaKursi = tahapPulang ? min(pesanan.sisaKursi, sisa) : sisa;
    if (tahapPulang) {
      pesanan.pulang = trip;
    } else {
      pesanan.pergi = trip;
    }
    final lanjutPulang = pesanan.pulangPergi && !tahapPulang;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => lanjutPulang
            ? JalurScreen(pesanan, tahapPulang: true)
            : PenumpangScreen(pesanan),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dari = tahapPulang ? pesanan.ke : pesanan.dari;
    final ke = tahapPulang ? pesanan.dari : pesanan.ke;
    final tanggal = tahapPulang ? pesanan.tanggalPulang : pesanan.tanggalPergi;
    final hari = tahapPulang ? pesanan.hariPulang : pesanan.hariPergi;
    final semua = cariTrip(dari, ke, tanggal);
    final daftar = semua
        .where((t) => masihBisaDipesan(waktuBerangkat(hari, t.jam)))
        .toList();

    return Halaman(
      judul: tahapPulang ? 'Kapal pulang' : 'Pilih jadwal',
      isi: [
        Judul('${namaPendek(dari)} ke ${namaPendek(ke)}', tanggal),
        if (daftar.isEmpty) ...[
          Keadaan(
            Icons.directions_boat_outlined,
            semua.isEmpty ? 'Belum ada kapal langsung' : 'Pemesanan hari ini sudah ditutup',
            semua.isEmpty ? 'Jadwal kapal mengikuti Dishub.' : 'Pilih tiket besok.',
          ),
          TombolUtama(
            label: 'Ganti tujuan',
            onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
          ),
        ],
        for (final t in daftar)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: FutureBuilder<int>(
              future: toko.kursiTerpesan(t.jalur, waktuBerangkat(hari, t.jam)),
              builder: (context, s) =>
                  // Kalau gagal dimuat tetap bisa dipilih; kursi dicek lagi saat bayar.
                  _kartuJalur(context, t,
                      s.hasData ? t.sisa - s.data! : (s.hasError ? t.sisa : null)),
            ),
          ),
        if (daftar.isNotEmpty)
          Text('Tiba di dermaga paling lambat 30 menit sebelum berangkat.',
              textAlign: TextAlign.center, style: teks(12, warna: abu)),
      ],
    );
  }

  /// [sisa] null selama jumlah kursi belum diketahui.
  Widget _kartuJalur(BuildContext context, Trip t, int? sisa) {
    final habis = sisa != null && sisa <= 0;
    return Opacity(
      opacity: habis ? .55 : 1,
      child: Kartu(
        onTap: sisa == null || habis ? null : () => _pilih(context, t, sisa),
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.jam, style: teks(30, tebal: FontWeight.w800, tinggi: 1.1)),
                      Text(t.jalur, style: teks(13, warna: abu)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(rupiah(t.harga), style: teks(16, tebal: FontWeight.w800)),
                    const SizedBox(height: 6),
                    Pil(sisa == null ? 'Memuat kursi' : (habis ? 'Habis' : 'Sisa $sisa kursi'),
                        warna: sisa == null ? abu : (sisa <= 5 ? pelampung : tosca)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            PetaJalur(t.rute.split(' - '), dari: t.dari, ke: t.ke),
          ],
        ),
      ),
    );
  }
}
