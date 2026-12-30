import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'theme.dart';
import 'widgets.dart';

/// Foto dari Wikimedia Commons (lisensi CC BY-SA) atau dari folder assets/foto.
/// Nama pemotret wajib dicantumkan.
const fotoPulau = <String, ({String url, String oleh, String lisensi})>{
  'Pulau Panggang': (
    url: 'assets/foto/panggang.png',
    oleh: 'Instagram @alivikry',
    lisensi: '',
  ),
  'Pulau Pramuka': (
    url: 'https://upload.wikimedia.org/wikipedia/commons/7/74/Dermaga_Pulau_Pramuka.jpg',
    oleh: 'Amelia Samulo',
    lisensi: 'CC BY-SA 3.0',
  ),
  'Pulau Pari': (
    url: 'https://upload.wikimedia.org/wikipedia/commons/4/4c/Pantai_Perawan_Pulau_Pari_Kepulauan_Seribu.jpg',
    oleh: 'Ramada Febrian',
    lisensi: 'CC BY-SA 4.0',
  ),
  'Pulau Tidung': (
    url: 'https://upload.wikimedia.org/wikipedia/commons/d/d0/Sunset_pulau_tidung.jpg',
    oleh: 'Aryanto Yudha Kusuma',
    lisensi: 'CC BY-SA 4.0',
  ),
  'Pulau Untung Jawa': (
    url: 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/77/Pantai_Sakura_Pulau_Untung_Jawa_Kepulauan_Seribu_Jakarta.jpg/960px-Pantai_Sakura_Pulau_Untung_Jawa_Kepulauan_Seribu_Jakarta.jpg',
    oleh: 'Rantemario',
    lisensi: 'CC BY-SA 4.0',
  ),
  'Pulau Harapan': (
    url: 'https://upload.wikimedia.org/wikipedia/commons/thumb/7/77/Kapal_tradisional_di_Kepulauan_Seribu_Jakarta.jpg/960px-Kapal_tradisional_di_Kepulauan_Seribu_Jakarta.jpg',
    oleh: 'Mujiyono SPt',
    lisensi: 'CC BY-SA 4.0',
  ),
};

String kreditFoto(String pulau) {
  final f = fotoPulau[pulau];
  if (f == null) return '';
  return f.lisensi.isEmpty
      ? 'Foto: ${f.oleh}'
      : 'Foto: ${f.oleh}, Wikimedia Commons, ${f.lisensi}';
}

/// Foto pulau. Tanpa foto atau tanpa internet, yang tampil gambar laut.
class Foto extends StatelessWidget {
  const Foto(this.pulau, {super.key, required this.tinggi, this.radius = 20});

  final String pulau;
  final double tinggi, radius;

  @override
  Widget build(BuildContext context) {
    final cadangan = Pemandangan(tinggi: tinggi, radius: radius);
    final f = fotoPulau[pulau];
    if (f == null) return cadangan;
    if (f.url.startsWith('assets/')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.asset(f.url,
            height: tinggi,
            width: double.infinity,
            fit: BoxFit.cover,
            semanticLabel: 'Foto $pulau',
            errorBuilder: (_, __, ___) => cadangan),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        f.url,
        height: tinggi,
        width: double.infinity,
        fit: BoxFit.cover,
        semanticLabel: 'Foto $pulau',
        // Wikimedia menolak permintaan tanpa nama aplikasi; di web diatur browser.
        headers: kIsWeb ? null : const {'User-Agent': 'SeribuGo/1.0 (tugas kuliah)'},
        loadingBuilder: (_, anak, proses) => proses == null
            ? anak
            : Container(height: tinggi, width: double.infinity, color: dalam),
        errorBuilder: (_, __, ___) => cadangan,
      ),
    );
  }
}

/// Foto dengan bayangan gelap di bawah supaya tulisan putih terbaca.
class FotoJudul extends StatelessWidget {
  const FotoJudul(this.pulau,
      {super.key, required this.judul, required this.sub, required this.tinggi, this.kecil = false});

  final String pulau, judul, sub;
  final double tinggi;
  final bool kecil;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Foto(pulau, tinggi: tinggi, radius: 0),
        const Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [.3, 1],
                colors: [Colors.transparent, Color(0xE6051F31)],
              ),
            ),
          ),
        ),
        Positioned(
          left: kecil ? 10 : 16,
          right: kecil ? 10 : 16,
          bottom: kecil ? 10 : 14,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(judul,
                  style: teks(kecil ? 14 : 20, tebal: FontWeight.w800, warna: putih)),
              Text(sub, style: teks(kecil ? 11 : 13, warna: putih)),
            ],
          ),
        ),
      ],
    );
  }
}
