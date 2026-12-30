import 'package:flutter/material.dart';

import '../data.dart';
import '../jalankan.dart';
import '../theme.dart';
import '../toko.dart';
import '../widgets.dart';
import 'akun.dart';

/// Halaman admin: ringkasan, jadwal (CRUD), dan pesanan.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _tab = 0;
  bool _memuat = true, _besok = false;
  List<Pesan> _pesanan = [];
  String _cari = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _muat());
  }

  Future<void> _muat() async {
    await jalankan(context, () async {
      await toko.siapkanJadwal();
      _pesanan = await toko.semuaPesanan();
    });
    if (mounted) setState(() => _memuat = false);
  }

  /// Menjalankan perubahan lalu memuat ulang.
  Future<void> _ubah(Future<void> Function() kerja) async {
    if (await jalankan(context, kerja)) await _muat();
  }

  Future<bool> _yakin(String judul, String pesan, String aksi) async =>
      await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(judul),
          content: Text(pesan),
          actions: [
            TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Kembali')),
            TextButton(onPressed: () => Navigator.pop(c, true), child: Text(aksi)),
          ],
        ),
      ) ??
      false;

  Future<void> _keluar() async {
    if (!await _yakin('Keluar dari admin?', 'Anda perlu masuk lagi.', 'Keluar')) return;
    if (!mounted || !await jalankan(context, toko.keluar) || !mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MasukScreen()),
      (_) => false,
    );
  }

  Future<void> _form([Jalur? jalur]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormJalurScreen(jalur)),
    );
    if (mounted) await _muat();
  }

  @override
  Widget build(BuildContext context) {
    const judul = ['Ringkasan', 'Jadwal', 'Pesanan'];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: dalam,
        foregroundColor: putih,
        titleTextStyle: teks(20, tebal: FontWeight.w800, warna: putih),
        title: Text('Admin: ${judul[_tab]}'),
        actions: [
          IconButton(tooltip: 'Keluar', onPressed: _keluar, icon: const Icon(Icons.logout)),
        ],
      ),
      floatingActionButton: _tab == 1 && !_memuat
          ? FloatingActionButton.extended(
              backgroundColor: pelampung,
              foregroundColor: putih,
              onPressed: _form,
              icon: const Icon(Icons.add),
              label: const Text('Tambah jalur'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.insights_outlined), label: 'Ringkasan'),
          NavigationDestination(icon: Icon(Icons.schedule), label: 'Jadwal'),
          NavigationDestination(
              icon: Icon(Icons.confirmation_number_outlined), label: 'Pesanan'),
        ],
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator(semanticsLabel: 'Memuat'))
          : RefreshIndicator(
              onRefresh: _muat,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
                children: switch (_tab) { 0 => _ringkasan(), 1 => _jadwal(), _ => _daftar() },
              ),
            ),
    );
  }

  List<Widget> _ringkasan() {
    final kini = DateTime.now();
    bool hariIni(DateTime t) => t.year == kini.year && t.month == kini.month && t.day == kini.day;
    final tiket = _pesanan.map((p) => p.tiket);
    // Kode tiket berisi waktu pembelian (detik).
    final dibeli = tiket.where((t) {
      final detik = int.tryParse(t.kode.replaceFirst('SBG-', ''));
      return detik != null && hariIni(DateTime.fromMillisecondsSinceEpoch(detik * 1000));
    });
    final sah = dibeli.where((t) => t.akhir != 'Dibatalkan');
    final berangkat = tiket.where((t) => t.perjalanan.any((p) => hariIni(p.waktu)));
    final hari = DateTime(kini.year, kini.month, kini.day + (_besok ? 1 : 0));

    Widget angka(String label, String nilai) => Expanded(
          child: Kartu(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: teks(12, warna: abu)),
                const SizedBox(height: 4),
                FittedBox(child: Text(nilai, style: teks(22, tebal: FontWeight.w800))),
              ],
            ),
          ),
        );

    return [
      Row(children: [
        angka('Tiket terjual hari ini', '${sah.fold(0, (n, t) => n + t.orang.length)}'),
        const SizedBox(width: 12),
        angka('Pemasukan (simulasi)', rupiah(sah.fold(0, (n, t) => n + t.total))),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        angka('Sudah naik hari ini',
            '${berangkat.where((t) => t.naik).fold(0, (n, t) => n + t.orang.length)}'),
        const SizedBox(width: 12),
        angka('Pesanan batal hari ini',
            '${berangkat.where((t) => t.akhir == 'Dibatalkan').length}'),
      ]),
      const SizedBox(height: 16),
      Kartu(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Kursi terisi', style: teks(16, tebal: FontWeight.w800)),
            const SizedBox(height: 10),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: false, label: Text('Hari ini')),
                ButtonSegment(value: true, label: Text('Besok')),
              ],
              selected: {_besok},
              onSelectionChanged: (v) => setState(() => _besok = v.first),
            ),
            for (final j in toko.jalur) ...[
              const SizedBox(height: 16),
              Baris('${j.nama}, ${j.jam}',
                  '${kursiTerisi(tiket, j.nama, hari)} dari ${j.kursi} kursi'),
              LinearProgressIndicator(
                value: j.kursi == 0 ? 0 : kursiTerisi(tiket, j.nama, hari) / j.kursi,
                minHeight: 8,
                color: tosca,
                backgroundColor: garis,
                borderRadius: BorderRadius.circular(4),
              ),
            ],
          ],
        ),
      ),
    ];
  }

  List<Widget> _jadwal() => [
        for (final j in toko.jalur)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Kartu(
              onTap: () => _form(j),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text('${j.nama}, ${j.jam}',
                            style: teks(17, tebal: FontWeight.w800)),
                      ),
                      Pil(j.aktif ? 'Aktif' : 'Nonaktif', warna: j.aktif ? tosca : pelampung),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(j.rute.map(namaPendek).join(', '), style: teks(13, warna: abu)),
                  const SizedBox(height: 6),
                  Text('${j.kursi} kursi, ${rupiah(j.harga)}, pulang ${j.jamPulang}',
                      style: teks(13)),
                ],
              ),
            ),
          ),
      ];

  List<Widget> _daftar() {
    final kunci = _cari.trim().toLowerCase();
    final hasil = _pesanan.where((p) =>
        p.tiket.kode.toLowerCase().contains(kunci) ||
        p.tiket.orang.any((o) => o.nama.toLowerCase().contains(kunci)));
    return [
      TextFormField(
        initialValue: _cari,
        decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search), labelText: 'Cari kode tiket atau nama'),
        onChanged: (v) => setState(() => _cari = v),
      ),
      const SizedBox(height: 14),
      if (hasil.isEmpty)
        const Keadaan(Icons.confirmation_number_outlined, 'Tidak ada pesanan',
            'Pesanan penumpang muncul di sini.'),
      for (final p in hasil)
        Padding(
          key: ValueKey(p.ref.path),
          padding: const EdgeInsets.only(bottom: 12),
          child: _kartuPesanan(p),
        ),
    ];
  }

  // shortcut: tiket pulang pergi ditandai naik sekali untuk dua perjalanan.
  Widget _kartuPesanan(Pesan p) {
    final t = p.tiket;
    final batal = t.akhir == 'Dibatalkan';
    return Kartu(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(t.orang.map((o) => o.nama).join(', '),
                    style: teks(16, tebal: FontWeight.w800)),
              ),
              if (batal) const Pil('Dibatalkan', warna: merah),
              if (!batal && t.naik) const Pil('Sudah naik', warna: tosca),
            ],
          ),
          Text(t.kode, style: teks(12, warna: abu)),
          const SizedBox(height: 6),
          for (final j in t.perjalanan)
            Text(
                '${j.jalur}: ${namaPendek(j.dari)} ke ${namaPendek(j.ke)}, ${tanggalPanjang(j.waktu)}, ${j.jam}',
                style: teks(13, warna: abu, tinggi: 1.5)),
          if (!batal && !t.naik && t.status == 'Aktif') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TombolGaris(
                    label: 'Tandai naik',
                    onTap: () => _ubah(() => toko.tandaiNaik(p)),
                  ),
                ),
                const SizedBox(width: 10),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: merah),
                  onPressed: () async {
                    if (await _yakin('Batalkan pesanan?',
                        '${t.kode} dibatalkan dan kursinya dikembalikan.', 'Batalkan')) {
                      await _ubah(() => toko.batalkan(p));
                    }
                  },
                  child: const Text('Batalkan'),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Tambah atau ubah satu jalur.
