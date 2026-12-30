import 'package:flutter/material.dart';

import '../jalankan.dart';
import '../theme.dart';
import '../toko.dart';
import '../widgets.dart';
import 'akun.dart';
import 'bantuan.dart';
import 'data_penumpang.dart';
import 'tiket.dart';

class ProfilTab extends StatefulWidget {
  const ProfilTab({super.key});

  @override
  State<ProfilTab> createState() => _ProfilTabState();
}

class _ProfilTabState extends State<ProfilTab> {
  Future<void> _buka(Widget w) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => w));
    if (mounted) setState(() {});
  }

  Future<void> _keluar() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Anda perlu masuk lagi untuk memesan tiket.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('Ya, keluar')),
        ],
      ),
    );
    if (ya != true) return;
    if (!mounted || !await jalankan(context, toko.keluar)) return;
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const MasukScreen()),
      (_) => false,
    );
  }

  Widget _menu(IconData ikon, String label, VoidCallback onTap, {Color warna = tinta}) =>
      ListTile(
        leading: Icon(ikon, color: warna == tinta ? laut : warna),
        title: Text(label, style: teks(15, tebal: FontWeight.w700, warna: warna)),
        trailing: const Icon(Icons.chevron_right, color: abu),
        onTap: onTap,
      );

  @override
  Widget build(BuildContext context) {
    final akun = toko.akun;
    final nama = akun?.nama ?? toko.penumpang.first.nama;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        Center(child: Inisial(nama, radius: 44)),
        const SizedBox(height: 12),
        Text(nama, textAlign: TextAlign.center, style: teks(20, tebal: FontWeight.w800)),
        Text(akun?.email ?? '', textAlign: TextAlign.center, style: teks(13, warna: abu)),
        if (akun != null)
          Center(
            child: TextButton(
              onPressed: () => _buka(const EditProfilScreen()),
              child: const Text('Edit profil'),
            ),
          ),
        const SizedBox(height: 16),
        Kartu(
          child: Column(
            children: [
              _menu(Icons.group_outlined, 'Data penumpang',
                  () => _buka(const DataPenumpangScreen())),
              const Divider(indent: 56),
              _menu(Icons.history, 'Riwayat pesanan',
                  () => _buka(const TiketScreen(riwayat: true))),
              const Divider(indent: 56),
              _menu(Icons.help_outline, 'Bantuan', () => _buka(const BantuanScreen())),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Kartu(child: _menu(Icons.logout, 'Keluar', _keluar, warna: merah)),
      ],
    );
  }
}

class EditProfilScreen extends StatefulWidget {
  const EditProfilScreen({super.key});

  @override
  State<EditProfilScreen> createState() => _EditProfilScreenState();
}

class _EditProfilScreenState extends State<EditProfilScreen> {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController(text: toko.akun!.nama);
  final _hp = TextEditingController(text: toko.akun!.hp);

  @override
  void dispose() {
    _nama.dispose();
    _hp.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (!_form.currentState!.validate()) return;
    final ok = await jalankan(
        context, () => toko.ubahProfil(_nama.text.trim(), _hp.text.trim()));
    if (ok && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Edit profil',
      isi: [
        Judul('Data akun', 'Email ${toko.akun!.email} tidak bisa diubah.'),
        Form(
          key: _form,
          child: Column(
            children: [
              Isian('Nama', _nama, cek: (v) => v!.trim().isEmpty ? 'Isi nama lengkap' : null),
              Isian('Nomor HP', _hp, jenis: TextInputType.phone, cek: cekHp),
            ],
          ),
        ),
      ],
      bawah: [TombolUtama(label: 'Simpan', onTap: _simpan)],
    );
  }
}
