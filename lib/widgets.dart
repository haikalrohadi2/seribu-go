import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';

import 'theme.dart';

/// Muncul pelan dari bawah; [urutan] membuat isi halaman tampil bergantian.
class Muncul extends StatelessWidget {
  const Muncul({super.key, required this.child, this.urutan = 0});

  final Widget child;
  final int urutan;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final tunda = min(urutan, 8) * 40;
    final lama = 300 + tunda;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: lama),
      curve: Interval(tunda / lama, 1, curve: Curves.easeOutCubic),
      child: child,
      builder: (_, v, anak) => Opacity(
        opacity: v,
        child: Transform.translate(offset: Offset(0, (1 - v) * 14), child: anak),
      ),
    );
  }
}

/// Mengecil sedikit saat disentuh.
class Tekan extends StatefulWidget {
  const Tekan({super.key, required this.child});

  final Widget child;

  @override
  State<Tekan> createState() => _TekanState();
}

class _TekanState extends State<Tekan> {
  bool _ditekan = false;

  void _ubah(bool v) {
    if (mounted) setState(() => _ditekan = v);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _ubah(true),
      onPointerUp: (_) => _ubah(false),
      onPointerCancel: (_) => _ubah(false),
      child: AnimatedScale(
        scale: _ditekan ? .97 : 1,
        duration: const Duration(milliseconds: 100),
        child: widget.child,
      ),
    );
  }
}

const bayangan = [BoxShadow(color: Color(0x14072F49), blurRadius: 24, offset: Offset(0, 8))];

/// Permukaan putih bersudut lembut.
class Kartu extends StatelessWidget {
  const Kartu({
    super.key,
    required this.child,
    this.padding = EdgeInsets.zero,
    this.onTap,
    this.bingkai,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? bingkai;

  @override
  Widget build(BuildContext context) {
    final kartu = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: bayangan,
      ),
      child: Material(
        color: putih,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: bingkai == null ? BorderSide.none : BorderSide(color: bingkai!, width: 2),
        ),
        child: InkWell(onTap: onTap, child: Padding(padding: padding, child: child)),
      ),
    );
    return onTap == null ? kartu : Tekan(child: kartu);
  }
}

/// Tombol utama. Berputar selama [onTap] bekerja.
class TombolUtama extends StatefulWidget {
  const TombolUtama({super.key, required this.label, required this.onTap});

  final String label;
  final FutureOr<void> Function() onTap;

  @override
  State<TombolUtama> createState() => _TombolUtamaState();
}

class _TombolUtamaState extends State<TombolUtama> {
  bool _sibuk = false;

  Future<void> _tekan() async {
    if (_sibuk) return;
    final kerja = widget.onTap();
    if (kerja is! Future) return;
    setState(() => _sibuk = true);
    try {
      await kerja;
    } finally {
      if (mounted) setState(() => _sibuk = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Saat halaman lain sedang terbuka di atasnya, tidak perlu berputar.
    final putar = _sibuk && (ModalRoute.of(context)?.isCurrent ?? true);
    return Tekan(
      child: SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: _tekan,
          child: putar
              ? const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: putih, semanticsLabel: 'Memproses'),
                )
              : Text(widget.label, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}

class TombolGaris extends StatelessWidget {
  const TombolGaris({super.key, required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(onPressed: onTap, child: Text(label)),
    );
  }
}

/// Kerangka halaman: bilah atas, isi yang bisa digulir, tombol menempel di bawah.
class Halaman extends StatelessWidget {
  const Halaman({
    super.key,
    required this.isi,
    this.judul,
    this.bawah = const [],
    this.gelap = false,
  });

  final String? judul;
  final List<Widget> isi, bawah;

  /// Latar biru laut tua, dipakai e-tiket, antrean, dan hasil bayar.
  final bool gelap;

  @override
  Widget build(BuildContext context) {
    final adaKembali = Navigator.canPop(context);
    return Scaffold(
      backgroundColor: gelap ? dalam : latar,
      appBar: judul == null && !adaKembali
          ? null
          : AppBar(
              backgroundColor: gelap ? dalam : latar,
              foregroundColor: gelap ? putih : tinta,
              titleTextStyle:
                  teks(18, tebal: FontWeight.w800, warna: gelap ? putih : tinta),
              title: judul == null ? null : Text(judul!),
            ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  for (final (i, anak) in isi.indexed) Muncul(urutan: i, child: anak),
                ],
              ),
            ),
            if (bawah.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: bawah,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Judul besar dengan penjelasan di bawahnya.
class Judul extends StatelessWidget {
  const Judul(this.judul, [this.sub, Key? key]) : super(key: key);

  final String judul;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul, style: teks(26, tebal: FontWeight.w800, tinggi: 1.25)),
          if (sub != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(sub!, style: teks(14, warna: abu, tinggi: 1.5)),
            ),
        ],
      ),
    );
  }
}

