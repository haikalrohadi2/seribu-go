import 'dart:math';

import 'package:flutter/material.dart';

import '../data.dart';
import '../theme.dart';
import '../toko.dart';
import '../widgets.dart';
import 'bayar.dart';
import 'data_penumpang.dart';

class PenumpangScreen extends StatefulWidget {
  const PenumpangScreen(this.pesanan, {super.key});

  final Pesanan pesanan;

  @override
  State<PenumpangScreen> createState() => _PenumpangScreenState();
}

class _PenumpangScreenState extends State<PenumpangScreen> {
  Pesanan get p => widget.pesanan;

  @override
  void initState() {
    super.initState();
    p.jumlahOrang = min(toko.penumpang.length, min(toko.sisaKuota, p.sisaKursi));
  }

  @override
  Widget build(BuildContext context) {
    return Halaman(
      judul: 'Penumpang',
      isi: [
        const Judul('Siapa yang ikut?', 'Datanya sudah tersimpan, tinggal dicentang. Maksimal 2.'),
        for (var i = 0; i < toko.penumpang.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Kartu(
              bingkai: i < p.jumlahOrang ? laut : null,
              child: CheckboxListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                secondary: Inisial(toko.penumpang[i].nama),
                value: i < p.jumlahOrang,
                // Pemesan selalu ikut.
                onChanged: (ikut) {
                  if (i == 0) return;
                  if (ikut! && min(toko.sisaKuota, p.sisaKursi) < 2) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(p.sisaKursi < 2
                              ? 'Kursi di jadwal ini tinggal 1.'
                              : 'Jatah tiket di HP ini tinggal 1.')),
                    );
                    return;
                  }
                  setState(() => p.jumlahOrang = ikut ? 2 : 1);
                },
                title: Text(toko.penumpang[i].nama, style: teks(16, tebal: FontWeight.w800)),
                subtitle: Text(
                  '${toko.penumpang[i].label}${i == 0 ? '\nPemesan, selalu ikut' : ''}',
                  style: teks(12, warna: abu, tinggi: 1.5),
                ),
              ),
            ),
          ),
      ],
      bawah: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${p.jumlahOrang} penumpang, termasuk admin ${rupiah(biayaAdmin)}',
                style: teks(12, warna: abu),
              ),
            ),
            Text(rupiah(p.total), style: teks(22, tebal: FontWeight.w800)),
          ],
        ),
        const SizedBox(height: 12),
        TombolUtama(
          label: 'Lanjut bayar',
          onTap: () async {
            // Identitas wajib lengkap sebelum bayar.
            final kosong = toko.penumpang
                .take(p.jumlahOrang)
                .toList()
                .indexWhere((o) => o.identitas.isEmpty);
            if (kosong >= 0) {
              await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FormPenumpangScreen(index: kosong)),
              );
              if (mounted) setState(() {});
              return;
            }
            p.ikut = toko.penumpang.take(p.jumlahOrang).toList();
            final pesanan = p;
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BayarScreen(pesanan)),
            );
          },
        ),
      ],
    );
  }
}
