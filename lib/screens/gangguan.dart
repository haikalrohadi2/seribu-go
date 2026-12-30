import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../widgets.dart';
import 'antrean.dart';
import 'bayar.dart';
import 'jalur.dart';
import 'tiket.dart';

class BayarGagalScreen extends StatelessWidget {
  const BayarGagalScreen(this.pesanan, {super.key});

  final Pesanan pesanan;

  @override
  Widget build(BuildContext context) {
    final t = pesanan.pergi!;
    return Halaman(
      isi: [
        const Keadaan(Icons.timer_off_outlined, 'Waktu bayar habis',
            'Kursi Anda dilepas dan tiket belum terbit. Coba bayar lagi atau pilih jadwal lain.',
            warna: merah),
        Kartu(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Baris(t.jalur, '${t.tanggal}, ${t.jam}'),
              Baris('${pesanan.jumlahOrang} tiket', rupiah(pesanan.total - biayaAdmin)),
              Baris('Biaya admin', rupiah(biayaAdmin)),
              Baris('Total', rupiah(pesanan.total)),
            ],
          ),
        ),
      ],
      bawah: [
        TombolGaris(
          label: 'Pilih jadwal lain',
          onTap: () {
            final p = pesanan..pulang = null;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => JalurScreen(p)),
            );
          },
        ),
        const SizedBox(height: 10),
        TombolUtama(
          label: 'Coba bayar lagi',
          onTap: () {
            final p = pesanan;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => BayarScreen(p)),
            );
          },
        ),
      ],
    );
  }
}

class AntreanPenuhScreen extends StatelessWidget {
  const AntreanPenuhScreen(this.pesanan, {super.key});

  final Pesanan pesanan;

  @override
  Widget build(BuildContext context) {
    return Halaman(
      isi: const [
        Keadaan(Icons.groups_outlined, 'Antrean penuh',
            'Terlalu banyak pemesan saat ini. Coba lagi beberapa menit lagi.',
            warna: pelampung),
        Butir('Yang perlu Anda tahu', [
          'Data penumpang Anda tetap tersimpan',
          'Tiket dibuka untuk besok dan hari ini',
          'Coba lagi setelah 2 sampai 3 menit',
        ]),
      ],
      bawah: [
        TombolGaris(
          label: 'Kembali ke Beranda',
          onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
        const SizedBox(height: 10),
        TombolUtama(
          label: 'Coba lagi',
          onTap: () {
            final p = pesanan;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => AntreanScreen(p, demo: true)),
            );
          },
        ),
      ],
    );
  }
}

class TanpaInternetScreen extends StatelessWidget {
  const TanpaInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Halaman(
      isi: const [
        Keadaan(Icons.wifi_off, 'Tidak ada internet',
            'Cek Wi-Fi atau data seluler, lalu coba lagi.'),
        Butir('Yang tetap aman', [
          'Data penumpang tetap tersimpan',
          'E-tiket yang ada tetap bisa dibuka',
          'Pesan tiket baru butuh internet',
        ]),
      ],
      bawah: [
        TombolGaris(
          label: 'Lihat tiket saya',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const TiketScreen()),
          ),
        ),
        const SizedBox(height: 10),
        TombolUtama(
          label: 'Coba lagi',
          onTap: () async {
            final koneksi = await Connectivity().checkConnectivity();
            if (!context.mounted) return;
            if (!koneksi.contains(ConnectivityResult.none)) Navigator.pop(context);
          },
        ),
      ],
    );
  }
}
