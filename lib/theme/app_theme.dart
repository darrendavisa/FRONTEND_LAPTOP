import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class C {
  static const ink = Color(0xFF0F1B2D);
  static const muted = Color(0xFF5B6B80);
  static const bg = Color(0xFFF2F4F8);
  static const primary = Color(0xFF2B50E6);
  static const soft = Color(0xFFE6EBFF);
  static const line = Color(0xFFE1E6EF);
  static const ok = Color(0xFF0E8F63);
  static const okSoft = Color(0xFFDDF4EA);
  static const bad = Color(0xFFD02B38);
  static const badSoft = Color(0xFFFCE3E5);
}

/// Layar selebar laptop/desktop: pakai sidebar dan grid.
bool isWide(BuildContext c) => MediaQuery.sizeOf(c).width >= 900;

Widget stokPill(int stok) {
  final ada = stok > 0;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: ada ? C.okSoft : C.badSoft,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      ada ? 'Stok $stok' : 'Stok habis',
      style: TextStyle(
          fontSize: 12, fontWeight: FontWeight.w700, color: ada ? C.ok : C.bad),
    ),
  );
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: C.primary, surface: Colors.white)
      .copyWith(primary: C.primary, onSurface: C.ink, error: C.bad);
  final text = GoogleFonts.plusJakartaSansTextTheme(ThemeData.light().textTheme)
      .apply(bodyColor: C.ink, displayColor: C.ink);
  OutlineInputBorder border(Color c) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: c));
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(12));

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    textTheme: text,
    scaffoldBackgroundColor: C.bg,
    appBarTheme: AppBarTheme(
      backgroundColor: C.bg,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: text.titleLarge?.copyWith(fontWeight: FontWeight.w800),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: C.line),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: border(C.line),
      enabledBorder: border(C.line),
      focusedBorder: border(C.primary),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: shape,
          textStyle: const TextStyle(fontWeight: FontWeight.w700)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: shape,
          side: const BorderSide(color: C.line),
          textStyle: const TextStyle(fontWeight: FontWeight.w700)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: C.ink,
      shape: shape,
      width: 420,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: C.soft,
      elevation: 0,
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: C.soft,
      side: const BorderSide(color: C.line),
      shape: const StadiumBorder(),
      labelStyle: const TextStyle(fontWeight: FontWeight.w600, color: C.ink),
      secondaryLabelStyle: const TextStyle(fontWeight: FontWeight.w700, color: C.primary),
    ),
  );
}

/// Chip pilihan (filter) dengan warna teks yang selalu terbaca.
Widget pilihChip(String label, bool selected, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label,
            style: TextStyle(
                color: selected ? C.primary : C.ink, fontWeight: FontWeight.w700)),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => onTap(),
      ),
    );
