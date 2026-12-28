import 'package:flutter/material.dart';

/// Colours that have no slot in [ColorScheme].
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.muted,
    required this.line,
    required this.ribbon,
  });

  /// Secondary text. At least 4.5:1 on the background and on cards.
  final Color muted;
  final Color line;

  /// The bookmark ribbon: marks what the reader has kept, nothing else.
  final Color ribbon;

  @override
  AppColors copyWith() => this;

  @override
  AppColors lerp(AppColors? other, double t) => other == null
      ? this
      : AppColors(
          muted: Color.lerp(muted, other.muted, t)!,
          line: Color.lerp(line, other.line, t)!,
          ribbon: Color.lerp(ribbon, other.ribbon, t)!,
        );
}

extension ThemeX on BuildContext {
  ThemeData get theme => Theme.of(this);
  ColorScheme get scheme => theme.colorScheme;
  TextTheme get text => theme.textTheme;
  AppColors get colors => theme.extension<AppColors>()!;
  bool get isWide => MediaQuery.sizeOf(this).width >= 840;
}

class AppTheme {
  AppTheme._();

  static const serif = 'Literata';
  static const sans = 'Figtree';
  static const radius = 12.0;

  static final light = _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: Color(0xFF1E5444),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFDCEAE4),
      onPrimaryContainer: Color(0xFF123A2E),
      secondary: Color(0xFF1E5444),
      onSecondary: Colors.white,
      error: Color(0xFFB3261E),
      onError: Colors.white,
      surface: Colors.white,
      onSurface: Color(0xFF17201C),
      surfaceContainerLowest: Color(0xFFF3F5F3),
      surfaceContainerLow: Colors.white,
      surfaceContainer: Colors.white,
      surfaceContainerHigh: Colors.white,
      surfaceContainerHighest: Color(0xFFE8ECE9),
      onSurfaceVariant: Color(0xFF56625C),
      outline: Color(0xFF87938D),
      outlineVariant: Color(0xFFDBE1DD),
    ),
    const AppColors(
      muted: Color(0xFF56625C),
      line: Color(0xFFDBE1DD),
      ribbon: Color(0xFFC23B22),
    ),
  );

  static final dark = _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF8CCBB3),
      onPrimary: Color(0xFF0B2A20),
      primaryContainer: Color(0xFF20443A),
      onPrimaryContainer: Color(0xFFCDE9DE),
      secondary: Color(0xFF8CCBB3),
      onSecondary: Color(0xFF0B2A20),
      error: Color(0xFFF2A9A2),
      onError: Color(0xFF4A0F0A),
      surface: Color(0xFF0A0D0C),
      onSurface: Color(0xFFE6EBE8),
      surfaceContainerLowest: Color(0xFF161C19),
      surfaceContainerLow: Color(0xFF18201C),
      surfaceContainer: Color(0xFF18201C),
      surfaceContainerHigh: Color(0xFF1D2622),
      surfaceContainerHighest: Color(0xFF26302B),
      onSurfaceVariant: Color(0xFFA0ABA5),
      outline: Color(0xFF6C7872),
      outlineVariant: Color(0xFF2A342F),
    ),
    const AppColors(
      muted: Color(0xFFA0ABA5),
      line: Color(0xFF2A342F),
      ribbon: Color(0xFFEE6F55),
    ),
  );

  static ThemeData _build(ColorScheme scheme, AppColors colors) {
    TextStyle title(double size, [double height = 1.2]) => TextStyle(
      fontFamily: serif,
      fontSize: size,
      height: height,
      letterSpacing: size >= 28 ? -.4 : 0,
      fontWeight: FontWeight.w600,
      color: scheme.onSurface,
    );
    TextStyle body(double size, FontWeight weight, [double height = 1.45]) =>
        TextStyle(
          fontFamily: sans,
          fontSize: size,
          height: height,
          letterSpacing: 0,
          fontWeight: weight,
          color: scheme.onSurface,
        );

    final text = TextTheme(
      displaySmall: title(34, 1.15),
      headlineMedium: title(32),
      headlineSmall: title(23, 1.25),
      titleLarge: title(19, 1.3),
      titleMedium: title(16, 1.3),
      titleSmall: body(14, FontWeight.w600, 1.3),
      bodyLarge: body(16, FontWeight.w400, 1.55),
      bodyMedium: body(15, FontWeight.w400),
      bodySmall: body(13, FontWeight.w400, 1.4).copyWith(color: colors.muted),
      labelLarge: body(15, FontWeight.w600, 1.2),
      labelMedium: body(13, FontWeight.w600, 1.2),
      labelSmall: body(12, FontWeight.w500, 1.2),
    );
    const pill = StadiumBorder();
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
    );
    OutlineInputBorder field(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(radius),
          borderSide: BorderSide(color: color, width: width),
        );
    const buttonSize = Size(48, 48);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 22);

    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      fontFamily: sans,
      textTheme: text,
      extensions: [colors],
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          // Sliding a whole desktop window is too much movement.
          TargetPlatform.macOS: _FadeTransitions(),
          TargetPlatform.windows: _FadeTransitions(),
          TargetPlatform.linux: _FadeTransitions(),
        },
      ),
      dividerTheme: DividerThemeData(
        color: colors.line,
        thickness: 1,
        space: 1,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
        iconTheme: IconThemeData(color: scheme.onSurface, size: 22),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: pill,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          padding: buttonPadding,
          shape: pill,
          foregroundColor: scheme.onSurface,
          side: BorderSide(color: scheme.outline),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: buttonSize,
          shape: pill,
          textStyle: text.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerLowest,
        hintStyle: text.bodyMedium!.copyWith(color: colors.muted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: field(Colors.transparent),
        enabledBorder: field(Colors.transparent),
        focusedBorder: field(scheme.primary, 2),
        errorBorder: field(scheme.error),
        focusedErrorBorder: field(scheme.error, 2),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        selectedColor: scheme.primaryContainer,
        showCheckmark: false,
        side: BorderSide.none,
        labelStyle: text.labelMedium!,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        shape: pill,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface.withValues(alpha: .8),
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: 0,
        height: 62,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => text.labelSmall!.copyWith(
            fontWeight: s.contains(WidgetState.selected)
                ? FontWeight.w700
                : null,
            color: s.contains(WidgetState.selected)
                ? scheme.primary
                : colors.muted,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(
            size: 22,
            color: s.contains(WidgetState.selected)
                ? scheme.primary
                : colors.muted,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.onSurface,
        contentTextStyle: text.bodyMedium!.copyWith(color: scheme.surface),
        actionTextColor: scheme.brightness == Brightness.light
            ? const Color(0xFF8CCBB3)
            : const Color(0xFF1E5444),
        shape: shape,
        width: 440,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        titleTextStyle: text.headlineSmall,
        contentTextStyle: text.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: 560),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        shape: shape,
        textStyle: text.bodyMedium,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: colors.line,
        linearMinHeight: 4,
      ),
    );
  }
}

class _FadeTransitions extends PageTransitionsBuilder {
  const _FadeTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(
    opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
    child: child,
  );
}
