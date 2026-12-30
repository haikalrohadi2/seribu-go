import 'package:flutter/material.dart';

import '../jalankan.dart';
import '../theme.dart';
import '../toko.dart';
import '../widgets.dart';

class DataPenumpangScreen extends StatefulWidget {
  const DataPenumpangScreen({super.key});

  @override
  State<DataPenumpangScreen> createState() => _DataPenumpangScreenState();
}

class _DataPenumpangScreenState extends State<DataPenumpangScreen> {
  Future<void> _form([int? index]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => FormPenumpangScreen(index: index)),
    );
    if (mounted) setState(() {});
  }

  Future<void> _hapus(int index) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text('Hapus ${toko.penumpang[index].nama}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Hapus')),
        ],
      ),
    );
    if (ya != true || !mounted) return;
    await jalankan(context, () => toko.hapus(index));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Data penumpang',
      isi: [
        const Judul('Penumpang tersimpan', 'Maksimal 2 orang, bayi dihitung.'),
        for (var i = 0; i < toko.penumpang.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Kartu(
              child: ListTile(
                contentPadding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
                leading: Inisial(toko.penumpang[i].nama),
                title: Text(toko.penumpang[i].nama, style: teks(16, tebal: FontWeight.w800)),
                subtitle: Text(toko.penumpang[i].label, style: teks(12, warna: abu)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Ubah',
                      onPressed: () => _form(i),
                      icon: const Icon(Icons.edit_outlined, color: laut),
                    ),
                    // Pemesan (urutan pertama) tidak bisa dihapus.
                    if (i > 0)
                      IconButton(
                        tooltip: 'Hapus',
                        onPressed: () => _hapus(i),
                        icon: const Icon(Icons.delete_outline, color: merah),
                      ),
                  ],
                ),
              ),
            ),
          ),
        Text('Identitas: KTP, KIA, KK, atau paspor. Bawa yang asli saat naik kapal.',
            style: teks(13, warna: abu, tinggi: 1.5)),
      ],
      bawah: [
        if (toko.penumpang.length < maksTiket)
          TombolUtama(label: 'Tambah penumpang', onTap: () => _form()),
      ],
    );
  }
}

class FormPenumpangScreen extends StatefulWidget {
  const FormPenumpangScreen({super.key, this.index});

  /// null berarti menambah penumpang baru.
  final int? index;

  @override
  State<FormPenumpangScreen> createState() => _FormPenumpangScreenState();
}

class _FormPenumpangScreenState extends State<FormPenumpangScreen> {
  final _form = GlobalKey<FormState>();
  final _nomor = TextEditingController();
  final _nama = TextEditingController();
  Penumpang? _lama;
  String _jenis = jenisIdentitas.first;

  @override
  void initState() {
    super.initState();
    final i = widget.index;
    if (i == null) return;
    _lama = toko.penumpang[i];
    _jenis = _lama!.jenis;
    _nama.text = _lama!.nama;
  }

  @override
  void dispose() {
    _nomor.dispose();
    _nama.dispose();
    super.dispose();
  }

  // Saat mengubah, nomor boleh dikosongkan kalau jenisnya tidak diganti.
  bool get _pakaiNomorLama => _nomor.text.trim().isEmpty &&
      _lama?.jenis == _jenis &&
      _lama!.identitas.isNotEmpty;

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    final identitas =
        _pakaiNomorLama ? _lama!.identitas : samarkan(_nomor.text.trim());
    final orang = Penumpang(_nama.text.trim(), _jenis, identitas);
    final ok = await jalankan(context, () => toko.simpanPenumpang(orang, widget.index));
    if (ok && mounted) Navigator.pop(context);
  }

  static const _jarak = SizedBox(height: 16);

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: widget.index == null ? 'Tambah penumpang' : 'Ubah penumpang',
      isi: [
        const Judul('Sesuai identitas asli', 'Bayi tetap dihitung satu tiket.'),
        Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              InputDecorator(
                decoration: const InputDecoration(labelText: 'Jenis identitas'),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _jenis,
                    isExpanded: true,
                    isDense: true,
                    items: [
                      for (final j in jenisIdentitas)
                        DropdownMenuItem(value: j, child: Text(j)),
                    ],
                    onChanged: (v) => setState(() => _jenis = v!),
                  ),
                ),
              ),
              _jarak,
              TextFormField(
                controller: _nomor,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Nomor identitas',
                  hintText: _lama?.jenis == _jenis && _lama!.identitas.isNotEmpty
                      ? 'Kosongkan jika tetap'
                      : null,
                ),
                keyboardType:
                    _jenis == 'Paspor' ? TextInputType.text : TextInputType.number,
                validator: (v) =>
                    _pakaiNomorLama ? null : cekNomor(_jenis, v!.trim()),
              ),
              _jarak,
              TextFormField(
                controller: _nama,
                decoration: const InputDecoration(labelText: 'Nama sesuai identitas'),
                textCapitalization: TextCapitalization.words,
                validator: (v) {
                  final nama = v!.trim();
                  if (nama.isEmpty) return 'Isi nama sesuai identitas';
                  final identitas = _pakaiNomorLama
                      ? _lama!.identitas
                      : cekNomor(_jenis, _nomor.text.trim()) == null
                          ? samarkan(_nomor.text.trim())
                          : null;
                  final sudahAda = toko.penumpang.indexed.any((o) =>
                      o.$1 != widget.index &&
                      o.$2.nama.toLowerCase() == nama.toLowerCase() &&
                      o.$2.jenis == _jenis &&
                      o.$2.identitas == identitas);
                  return sudahAda ? 'Penumpang ini sudah ada' : null;
                },
              ),
              const SizedBox(height: 10),
              Text('Nomor identitas ditampilkan tersamar setelah disimpan.',
                  style: teks(12, warna: abu)),
            ],
          ),
        ),
      ],
      bawah: [TombolUtama(label: 'Simpan penumpang', onTap: _simpan)],
    );
  }
}