/// Keadaan khusus: ikon bulat, judul, penjelasan.
class Keadaan extends StatelessWidget {
  const Keadaan(this.ikon, this.judul, this.pesan, {super.key, this.warna = laut});

  final IconData ikon;
  final String judul, pesan;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: warna.withValues(alpha: .12),
            child: Icon(ikon, size: 40, color: warna),
          ),
          const SizedBox(height: 18),
          Text(judul, textAlign: TextAlign.center, style: teks(22, tebal: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(pesan,
              textAlign: TextAlign.center, style: teks(14, warna: abu, tinggi: 1.5)),
        ],
      ),
    );
  }
}

/// Kartu berisi butir bertanda centang.
class Butir extends StatelessWidget {
  const Butir(this.judul, this.isi, {super.key});

  final String judul;
  final List<String> isi;

  @override
  Widget build(BuildContext context) {
    return Kartu(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(judul, style: teks(15, tebal: FontWeight.w800)),
          for (final b in isi)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.check_circle, size: 18, color: tosca),
                  const SizedBox(width: 10),
                  Expanded(child: Text(b, style: teks(14, tinggi: 1.4))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Baris "label ........ nilai".
class Baris extends StatelessWidget {
  const Baris(this.label, this.nilai, {super.key});

  final String label, nilai;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: teks(13, warna: abu)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(nilai,
                textAlign: TextAlign.right, style: teks(14, tebal: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

/// Label kecil berlatar warna.
class Pil extends StatelessWidget {
  const Pil(this.label, {super.key, this.warna = laut});

  final String label;
  final Color warna;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warna.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label, style: teks(12, tebal: FontWeight.w700, warna: warna)),
    );
  }
}

/// Lingkaran berisi huruf pertama nama.
class Inisial extends StatelessWidget {
  const Inisial(this.nama, {super.key, this.radius = 22});

  final String nama;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: lautMuda,
      child: Text(nama.isEmpty ? '?' : nama[0].toUpperCase(),
          style: teks(radius * .8, tebal: FontWeight.w800, warna: laut)),
    );
  }
}

String namaPendek(String pulau) => pulau.replaceFirst('Pulau ', '').replaceFirst('Muara ', '');

/// Jalur kapal digambar seperti peta rute.
class PetaJalur extends StatelessWidget {
  const PetaJalur(this.singgah, {super.key, required this.dari, required this.ke});

  final List<String> singgah;
  final String dari, ke;

