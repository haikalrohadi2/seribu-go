import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

import 'screens/mulai.dart';
import 'theme.dart';
import 'toko.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await toko.muat();
  try {
    await toko.muatAkun();
  } on FirebaseException {
    // Tanpa internet aplikasi tetap terbuka; data dimuat lagi saat login berikutnya.
  }
  runApp(const SeribuGoApp());
}

class SeribuGoApp extends StatelessWidget {
  const SeribuGoApp({super.key, this.home = const SplashScreen()});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SeribuGo',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      // Di Chrome layarnya lebar, jadi dibatasi selebar HP.
      builder: (context, child) => ColoredBox(
        color: dalam,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: child,
          ),
        ),
      ),
      home: home,
    );
  }
}
