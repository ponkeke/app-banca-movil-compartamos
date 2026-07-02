import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class AppTheme {
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      error: AppColors.error,
      surface: AppColors.surface,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
      onSurface: AppColors.textPrimary,
      onError: Colors.white,
    ),
    scaffoldBackgroundColor: AppColors.background,
    textTheme: _textTheme(),
    appBarTheme: _appBarTheme(),
    cardTheme: _cardTheme(),
    elevatedButtonTheme: _buttonTheme(),
    textButtonTheme: _textButtonTheme(),
    outlinedButtonTheme: _outlinedButtonTheme(),
    inputDecorationTheme: _inputTheme(),
    navigationBarTheme: _navBarTheme(),
    dividerTheme: _dividerTheme(),
    bottomSheetTheme: const BottomSheetThemeData(
      showDragHandle: true,
      dragHandleColor: AppColors.divider,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
    ),
    dialogTheme: _dialogTheme(),
    chipTheme: _chipTheme(),
    listTileTheme: _listTileTheme(),
    floatingActionButtonTheme: _fabTheme(),
    popupMenuTheme: _popupMenuTheme(),
    progressIndicatorTheme: _progressIndicatorTheme(),
    scrollbarTheme: _scrollbarTheme(),
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: FadeUpwardsPageTransitionsBuilder(),
      },
    ),
  );

  static TextTheme _textTheme() => GoogleFonts.poppinsTextTheme().copyWith(
    displayLarge: GoogleFonts.poppins(fontSize: 32, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    displayMedium: GoogleFonts.poppins(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    headlineLarge: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
    headlineMedium: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    titleLarge: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    titleMedium: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    titleSmall: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    bodyLarge: GoogleFonts.poppins(fontSize: 16, color: AppColors.textPrimary),
    bodyMedium: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
    bodySmall: GoogleFonts.poppins(fontSize: 12, color: AppColors.textSecondary),
    labelLarge: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
    labelMedium: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textSecondary),
    labelSmall: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textTertiary),
  );

  static AppBarTheme _appBarTheme() => AppBarTheme(
    centerTitle: true,
    elevation: 0,
    scrolledUnderElevation: 0.5,
    backgroundColor: Colors.white,
    foregroundColor: AppColors.textPrimary,
    surfaceTintColor: Colors.transparent,
    titleTextStyle: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    iconTheme: const IconThemeData(color: AppColors.textPrimary, size: 22),
    actionsIconTheme: const IconThemeData(color: AppColors.textPrimary, size: 22),
  );

  static CardThemeData _cardTheme() => CardThemeData(
    elevation: 0,
    shadowColor: Colors.black.withValues(alpha: 0.06),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    margin: EdgeInsets.zero,
    clipBehavior: Clip.antiAlias,
    color: Colors.white,
    surfaceTintColor: Colors.transparent,
  );

  static ElevatedButtonThemeData _buttonTheme() => ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.primary,
      foregroundColor: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white),
      shadowColor: AppColors.primary.withValues(alpha: 0.3),
    ).copyWith(
      overlayColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.pressed)) return Colors.white.withValues(alpha: 0.15);
        return null;
      }),
    ),
  );

  static TextButtonThemeData _textButtonTheme() => TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.primary,
      textStyle: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    ),
  );

  static OutlinedButtonThemeData _outlinedButtonTheme() => OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.primary,
      side: const BorderSide(color: AppColors.primary, width: 1.5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 15),
      textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
    ),
  );

  static InputDecorationTheme _inputTheme() => InputDecorationTheme(
    filled: true,
    fillColor: AppColors.inputBg,
    contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.inputBorder),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.inputBorder),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.primary, width: 2),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error, width: 1.5),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.error, width: 2),
    ),
    labelStyle: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
    hintStyle: GoogleFonts.poppins(fontSize: 14, color: AppColors.textTertiary),
    errorStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.error),
    floatingLabelStyle: GoogleFonts.poppins(fontSize: 14, color: AppColors.primary, fontWeight: FontWeight.w500),
    prefixIconColor: AppColors.textSecondary,
    suffixIconColor: AppColors.textSecondary,
  );

  static NavigationBarThemeData _navBarTheme() => NavigationBarThemeData(
    backgroundColor: Colors.white,
    indicatorColor: AppColors.primary.withValues(alpha: 0.12),
    surfaceTintColor: Colors.transparent,
    elevation: 0,
    height: 64,
    labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    labelTextStyle: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.primary);
      }
      return GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w400, color: AppColors.textSecondary);
    }),
    iconTheme: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return const IconThemeData(color: AppColors.primary, size: 24);
      }
      return const IconThemeData(color: AppColors.textSecondary, size: 22);
    }),
  );

  static DividerThemeData _dividerTheme() => const DividerThemeData(
    color: AppColors.divider,
    thickness: 0.5,
    space: 0,
  );

  static DialogThemeData _dialogTheme() => DialogThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    titleTextStyle: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textPrimary),
    contentTextStyle: GoogleFonts.poppins(fontSize: 14, color: AppColors.textSecondary),
    backgroundColor: Colors.white,
    surfaceTintColor: Colors.transparent,
  );

  static ChipThemeData _chipTheme() => ChipThemeData(
    backgroundColor: AppColors.primary.withValues(alpha: 0.08),
    labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.primary, fontWeight: FontWeight.w600),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    side: BorderSide.none,
  );

  static ListTileThemeData _listTileTheme() => ListTileThemeData(
    titleTextStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.textPrimary),
    subtitleTextStyle: GoogleFonts.poppins(fontSize: 13, color: AppColors.textSecondary),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
    tileColor: Colors.transparent,
    iconColor: AppColors.primary,
    selectedColor: AppColors.primary,
    horizontalTitleGap: 12,
    minLeadingWidth: 0,
  );

  static FloatingActionButtonThemeData _fabTheme() => FloatingActionButtonThemeData(
    backgroundColor: AppColors.primary,
    foregroundColor: Colors.white,
    elevation: 4,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    extendedPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
  );

  static PopupMenuThemeData _popupMenuTheme() => PopupMenuThemeData(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    elevation: 4,
    color: Colors.white,
    surfaceTintColor: Colors.transparent,
  );

  static ProgressIndicatorThemeData _progressIndicatorTheme() => ProgressIndicatorThemeData(
    color: AppColors.primary,
    linearTrackColor: AppColors.divider,
    circularTrackColor: AppColors.divider,
  );

  static ScrollbarThemeData _scrollbarTheme() => ScrollbarThemeData(
    thumbColor: WidgetStateProperty.all(AppColors.textTertiary),
    thickness: WidgetStateProperty.all(4),
    radius: const Radius.circular(8),
  );
}