  @override
  Widget build(BuildContext context) {
    final a = namaPendek(dari), b = namaPendek(ke);
    return Semantics(
      label: 'Singgah di ${singgah.join(', ')}',
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, nama) in singgah.indexed)
            Expanded(child: _titik(i, namaPendek(nama), a, b)),
        ],
      ),
    );
  }

  Widget _titik(int i, String nama, String a, String b) {
    final penting = nama == a || nama == b;
    Widget sambung(bool ada) =>
        Expanded(child: Container(height: 2, color: ada ? const Color(0xFFB8D3E4) : null));
    return Column(
      children: [
        SizedBox(
          height: 14,
          child: Row(
            children: [
              sambung(i > 0),
              Container(
                width: penting ? 14 : 10,
                height: penting ? 14 : 10,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: nama == b ? pelampung : (nama == a ? laut : putih),
                  border: penting ? null : Border.all(color: laut, width: 2),
                ),
              ),
              sambung(i < singgah.length - 1),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(nama,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: teks(11,
                tebal: penting ? FontWeight.w800 : FontWeight.w500,
                warna: penting ? tinta : abu,
                tinggi: 1.2)),
      ],
    );
  }
}

/// Laut, matahari, pulau, dan kapal (gambar diam).
class Pemandangan extends StatelessWidget {
  const Pemandangan({super.key, this.tinggi = 160, this.radius = 20});

  final double tinggi, radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: tinggi,
        width: double.infinity,
        child: CustomPaint(painter: _Laut()),
      ),
    );
  }
}

class _Laut extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width;
    // Semua digambar dari bawah, supaya bagian atas bisa dipakai untuk tulisan.
    final air = s.height - min(52.0, s.height * .3);
    Paint cat(Color c) => Paint()..color = c;

    canvas.drawRect(Offset.zero & s, cat(dalam));
    canvas.drawCircle(Offset(w * .84, air - 74), 24, cat(const Color(0xFFF7B267)));
    void bukit(double kiri, double kanan, double tinggi, Color warna) => canvas.drawPath(
          Path()
            ..moveTo(w * kiri, air + 2)
            ..quadraticBezierTo(w * (kiri + kanan) / 2, air - tinggi * 2, w * kanan, air + 2)
            ..close(),
          cat(warna),
        );
    bukit(.36, .76, 30, const Color(0xFF14806F));
    bukit(.60, 1.08, 22, const Color(0xFF0F6658));
    canvas.drawRect(Rect.fromLTWH(0, air, w, s.height - air), cat(laut));

    final kapal = Offset(w * .22, air + 2);
    canvas.drawPath(
      Path()
        ..moveTo(kapal.dx - 24, kapal.dy - 6)
        ..lineTo(kapal.dx + 24, kapal.dy - 6)
        ..lineTo(kapal.dx + 15, kapal.dy + 6)
        ..lineTo(kapal.dx - 17, kapal.dy + 6)
        ..close(),
      cat(putih),
    );
    canvas.drawRect(Rect.fromLTWH(kapal.dx - 10, kapal.dy - 15, 18, 9), cat(pelampung));

    final riak = Paint()
      ..color = const Color(0xFF5BA3CB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final jalan = Path()..moveTo(-96, air + 16);
    for (var x = -96.0; x < w + 96; x += 48) {
      jalan.relativeQuadraticBezierTo(12, -6, 24, 0);
      jalan.relativeQuadraticBezierTo(12, 6, 24, 0);
    }
    canvas.drawPath(jalan, riak);
  }

  @override
  bool shouldRepaint(covariant _Laut old) => false;
}

/// Kolom isian berlabel.
class Isian extends StatelessWidget {
  const Isian(this.label, this.controller,
      {super.key, this.cek, this.rahasia = false, this.jenis, this.bantuan, this.ikon});

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String>? cek;
  final bool rahasia;
  final TextInputType? jenis;
  final String? bantuan;
  final IconData? ikon;

  @override
  Widget build(BuildContext context) {
    var tutup = rahasia;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: StatefulBuilder(
        builder: (context, ubah) => TextFormField(
          controller: controller,
          validator: cek,
          obscureText: tutup,
          keyboardType: jenis,
          textInputAction: rahasia ? TextInputAction.done : TextInputAction.next,
          decoration: InputDecoration(
            labelText: label,
            helperText: bantuan,
            helperMaxLines: 4,
            errorMaxLines: 2,
            prefixIcon: ikon == null ? null : Icon(ikon, color: abu),
            suffixIcon: rahasia
                ? IconButton(
                    tooltip: tutup ? 'Lihat kata sandi' : 'Sembunyikan kata sandi',
                    icon: Icon(tutup
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined),
                    onPressed: () => ubah(() => tutup = !tutup),
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
