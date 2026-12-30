import 'package:flutter/material.dart';

const dalam = Color(0xFF072F49);
const laut = Color(0xFF0B5E8A);
const lautMuda = Color(0xFFE8F2F8);
const pelampung = Color(0xFFC2500F);
const tosca = Color(0xFF0B7A6B);
const merah = Color(0xFFB3261E);
const tinta = Color(0xFF0F2233);
const abu = Color(0xFF54687A);
const garis = Color(0xFFDDE5EC);
const latar = Color(0xFFF4F7F9);
const putih = Color(0xFFFFFFFF);

const _font = 'PlusJakartaSans';

TextStyle teks(double ukuran,
        {FontWeight tebal = FontWeight.w400, Color warna = tinta, double? tinggi}) =>
    TextStyle(
        fontFamily: _font, fontSize: ukuran, fontWeight: tebal, color: warna, height: tinggi);

RoundedRectangleBorder _bulat(double r) =>
    RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));

OutlineInputBorder _bingkai(Color warna, [double tebal = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: warna, width: tebal),
    );

final appTheme = ThemeData(
  useMaterial3: true,
  fontFamily: _font,
  colorScheme: ColorScheme.fromSeed(
    seedColor: laut,
    primary: laut,
    surface: putih,
    error: merah,
  ),
  scaffoldBackgroundColor: latar,
  appBarTheme: AppBarTheme(
    backgroundColor: latar,
    foregroundColor: tinta,
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    scrolledUnderElevation: 0,
    centerTitle: false,
    titleTextStyle: teks(18, tebal: FontWeight.w800),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: pelampung,
      foregroundColor: putih,
      minimumSize: const Size.fromHeight(54),
      shape: _bulat(16),
      textStyle: const TextStyle(fontFamily: _font, fontSize: 16, fontWeight: FontWeight.w700),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: dalam,
      minimumSize: const Size.fromHeight(52),
      side: const BorderSide(color: garis),
      backgroundColor: putih,
      shape: _bulat(16),
      textStyle: const TextStyle(fontFamily: _font, fontSize: 15, fontWeight: FontWeight.w700),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      textStyle: const TextStyle(fontFamily: _font, fontSize: 14, fontWeight: FontWeight.w700),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: putih,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    enabledBorder: _bingkai(garis),
    focusedBorder: _bingkai(laut, 2),
    errorBorder: _bingkai(merah),
    focusedErrorBorder: _bingkai(merah, 2),
  ),
  navigationBarTheme: NavigationBarThemeData(
    backgroundColor: putih,
    surfaceTintColor: Colors.transparent,
    indicatorColor: const Color(0xFFD3E8F5),
    height: 72,
    labelTextStyle: WidgetStateProperty.resolveWith((s) => teks(12,
        tebal: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
        warna: s.contains(WidgetState.selected) ? dalam : abu)),
  ),
  snackBarTheme: SnackBarThemeData(
    behavior: SnackBarBehavior.floating,
    backgroundColor: dalam,
    shape: _bulat(14),
  ),
  bottomSheetTheme: const BottomSheetThemeData(
    backgroundColor: putih,
    surfaceTintColor: Colors.transparent,
    showDragHandle: true,
  ),
  dividerTheme: const DividerThemeData(color: garis, thickness: 1, space: 1),
  pageTransitionsTheme: PageTransitionsTheme(
    builders: {for (final p in TargetPlatform.values) p: const _Geser()},
  ),
);

/// Halaman baru masuk dari kanan sambil memudar.
class _Geser extends PageTransitionsBuilder {
  const _Geser();

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context,
      Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final gerak = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
    return FadeTransition(
      opacity: gerak,
      child: SlideTransition(
        position: Tween(begin: const Offset(.12, 0), end: Offset.zero).animate(gerak),
        child: child,
      ),
    );
  }
}
