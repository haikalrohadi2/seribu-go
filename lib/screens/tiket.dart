import 'package:flutter/material.dart';

import '../data.dart';
import '../jalankan.dart';
import '../theme.dart';
import '../toko.dart';
import '../widgets.dart';
import 'beranda.dart';
import 'etiket.dart';

/// Tiket Saya sebagai halaman tersendiri (dari Profil atau Batas tiket).
class TiketScreen extends StatelessWidget {
  const TiketScreen({super.key, this.riwayat = false});

  final bool riwayat;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(child: TiketTab(riwayat: riwayat)),
    );
  }
}

class TiketTab extends StatefulWidget {
  const TiketTab({super.key, this.riwayat = false});

  final bool riwayat;

  @override
  State<TiketTab> createState() => _TiketTabState();
}

class _TiketTabState extends State<TiketTab> {
  late bool _riwayat = widget.riwayat;

  Future<void> _buka(Widget w) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => w));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final daftar =
        toko.tiket.where((t) => (t.status != 'Aktif') == _riwayat).toList();
    return RefreshIndicator(
      onRefresh: () async {
        if (toko.masukAkun) await jalankan(context, toko.muatAkun);
        if (mounted) setState(() {});
      },
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          const Judul('Tiket saya'),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Aktif')),
              ButtonSegment(value: true, label: Text('Riwayat')),
            ],
            selected: {_riwayat},
            onSelectionChanged: (v) => setState(() => _riwayat = v.first),
          ),
          const SizedBox(height: 16),
          if (daftar.isEmpty)
            Keadaan(
              Icons.confirmation_number_outlined,
              _riwayat ? 'Belum ada riwayat' : 'Belum ada tiket aktif',
              _riwayat
                  ? 'Perjalanan yang sudah selesai muncul di sini.'
                  : 'Pesan kapal dari Beranda, tiketnya muncul di sini.',
            ),
          for (final t in daftar)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _riwayat ? _lama(t) : _aktif(t),
            ),
        ],
      ),
    );
  }

  Widget _aktif(Tiket t) {
    final p = t.perjalanan.first;
    return Kartu(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(p.jam, style: teks(30, tebal: FontWeight.w800, tinggi: 1.1)),
              ),
              Pil(t.perjalanan.length > 1 ? 'Pulang pergi' : 'Sekali jalan'),
            ],
          ),
          const SizedBox(height: 8),
          Text('${namaPendek(p.dari)} ke ${namaPendek(p.ke)}',
              style: teks(17, tebal: FontWeight.w800)),
          Text('${tanggalPanjang(p.waktu)}, ${p.jalur}, ${t.orang.length} penumpang',
              style: teks(13, warna: abu)),
          const SizedBox(height: 16),
          TombolUtama(
              label: 'Lihat e-tiket', onTap: () => _buka(EtiketScreen(t))),
        ],
      ),
    );
  }

  Widget _lama(Tiket t) {
    final p = t.perjalanan.first;
    final batal = t.status == 'Dibatalkan';
    return Kartu(
      onTap: () => _buka(RiwayatScreen(t)),
      child: ListTile(
        leading: Icon(batal ? Icons.cancel_outlined : Icons.task_alt,
            color: batal ? merah : tosca),
        title: Text(p.ke, style: teks(15, tebal: FontWeight.w800)),
        subtitle: Text('${tanggalPanjang(p.waktu)}, ${t.status}',
            style: teks(12, warna: abu)),
        trailing: const Icon(Icons.chevron_right, color: abu),
      ),
    );
  }
}

class RiwayatScreen extends StatelessWidget {
  const RiwayatScreen(this.tiket, {super.key});

  final Tiket tiket;

  @override
  Widget build(BuildContext context) {
    final p = tiket.perjalanan.first;
    final batal = tiket.status == 'Dibatalkan';
    return Halaman(
      judul: 'Rincian pesanan',
      isi: [
        Keadaan(
          batal ? Icons.cancel_outlined : Icons.task_alt,
          '${tiket.status}: ${namaPendek(p.ke)}',
          batal
              ? 'Pengembalian dana mengikuti ketentuan JaketBoat, estimasi 15 hari kerja.'
              : 'Simpan kode pesanan untuk keperluan bantuan.',
          warna: batal ? merah : tosca,
        ),
        Kartu(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: [
              Baris('Rute', '${p.dari} ke ${p.ke}'),
              Baris('Tanggal', '${tanggalPanjang(p.waktu)}, ${p.jalur}'),
              Baris('Berangkat', '${p.jam} WIB'),
              Baris('Penumpang', '${tiket.orang.length} penumpang'),
              Baris('Kode pesanan', tiket.kode),
              Baris('Total', rupiah(tiket.total)),
            ],
          ),
        ),
      ],
      bawah: [
        TombolUtama(
          label: 'Pesan lagi',
          onTap: () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (_) => const BerandaScreen()),
              (_) => false,
            );
          },
        ),
      ],
    );
  }
}
