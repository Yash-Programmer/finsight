import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:ui'; // Added for ImageFilter

class AppTheme {
  // Premium Color Palette
  static const Color primaryNavy = Color(0xFF0A2540);
  static const Color secondaryEmerald = Color(0xFF2ECC71);
  static const Color accentSkyBlue = Color(0xFF3498DB);
  static const Color backgroundSoftWhite = Color(0xFFF8F9FA);
  static const Color cardLightGray = Color(
    0xFFF1F3F6,
  ); // updated for better contrast
  static const Color errorRedCoral = Color(0xFFE74C3C);

  // Additional colors for gradients and states
  static const Color navyBlueLight = Color(0xFF1A365D);
  static const Color emeraldGreenLight = Color(0xFF27AE60);
  static const Color skyBlueLight = Color(0xFF5DADE2);
  static const Color textDark = Color(0xFF2C3E50);
  static const Color textMedium = Color(0xFF6B7683); // updated for modern look
  static const Color textLight = Color(0xFFAAB2BD); // updated for modern look

  // Glassmorphism colors
  static const Color glassmorphismBackground = Color(0x80FFFFFF);
  static const Color glassmorphismBorder = Color(0x1A000000);

  // Typography
  static TextStyle get heading1 => GoogleFonts.inter(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: primaryNavy,
    letterSpacing: -0.5,
  );

  static TextStyle get heading2 => GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: primaryNavy,
    letterSpacing: -0.3,
  );

  static TextStyle get heading3 => GoogleFonts.inter(
    fontSize: 18,
    fontWeight: FontWeight.w500,
    color: primaryNavy,
    letterSpacing: -0.2,
  );

  static TextStyle get bodyLarge => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: textDark,
    letterSpacing: 0.1,
  );

  static TextStyle get bodyMedium => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: textDark,
    letterSpacing: 0.1,
  );

  static TextStyle get bodySmall => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textMedium,
    letterSpacing: 0.1,
  );

  static TextStyle get caption => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textMedium,
    letterSpacing: 0.2,
  );

  static TextStyle get button => GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: Colors.white,
    letterSpacing: 0.5,
  );

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryNavy, navyBlueLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accentSkyBlue, skyBlueLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [secondaryEmerald, emeraldGreenLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Shadows
  static List<BoxShadow> get softShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.08),
      blurRadius: 20,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get glassmorphismShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.1),
      blurRadius: 10,
      offset: const Offset(0, 2),
    ),
  ];

  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.05),
      blurRadius: 15,
      offset: const Offset(0, 5),
    ),
  ];

  // Border Radius
  static const double borderRadiusSmall = 8.0;
  static const double borderRadiusMedium = 12.0;
  static const double borderRadiusLarge = 16.0;
  static const double borderRadiusXLarge = 24.0;

  // Spacing
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  // Light Theme
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: GoogleFonts.inter().fontFamily,

      // Color Scheme
      colorScheme: const ColorScheme.light(
        primary: primaryNavy,
        secondary: secondaryEmerald,
        tertiary: accentSkyBlue,
        surface: backgroundSoftWhite,
        error: errorRedCoral,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onTertiary: Colors.white,
        onSurface: textDark,
        onError: Colors.white,
      ),

      // App Bar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: heading2.copyWith(color: Colors.white),
        iconTheme: const IconThemeData(color: Colors.white),
      ),

      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: glassmorphismBackground,
        selectedItemColor: primaryNavy,
        unselectedItemColor: textMedium,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
        ),
      ),

      // Card Theme
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusLarge),
        ),
        shadowColor: Colors.black.withValues(alpha: 0.05),
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryNavy,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(
            horizontal: spacingL,
            vertical: spacingM,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadiusMedium),
          ),
          textStyle: button,
        ),
      ),

      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryNavy,
          padding: const EdgeInsets.symmetric(
            horizontal: spacingM,
            vertical: spacingS,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadiusMedium),
          ),
          textStyle: bodyMedium.copyWith(fontWeight: FontWeight.w600),
        ),
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadiusMedium),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadiusMedium),
          borderSide: BorderSide(color: cardLightGray),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadiusMedium),
          borderSide: const BorderSide(color: accentSkyBlue, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(borderRadiusMedium),
          borderSide: const BorderSide(color: errorRedCoral),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: spacingM,
          vertical: spacingM,
        ),
        labelStyle: bodyMedium.copyWith(color: textMedium),
        hintStyle: bodyMedium.copyWith(color: textLight),
      ),

      // Chip Theme
      chipTheme: ChipThemeData(
        backgroundColor: cardLightGray,
        selectedColor: accentSkyBlue,
        disabledColor: textLight,
        labelStyle: bodyMedium,
        padding: const EdgeInsets.symmetric(horizontal: spacingS),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(borderRadiusLarge),
        ),
      ),

      // Divider Theme
      dividerTheme: const DividerThemeData(
        color: cardLightGray,
        thickness: 1,
        space: 1,
      ),

      // Icon Theme
      iconTheme: const IconThemeData(color: textMedium, size: 24),

      // Text Theme
      textTheme: TextTheme(
        displayLarge: heading1,
        displayMedium: heading2,
        displaySmall: heading3,
        headlineLarge: heading1,
        headlineMedium: heading2,
        headlineSmall: heading3,
        titleLarge: heading3,
        titleMedium: bodyLarge.copyWith(fontWeight: FontWeight.w600),
        titleSmall: bodyMedium.copyWith(fontWeight: FontWeight.w600),
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: caption,
        labelLarge: button,
        labelMedium: bodyMedium.copyWith(fontWeight: FontWeight.w600),
        labelSmall: caption.copyWith(fontWeight: FontWeight.w600),
      ),

      // Scaffold Background
      scaffoldBackgroundColor: backgroundSoftWhite,
    );
  }

  // Dark Theme (for future use)
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      fontFamily: GoogleFonts.inter().fontFamily,
      brightness: Brightness.dark,

      colorScheme: const ColorScheme.dark(
        primary: accentSkyBlue,
        secondary: secondaryEmerald,
        surface: Color(0xFF1A252F),
        error: errorRedCoral,
      ),

      scaffoldBackgroundColor: const Color(0xFF1A252F),
    );
  }

  // Utility function to create safe scrollable content
  static Widget safeScrollableContent({
    required Widget child,
    EdgeInsetsGeometry? padding,
    ScrollPhysics? physics,
    bool? primary,
  }) {
    return SingleChildScrollView(
      padding: padding ?? const EdgeInsets.all(spacingM),
      physics: physics ?? const BouncingScrollPhysics(),
      primary: primary ?? false,
      child: child,
    );
  }

  // Utility function to create safe form content
  static Widget safeFormContent({
    required Widget child,
    EdgeInsetsGeometry? padding,
  }) {
    return SingleChildScrollView(
      padding: padding ?? const EdgeInsets.all(20),
      child: child,
    );
  }
}

