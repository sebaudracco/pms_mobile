import 'package:flutter/material.dart';

/// Paleta tomada del prototipo HTML.
class AppColors {
  static const navy = Color(0xFF0B2B5C);
  static const bg = Color(0xFFF3F5F9);
  static const text = Color(0xFF0F1B33);
  static const body = Color(0xFF3A4558);
  static const muted = Color(0xFF5B6678);
  static const inactive = Color(0xFF4A5568);
  static const chevron = Color(0xFF8A94A6);
  static const border = Color(0xFFDCE2EC);
  static const divider = Color(0xFFEDF0F5);
  static const rowHighlight = Color(0xFFF7F9FC);
  static const totalRow = Color(0xFFE6EBF3);
  static const segmentBg = Color(0xFFE2E7EF);
  static const headerMuted = Color(0xFFB9C6DD);
  static const avatarBg = Color(0xFFE9EDF3);

  static const red = Color(0xFFC62828);
  static const redStrong = Color(0xFFD32F2F);
  static const green = Color(0xFF2E7D32);
  static const greenStrong = Color(0xFF5DAE3F);
  static const amber = Color(0xFFB25E00);
  static const amberStrong = Color(0xFFF0A202);

  static const badBg = Color(0xFFFDE2E2);
  static const badFg = Color(0xFFA61B1B);
  static const goodBg = Color(0xFFDFF3E2);
  static const goodFg = Color(0xFF1E6B2A);
  static const ratingBg = Color(0xFFFFF3C4);
  static const ratingFg = Color(0xFF5E4A00);

  static const barReal = Color(0xFF7FCB98);
  static const barPlan = Color(0xFF8FB4F5);
  static const cumulative = Color(0xFF0B62B8);
  static const marker = Color(0xFFC08A2E);

  /// Blanco translúcido sobre el azul del encabezado.
  static const glass = Color(0x14FFFFFF);
  static const glassBorder = Color(0x2EFFFFFF);
}

enum Status { good, warn, bad, neutral }

extension StatusColors on Status {
  /// Color para números y textos.
  Color get text => switch (this) {
        Status.good => AppColors.green,
        Status.warn => AppColors.amber,
        Status.bad => AppColors.red,
        Status.neutral => AppColors.text,
      };

  /// Color para medidores y puntos de estado.
  Color get strong => switch (this) {
        Status.good => AppColors.greenStrong,
        Status.warn => AppColors.amberStrong,
        Status.bad => AppColors.redStrong,
        Status.neutral => AppColors.muted,
      };
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.navy,
      primary: AppColors.navy,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.bg,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Color(0xFF2A3342),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
      dragHandleColor: Color(0xFFCBD2DD),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
    ),
  );
}
