import 'package:material_ui/material_ui.dart';

/// Palet warna resmi SakuKu (Cobalt Studio Grid) selaras dengan token FigCraft.
abstract final class AppColors {
  static const canvas = Color(0xFFF4F6FA);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceSubtle = Color(0xFFEBF0F7);
  static const borderSubtle = Color(0xFFDCE3EE);
  static const borderStrong = Color(0xFF64748B);

  static const textPrimary = Color(0xFF0F172A);
  static const textSecondary = Color(0xFF475569);

  static const brandPrimary = Color(0xFF1D4ED8);
  static const brandDark = Color(0xFF1E3A8A);
  static const brandSoft = Color(0xFFEFF6FF);
  static const heroInset = Color(0xFF172E6E);
  static const heroMuted = Color(0xFFDBEAFE);

  static const income = Color(0xFF047857);
  static const incomeSoft = Color(0xFFECFDF5);
  static const expense = Color(0xFFBE123C);
  static const expenseSoft = Color(0xFFFFF1F2);

  static const amberAccent = Color(0xFFB45309);
  static const amberSoft = Color(0xFFFFFBEB);
  static const amberText = Color(0xFF92400E);
  static const amberBorder = Color(0xFFFDE68A);
  static const barTrack = Color(0xFFDBEAFE);
}

/// Sistem radius 4 tingkat sesuai grid Cobalt Studio (6/8/12/16 px).
abstract final class AppRadii {
  static const double hero = 16;
  static const double card = 12;
  static const double control = 8;
  static const double chip = 6;
}

/// Skala jarak berbasis kelipatan 4 px.
abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
}

/// Format angka bulat ke Rupiah bertitik ribuan, contoh: 730000 -> Rp 730.000.
String formatRupiah(int nominal) {
  final isNeg = nominal < 0;
  final s = nominal.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    final posFromRight = s.length - i;
    if (i > 0 && posFromRight % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return '${isNeg ? '-' : ''}Rp $buf';
}

/// Format angka desimal kurs ke pemisah ribuan titik dan koma desimal.
String formatRate(double value, {int decimals = 2}) {
  final neg = value < 0;
  final fixed = value.abs().toStringAsFixed(decimals);
  final parts = fixed.split('.');
  final intPart = parts[0];
  final buf = StringBuffer();
  for (var i = 0; i < intPart.length; i++) {
    final posFromRight = intPart.length - i;
    if (i > 0 && posFromRight % 3 == 0) buf.write('.');
    buf.write(intPart[i]);
  }
  final decPart = parts.length > 1 ? ',${parts[1]}' : '';
  return '${neg ? '-' : ''}$buf$decPart';
}

/// Ambil maksimal 2 huruf inisial nama pengguna untuk avatar monogram.
String initialsFromName(String? name) {
  final parts = (name ?? '')
      .trim()
      .split(RegExp(r'\s+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'SK';
  if (parts.length == 1) {
    final w = parts.first.toUpperCase();
    return w.length >= 2 ? w.substring(0, 2) : w;
  }
  return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
}

/// Dekorasi kartu datar Cobalt Studio dengan border 1 px tanpa bayangan tebal.
BoxDecoration studioCardDecoration({
  Color color = AppColors.surface,
  Color borderColor = AppColors.borderSubtle,
  double radius = AppRadii.card,
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor, width: 1),
  );
}

/// Bangun ThemeData Material 3 SakuKu selaras dengan SakuKu Tokens di FigCraft.
ThemeData buildSakuKuTheme() {
  const colorScheme = ColorScheme.light(
    primary: AppColors.brandPrimary,
    onPrimary: Colors.white,
    primaryContainer: AppColors.brandSoft,
    onPrimaryContainer: AppColors.brandDark,
    secondary: AppColors.brandDark,
    onSecondary: Colors.white,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    error: AppColors.expense,
    onError: Colors.white,
    outline: AppColors.borderStrong,
    outlineVariant: AppColors.borderSubtle,
  );

  final baseBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(AppRadii.control),
    borderSide: const BorderSide(color: AppColors.borderStrong, width: 1),
  );

  return ThemeData(
    useMaterial3: true,
    fontFamily: 'DM Sans',
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.canvas,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.canvas,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: -0.2,
      ),
    ),
    textTheme: const TextTheme(
      headlineMedium: TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 22,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
        letterSpacing: -0.3,
      ),
      titleMedium: TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.textPrimary,
      ),
      bodyMedium: TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.textPrimary,
      ),
      bodySmall: TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: AppColors.textSecondary,
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: baseBorder,
      enabledBorder: baseBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.control),
        borderSide: const BorderSide(color: AppColors.brandPrimary, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.control),
        borderSide: const BorderSide(color: AppColors.expense, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadii.control),
        borderSide: const BorderSide(color: AppColors.expense, width: 1.5),
      ),
      labelStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
      hintStyle: const TextStyle(color: AppColors.textSecondary, fontSize: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.brandPrimary,
        foregroundColor: Colors.white,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
        ),
        textStyle: const TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.brandPrimary,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        side: const BorderSide(color: AppColors.borderSubtle, width: 1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.control),
        ),
        textStyle: const TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.brandPrimary,
        minimumSize: const Size(44, 44),
        textStyle: const TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      elevation: 0,
      height: 68,
      indicatorColor: AppColors.brandSoft,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.control),
      ),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: AppColors.brandPrimary, size: 22);
        }
        return const IconThemeData(color: AppColors.textSecondary, size: 22);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.brandDark,
          );
        }
        return const TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        );
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.brandSoft,
      indicatorShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.control),
      ),
      selectedIconTheme: const IconThemeData(
        color: AppColors.brandPrimary,
        size: 22,
      ),
      unselectedIconTheme: const IconThemeData(
        color: AppColors.textSecondary,
        size: 22,
      ),
      selectedLabelTextStyle: const TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.brandDark,
      ),
      unselectedLabelTextStyle: const TextStyle(
        fontFamily: 'DM Sans',
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.card),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.borderSubtle,
      thickness: 1,
      space: 1,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.brandPrimary,
    ),
  );
}
