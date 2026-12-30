import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:seribugo/main.dart';
import 'package:seribugo/screens/beranda.dart';

void main() {
  testWidgets('pilih Hari ini mengubah jam pesan', (tester) async {
    // Layar tinggi supaya tombol tidak tertutup menu bawah.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const SeribuGoApp(home: BerandaScreen()));
    // Ombak bergerak terus, jadi tidak bisa memakai pumpAndSettle.
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Pemesanan tiket besok'), findsOneWidget);

    await tester.tap(find.textContaining('Hari ini,'));
    await tester.pump();

    expect(find.text('Pemesanan tiket hari ini'), findsOneWidget);
  });
}