// Custom Widgets for consistent styling
class PremiumCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final VoidCallback? onTap;
  final bool useGlassmorphism;

  const PremiumCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.onTap,
    this.useGlassmorphism = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin ?? const EdgeInsets.all(AppTheme.spacingM),
      decoration: BoxDecoration(
        color: useGlassmorphism
            ? AppTheme.glassmorphismBackground
            : Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
        border: useGlassmorphism
            ? Border.all(color: AppTheme.glassmorphismBorder)
            : null,
        boxShadow: useGlassmorphism
            ? AppTheme.glassmorphismShadow
            : AppTheme.cardShadow,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
          onTap: onTap,
          child: Padding(
            padding: padding ?? const EdgeInsets.all(AppTheme.spacingL),
            child: child,
          ),
        ),
      ),
    );
  }
}

class GradientButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final LinearGradient? gradient;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;

  const GradientButton({
    super.key,
    required this.text,
    this.onPressed,
    this.gradient,
    this.padding,
    this.width,
    this.height,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final radius =
        borderRadius ?? BorderRadius.circular(AppTheme.borderRadiusMedium);
    return ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: width ?? 120,
        minHeight: height ?? 44,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: gradient ?? AppTheme.primaryGradient,
          borderRadius: radius,
          boxShadow: AppTheme.softShadow,
        ),
        child: ClipRRect(
          borderRadius: radius,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onPressed,
              splashFactory: NoSplash.splashFactory,
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              child: Padding(
                padding:
                    padding ??
                    const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingL,
                      vertical: AppTheme.spacingM,
                    ),
                child: Center(child: Text(text, style: AppTheme.button)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class GlassmorphismContainer extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? blurRadius;

  const GlassmorphismContainer({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.blurRadius,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: AppTheme.glassmorphismBackground,
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
        border: Border.all(color: AppTheme.glassmorphismBorder),
        boxShadow: AppTheme.glassmorphismShadow,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
        child: BackdropFilter(
          filter: ImageFilter.blur(
            sigmaX: blurRadius ?? 10,
            sigmaY: blurRadius ?? 10,
          ),
          child: child,
        ),
      ),
    );
  }
}

// Animated premium background used across onboarding/auth
class AnimatedPremiumBackground extends StatefulWidget {
  final double speedSeconds;
  const AnimatedPremiumBackground({super.key, this.speedSeconds = 14});

  @override
  State<AnimatedPremiumBackground> createState() =>
      _AnimatedPremiumBackgroundState();
}

class _AnimatedPremiumBackgroundState extends State<AnimatedPremiumBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: widget.speedSeconds.round()),
    )..repeat(reverse: true);
    _anim = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _anim,
      builder: (context, _) {
        final v = _anim.value;
        return Stack(
          children: [
            Align(
              alignment: Alignment(
                lerpDouble(-1.1, -0.2, v)!,
                lerpDouble(-1.0, -0.8, v)!,
              ),
              child: _blob(220, const [
                AppTheme.primaryNavy,
                AppTheme.navyBlueLight,
              ], 0.18),
            ),
            Align(
              alignment: Alignment(
                lerpDouble(1.1, 0.8, v)!,
                lerpDouble(1.1, 0.2, v)!,
              ),
              child: _blob(260, const [
                AppTheme.secondaryEmerald,
                AppTheme.emeraldGreenLight,
              ], 0.12),
            ),
            Align(
              alignment: Alignment(
                lerpDouble(-0.6, -1.0, v)!,
                lerpDouble(0.2, 1.0, v)!,
              ),
              child: _blob(200, const [
                AppTheme.accentSkyBlue,
                AppTheme.skyBlueLight,
              ], 0.10),
            ),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white70, Colors.transparent],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _blob(double size, List<Color> colors, double opacity) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            colors: colors.map((c) => c.withValues(alpha: opacity)).toList(),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: colors.last.withValues(alpha: opacity * 0.9),
              blurRadius: 50,
              spreadRadius: 10,
            ),
          ],
        ),
      ),
    );
  }
}