class FormJalurScreen extends StatefulWidget {
  const FormJalurScreen(this.jalur, {super.key});

  /// null berarti jalur baru.
  final Jalur? jalur;

  @override
  State<FormJalurScreen> createState() => _FormJalurScreenState();
}

class _FormJalurScreenState extends State<FormJalurScreen> {
  final _form = GlobalKey<FormState>();
  late final Jalur? _lama = widget.jalur;
  late final _nama = TextEditingController(text: _lama?.nama);
  late final _jam = TextEditingController(text: _lama?.jam);
  late final _pulang = TextEditingController(text: _lama?.jamPulang ?? '11.00');
  late final _kursi = TextEditingController(text: _lama?.kursi.toString());
  late final _harga = TextEditingController(text: '${_lama?.harga ?? hargaTiket}');
  late final _rute = TextEditingController(text: _lama?.rute.skip(1).map(namaPendek).join(', '));
  late bool _aktif = _lama?.aktif ?? true;

  @override
  void dispose() {
    for (final c in [_nama, _jam, _pulang, _kursi, _harga, _rute]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    final jalur = Jalur(
      _lama?.nama ?? _nama.text.trim(),
      _jam.text.trim(),
      int.parse(_kursi.text.trim()),
      bacaRute(_rute.text)!,
      jamPulang: _pulang.text.trim(),
      harga: int.parse(_harga.text.trim()),
      aktif: _aktif,
    );
    final ok = await jalankan(context, () => toko.simpanJalur(jalur));
    if (ok && mounted) Navigator.pop(context);
  }

  Future<void> _hapus() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Hapus ${_lama!.nama}?'),
        content: const Text(
            'Tiket yang sudah dibeli tetap ada. Untuk cuaca buruk, cukup nonaktifkan.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ya != true || !mounted) return;
    final ok = await jalankan(context, () => toko.hapusJalur(_lama!.nama));
    if (ok && mounted) Navigator.pop(context);
  }

  String? _cekNama(String? v) {
    final nama = v!.trim();
    if (nama.isEmpty || nama.contains('/') || nama.contains('_')) {
      return 'Isi nama jalur, tanpa garis miring atau garis bawah';
    }
    return toko.jalur.any((j) => j.nama.toLowerCase() == nama.toLowerCase())
        ? 'Nama ini sudah dipakai'
        : null;
  }

  String? _cekAngka(String? v, int min, int maks) {
    final n = int.tryParse(v!.trim());
    return n != null && n >= min && n <= maks ? null : 'Isi angka $min sampai $maks';
  }

  @override
  Widget build(BuildContext context) {
    final jam = (String? v) => cekJam(v!.trim()) ? null : 'Tulis seperti 08.20';
    return Halaman(
      judul: _lama == null ? 'Tambah jalur' : 'Ubah ${_lama!.nama}',
      isi: [
        Form(
          key: _form,
          child: Column(
            children: [
              Kartu(
                child: SwitchListTile(
                  title: Text('Jalur aktif', style: teks(14, tebal: FontWeight.w700)),
                  subtitle: Text('Matikan saat cuaca buruk', style: teks(12, warna: abu)),
                  value: _aktif,
                  onChanged: (v) => setState(() => _aktif = v),
                ),
              ),
              if (_lama == null) Isian('Nama jalur', _nama, cek: _cekNama),
              Isian('Jam berangkat', _jam, cek: jam),
              Isian('Jam pulang', _pulang, cek: jam),
              Isian('Jumlah kursi', _kursi,
                  jenis: TextInputType.number, cek: (v) => _cekAngka(v, 1, 500)),
              Isian('Harga tiket (Rp)', _harga,
                  jenis: TextInputType.number, cek: (v) => _cekAngka(v, 1000, 1000000)),
              Isian('Pulau singgahan, urut dari Angke', _rute,
                  bantuan: 'Pisahkan dengan koma: ${daftarPulau.join(', ')}',
                  cek: (v) => bacaRute(v!) == null
                      ? 'Pakai nama pulau dari daftar, tanpa ada yang dobel'
                      : null),
            ],
          ),
        ),
      ],
      bawah: [
        TombolUtama(label: 'Simpan', onTap: _simpan),
        // Jalur terakhir tidak bisa dihapus, supaya jadwal awal tidak muncul lagi.
        if (_lama != null && toko.jalur.length > 1)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: merah),
            onPressed: _hapus,
            child: const Text('Hapus jalur'),
          ),
      ],
    );
  }
}
