import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'toko.dart';

const _pesanGalat = {
  'email-already-in-use': 'Email ini sudah terdaftar. Silakan masuk.',
  'invalid-email': 'Format email tidak benar.',
  'weak-password': 'Kata sandi terlalu lemah.',
  'invalid-credential': 'Email atau kata sandi salah.',
  'user-not-found': 'Email atau kata sandi salah.',
  'wrong-password': 'Email atau kata sandi salah.',
  'too-many-requests': 'Terlalu banyak percobaan. Coba lagi nanti.',
  'network-request-failed': 'Tidak bisa terhubung. Cek internet Anda.',
  'unavailable': 'Tidak bisa terhubung. Cek internet Anda.',
  'permission-denied': 'Akses ditolak. Aturan database belum dipasang.',
};

/// Menjalankan pekerjaan ke server. Kalau gagal, pesannya ditampilkan dan hasilnya false.
Future<bool> jalankan(BuildContext context, Future<void> Function() kerja) async {
  final messenger = ScaffoldMessenger.of(context);
  String pesan;
  try {
    await kerja();
    return true;
  } on KursiHabis {
    pesan = 'Kursi habis atau jalur ditutup. Pilih jadwal lain.';
  } on FirebaseException catch (e) {
    pesan = _pesanGalat[e.code] ?? 'Gagal (${e.code}). Coba lagi.';
  } catch (e) {
    pesan = 'Gagal. Coba lagi.';
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(pesan)));
  return false;
}
