import 'package:flutter/material.dart';

import '../jalankan.dart';
import '../theme.dart';
import '../toko.dart';
import '../widgets.dart';
import 'tiket.dart';

class BatasScreen extends StatelessWidget {
  const BatasScreen({super.key});

  Future<void> _akhiri(BuildContext context, String status) async {
    final ok = await jalankan(context, () => toko.akhiriSemua(status));
    if (ok && context.mounted) Navigator.popUntil(context, (r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      isi: [
        // Khusus demo: ketuk = tiket dianggap selesai, tekan lama = dibatalkan.
        GestureDetector(
          onTap: () => _akhiri(context, 'Selesai'),
          onLongPress: () => _akhiri(context, 'Dibatalkan'),
          child: const Keadaan(Icons.confirmation_number_outlined, 'Batas tiket tercapai',
              'Satu HP maksimal 2 tiket, dan keduanya sudah terpakai.',
              warna: pelampung),
        ),
        const Butir('Yang bisa Anda lakukan', [
          'Lihat tiket aktif di tab Tiket',
          'Pesan lagi setelah perjalanan selesai',
          'Batas ini berlaku per perangkat',
        ]),
      ],
      bawah: [
        TombolGaris(
          label: 'Kembali ke beranda',
          onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
        const SizedBox(height: 10),
        TombolUtama(
          label: 'Lihat tiket saya',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const TiketScreen()),
            );
          },
        ),
      ],
    );
  }
}
