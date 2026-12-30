import 'package:flutter/material.dart';

import '../jalankan.dart';
import '../toko.dart';
import '../widgets.dart';
import 'mulai.dart';

String? cekEmail(String? v) =>
    RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v!.trim())
        ? null
        : 'Isi email yang benar';

String? cekHp(String? v) => RegExp(r'^\d{10,13}$').hasMatch(v!.trim())
    ? null
    : 'Isi nomor HP (10 sampai 13 digit)';

String? _cekSandi(String? v) =>
    v!.length >= 8 ? null : 'Kata sandi minimal 8 karakter';

void _keBeranda(BuildContext context) => Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => halamanUtama()),
      (_) => false,
    );

class MasukScreen extends StatefulWidget {
  const MasukScreen({super.key});

  @override
  State<MasukScreen> createState() => _MasukScreenState();
}

class _MasukScreenState extends State<MasukScreen> {
  final _form = GlobalKey<FormState>();
  final _id = TextEditingController();
  final _sandi = TextEditingController();
  bool _sibuk = false;

  @override
  void dispose() {
    _id.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (_sibuk || !_form.currentState!.validate()) return;
    _sibuk = true;
    final ok = await jalankan(context, () => toko.masuk(_id.text.trim(), _sandi.text));
    _sibuk = false;
    if (ok && mounted) _keBeranda(context);
  }

  void _buka(Widget w) =>
      Navigator.push(context, MaterialPageRoute(builder: (_) => w));

  @override
  Widget build(BuildContext context) {
    return Halaman(
      isi: [
        const Pemandangan(tinggi: 170),
        const SizedBox(height: 24),
        const Judul('Masuk ke SeribuGo', 'Pesan kapal ke Kepulauan Seribu dari HP.'),
        Form(
          key: _form,
          child: Column(
            children: [
              Isian('Email', _id,
                  ikon: Icons.mail_outline,
                  jenis: TextInputType.emailAddress,
                  cek: cekEmail),
              Isian('Kata sandi', _sandi,
                  ikon: Icons.lock_outline,
                  rahasia: true,
                  cek: (v) => v!.isEmpty ? 'Isi kata sandi' : null),
            ],
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => _buka(const LupaSandiScreen()),
            child: const Text('Lupa kata sandi?'),
          ),
        ),
      ],
      bawah: [
        TombolUtama(label: 'Masuk', onTap: _masuk),
        TextButton(
          onPressed: () => _buka(const DaftarScreen()),
          child: const Text('Belum punya akun? Daftar'),
        ),
      ],
    );
  }
}

class DaftarScreen extends StatefulWidget {
  const DaftarScreen({super.key});

  @override
  State<DaftarScreen> createState() => _DaftarScreenState();
}

class _DaftarScreenState extends State<DaftarScreen> {
  final _form = GlobalKey<FormState>();
  final _c = List.generate(4, (_) => TextEditingController());
  bool _sibuk = false;

  @override
  void dispose() {
    for (final c in _c) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _daftar() async {
    if (_sibuk || !_form.currentState!.validate()) return;
    _sibuk = true;
    final ok = await jalankan(context,
        () => toko.daftar(_c[0].text.trim(), _c[1].text.trim(), _c[2].text.trim(), _c[3].text));
    _sibuk = false;
    if (ok && mounted) _keBeranda(context);
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      isi: [
        const Judul('Buat akun', 'Sekali daftar, siap sebelum tiket dibuka.'),
        Form(
          key: _form,
          child: Column(
            children: [
              Isian('Nama lengkap', _c[0],
                  ikon: Icons.person_outline,
                  cek: (v) => v!.trim().isEmpty ? 'Isi nama lengkap' : null),
              Isian('Email untuk e-tiket', _c[1],
                  ikon: Icons.mail_outline,
                  jenis: TextInputType.emailAddress,
                  cek: cekEmail),
              Isian('Nomor HP', _c[2],
                  ikon: Icons.phone_outlined, jenis: TextInputType.phone, cek: cekHp),
              Isian('Kata sandi', _c[3],
                  ikon: Icons.lock_outline,
                  rahasia: true,
                  bantuan: 'Minimal 8 karakter',
                  cek: _cekSandi),
            ],
          ),
        ),
      ],
      bawah: [
        TombolUtama(label: 'Daftar', onTap: _daftar),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Sudah punya akun? Masuk'),
        ),
      ],
    );
  }
}

class LupaSandiScreen extends StatefulWidget {
  const LupaSandiScreen({super.key});

  @override
  State<LupaSandiScreen> createState() => _LupaSandiScreenState();
}

class _LupaSandiScreenState extends State<LupaSandiScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      isi: [
        const Judul('Lupa kata sandi?',
            'Masukkan email akun Anda. Kami kirim tautan untuk mengatur ulang kata sandi.'),
        Form(
          key: _form,
          child: Isian('Email', _email,
              ikon: Icons.mail_outline,
              jenis: TextInputType.emailAddress,
              bantuan: 'Gunakan email yang dipakai saat mendaftar.',
              cek: cekEmail),
        ),
      ],
      bawah: [
        TombolUtama(
          label: 'Kirim tautan',
          onTap: () async {
            if (!_form.currentState!.validate()) return;
            final email = _email.text.trim();
            if (!await jalankan(context, () => toko.kirimReset(email))) return;
            if (!context.mounted) return;
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => CekEmailScreen(email)),
            );
          },
        ),
      ],
    );
  }
}

class CekEmailScreen extends StatelessWidget {
  const CekEmailScreen(this.email, {super.key});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Halaman(
      isi: [
        Keadaan(Icons.mark_email_read_outlined, 'Cek email Anda',
            'Kalau $email terdaftar, tautan untuk membuat kata sandi baru sudah dikirim. Cek juga folder spam.'),
      ],
      bawah: [
        TombolGaris(
          label: 'Kirim ulang tautan',
          onTap: () async {
            final ok = await jalankan(context, () => toko.kirimReset(email));
            if (!ok || !context.mounted) return;
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Tautan dikirim ulang')));
          },
        ),
        const SizedBox(height: 10),
        TombolUtama(
          label: 'Kembali ke Masuk',
          onTap: () => Navigator.popUntil(context, (r) => r.isFirst),
        ),
      ],
    );
  }
}
