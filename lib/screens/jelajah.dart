import 'package:flutter/material.dart';

import '../data.dart';
import '../foto.dart';
import '../theme.dart';
import '../widgets.dart';

typedef Pulau = ({String nama, String singkat, String tentang, List<String> wisata, Offset posisi});

/// posisi = letak titik di peta (0 sampai 1).
const pulau = <Pulau>[
  (
    nama: 'Pulau Pramuka',
    singkat: 'Penyu sisik, mangrove',
    tentang:
        'Pusat pemerintahan Kepulauan Seribu dengan penangkaran penyu sisik dan hutan mangrove.',
    wisata: ['Penangkaran penyu sisik', 'Hutan mangrove', 'Snorkeling di sekitar pulau'],
    posisi: Offset(.77, .30),
  ),
  (
    nama: 'Pulau Harapan',
    singkat: 'Pantai dan snorkeling',
    tentang: 'Pulau berpenghuni dengan pantai dan perairan jernih untuk bersantai.',
    wisata: ['Pantai dan dermaga pulau', 'Snorkeling', 'Kuliner ikan bakar'],
    posisi: Offset(.90, .12),
  ),
  (
    nama: 'Pulau Pari',
    singkat: 'Pantai Perawan, Bukit Matahari',
    tentang: 'Dikenal dengan pantai berpasir putih dan bukit untuk melihat matahari.',
    wisata: ['Pantai Perawan', 'Bukit Matahari', 'Snorkeling dan sewa sepeda'],
    posisi: Offset(.43, .58),
  ),
  (
    nama: 'Pulau Tidung',
    singkat: 'Jembatan Cinta, sepeda',
    tentang: 'Terkenal dengan jembatan penghubung dua pulau dan aktivitas bersepeda.',
    wisata: ['Jembatan Cinta', 'Snorkeling', 'Sewa sepeda keliling pulau'],
    posisi: Offset(.11, .46),
  ),
  (
    nama: 'Pulau Panggang',
    singkat: 'Kampung nelayan, kuliner',
    tentang: 'Pulau padat penduduk dekat Pramuka, cocok digabung dalam satu kunjungan.',
    wisata: ['Kampung nelayan', 'Kuliner ikan laut', 'Dermaga lokal'],
    posisi: Offset(.60, .46),
  ),
  (
    nama: 'Pulau Untung Jawa',
    singkat: 'Pantai dan mangrove',
    tentang: 'Pulau terdekat dari daratan dengan pantai dan hutan mangrove.',
    wisata: ['Pantai dan mangrove', 'Pulau bersejarah sekitar (Onrust, Cipir)', 'Cocok untuk wisata singkat'],
    posisi: Offset(.23, .70),
  ),
];

class JelajahTab extends StatelessWidget {
  const JelajahTab({super.key, required this.onPesan});

  final ValueChanged<String> onPesan;

  void _buka(BuildContext context, Pulau p) => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailPulauScreen(p, onPesan: onPesan)),
      );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        const Judul('Jelajahi pulau', 'Ketuk pulau untuk melihat wisata dan jalurnya.'),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: SizedBox(
            height: 240,
            child: CustomPaint(size: Size.infinite, painter: _Peta()),
          ),
        ),
        const SizedBox(height: 16),
        for (final (i, p) in pulau.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Muncul(
              urutan: i,
              child: Kartu(
                onTap: () => _buka(context, p),
                child: FotoJudul(p.nama, judul: p.nama, sub: p.singkat, tinggi: 150),
              ),
            ),
          ),
      ],
    );
  }
}

/// Peta sederhana (bukan skala): pantai Jakarta, pulau, dan jalur kapal yang melengkung.
class _Peta extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    Paint cat(Color c) => Paint()..color = c;
    Offset di(Offset o) => Offset(o.dx * s.width, o.dy * s.height);
    Offset letak(String nama) =>
        di(pulau.firstWhere((p) => p.nama == 'Pulau $nama').posisi);
    final angke = di(const Offset(.07, .83));

    canvas.drawRect(Offset.zero & s, cat(dalam));

    // Ombak kecil.
    final ombak = Paint()
      ..color = const Color(0x405BA3CB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final o in const [
      Offset(.28, .18), Offset(.50, .28), Offset(.40, .84), Offset(.70, .68),
      Offset(.86, .52), Offset(.10, .22), Offset(.62, .12), Offset(.84, .86),
    ]) {
      final a = di(o);
      canvas.drawPath(
          Path()
            ..moveTo(a.dx, a.dy)
            ..relativeQuadraticBezierTo(5, -5, 10, 0)
            ..relativeQuadraticBezierTo(5, 5, 10, 0),
          ombak);
    }

    // Pantai Jakarta.
    canvas.drawPath(
        Path()
          ..moveTo(0, s.height * .78)
          ..quadraticBezierTo(s.width * .10, s.height * .76, s.width * .18, s.height * .88)
          ..quadraticBezierTo(s.width * .34, s.height * .99, s.width * .52, s.height * .93)
          ..quadraticBezierTo(s.width * .72, s.height * .87, s.width, s.height * .98)
          ..lineTo(s.width, s.height)
          ..lineTo(0, s.height)
          ..close(),
        cat(const Color(0xFF1B5270)));

    // Jalur kapal putus-putus; [lengkung] positif melengkung ke satu sisi.
    final garisJalur = Paint()
      ..color = const Color(0xFF8CCBE8)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;
    void jalur(Offset a, Offset b, double lengkung) {
      final arah = b - a;
      final kendali = (a + b) / 2 + Offset(-arah.dy, arah.dx) * lengkung;
      final path = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(kendali.dx, kendali.dy, b.dx, b.dy);
      for (final m in path.computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 9) {
          canvas.drawPath(m.extractPath(d, d + 4), garisJalur);
        }
      }
    }

    jalur(angke, letak('Untung Jawa'), -.25);
    jalur(letak('Untung Jawa'), letak('Tidung'), -.30);
    jalur(letak('Untung Jawa'), letak('Pari'), .28);
    jalur(letak('Pari'), letak('Panggang'), -.28);
    jalur(letak('Panggang'), letak('Pramuka'), .28);
    jalur(letak('Pramuka'), letak('Harapan'), -.25);

    void nama(Offset o, String teksnya) {
      final t = TextPainter(
        text: TextSpan(text: teksnya, style: teks(11, tebal: FontWeight.w700, warna: putih)),
        textDirection: TextDirection.ltr,
      )..layout();
      final x = (o.dx - t.width / 2).clamp(6.0, s.width - t.width - 6);
      t.paint(canvas, Offset(x, o.dy + 10));
    }

    // Tiap pulau: pasir dengan pepohonan di atasnya.
    for (final p in pulau) {
      final o = di(p.posisi);
      canvas.drawOval(
          Rect.fromCenter(center: o, width: 28, height: 15), cat(const Color(0xFFF2D9A6)));
      canvas.drawCircle(o + const Offset(-4, -3), 6, cat(const Color(0xFF1F9C82)));
      canvas.drawCircle(o + const Offset(5, -1), 5, cat(const Color(0xFF14806F)));
      nama(o, p.nama.replaceFirst('Pulau ', ''));
    }
    canvas.drawCircle(angke, 8, cat(const Color(0xFFF7B267)));
    canvas.drawCircle(angke, 3, cat(dalam));
    nama(angke, 'Muara Angke');
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DetailPulauScreen extends StatelessWidget {
  const DetailPulauScreen(this.p, {super.key, required this.onPesan});

  final Pulau p;
  final ValueChanged<String> onPesan;

  @override
  Widget build(BuildContext context) {
    final trips = cariTrip('Muara Angke', p.nama, '');
    final jadwal =
        trips.map((t) => '${t.jam} (${t.jalur}, ${rupiah(t.harga)})').join(', ');
    return Halaman(
      judul: p.nama,
      isi: [
        Foto(p.nama, tinggi: 220),
        if (fotoPulau.containsKey(p.nama))
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(kreditFoto(p.nama), style: teks(11, warna: abu)),
          ),
        const SizedBox(height: 18),
        Judul(p.nama, p.tentang),
        for (final w in p.wisata)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Kartu(
              child: ListTile(
                leading: const Icon(Icons.place_outlined, color: pelampung),
                title: Text(w, style: teks(14, tebal: FontWeight.w700)),
              ),
            ),
          ),
        const SizedBox(height: 4),
        Text(
          trips.isEmpty
              ? 'Jalur dan tarif mengikuti jadwal Dishub.'
              : 'Dari Muara Angke: $jadwal. Biaya admin ${rupiah(biayaAdmin)} per pesanan. Tiba 30 menit sebelumnya.',
          style: teks(13, warna: abu, tinggi: 1.5),
        ),
      ],
      bawah: [
        TombolUtama(
          label: 'Pesan ke pulau ini',
          onTap: () {
            onPesan(p.nama);
            Navigator.pop(context);
          },
        ),
      ],
    );
  }
}
