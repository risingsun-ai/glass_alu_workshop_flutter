import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:glass_alu_workshop_flutter/theme/app_glass.dart'
    show ObsidianGlassTheme;

import 'app_blur.dart';
import 'app_borders.dart';
import 'app_durations.dart';
import 'app_icon_spec.dart';
import 'app_palette.dart';
import 'app_radii.dart';
import 'app_shadows.dart';
import 'app_spacing.dart';
import 'app_typography.dart';
import 'control_styles.dart';

/// ---------------------------------------------------------------------------
/// AppTheme — assembles every ThemeExtension into a single dark ThemeData.
///
/// The workbench is dark-only (the source hard-codes `class="dark"` and a
/// single palette), so there is one theme. Every design token lives in a
/// ThemeExtension; ThemeData carries the Material component overrides
/// (scrollbars, sliders, checkboxes, dialogs, tooltips) using those tokens.
/// ---------------------------------------------------------------------------
abstract class AppTheme {
  static ThemeData dark() {
    const palette = AppPalette();
    const type = AppTypography();
    const spacing = AppSpacing();
    const radii = AppRadii();
    const borders = AppBorders();
    const shadows = AppShadows();
    const durations = AppDurations();
    const blur = AppBlur();
    const iconSpec = AppIconSpec();

    final baseText = ThemeData(brightness: Brightness.dark);

    return baseText.copyWith(
      scaffoldBackgroundColor: AppPalette.obsidianBase,
      canvasColor: AppPalette.obsidianBase,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      hoverColor: AppPalette.a(AppPalette.surfaceContainer, 0.6),
      focusColor: AppPalette.a(AppPalette.primaryContainer, 0.15),

      colorScheme: const ColorScheme.dark(
        primary: AppPalette.primary,
        onPrimary: AppPalette.onPrimary,
        primaryContainer: AppPalette.primaryContainer,
        onPrimaryContainer: AppPalette.onPrimaryContainer,
        inversePrimary: AppPalette.inversePrimary,
        primaryFixed: AppPalette.primaryFixed,
        primaryFixedDim: AppPalette.primaryFixedDim,
        onPrimaryFixed: AppPalette.onPrimaryFixed,
        onPrimaryFixedVariant: AppPalette.onPrimaryFixedVariant,
        secondary: AppPalette.secondary,
        onSecondary: AppPalette.onSecondary,
        secondaryContainer: AppPalette.secondaryContainer,
        onSecondaryContainer: AppPalette.onSecondaryContainer,
        secondaryFixed: AppPalette.secondaryFixed,
        secondaryFixedDim: AppPalette.secondaryFixedDim,
        onSecondaryFixed: AppPalette.onSecondaryFixed,
        onSecondaryFixedVariant: AppPalette.onSecondaryFixedVariant,
        tertiary: AppPalette.tertiary,
        onTertiary: AppPalette.onTertiary,
        tertiaryContainer: AppPalette.tertiaryContainer,
        onTertiaryContainer: AppPalette.onTertiaryContainer,
        tertiaryFixed: AppPalette.tertiaryFixed,
        tertiaryFixedDim: AppPalette.tertiaryFixedDim,
        onTertiaryFixed: AppPalette.onTertiaryFixed,
        onTertiaryFixedVariant: AppPalette.onTertiaryFixedVariant,
        surface: AppPalette.surface,
        surfaceDim: AppPalette.surfaceDim,
        surfaceBright: AppPalette.surfaceBright,
        onSurface: AppPalette.onSurface,
        onSurfaceVariant: AppPalette.onSurfaceVariant,
        inverseSurface: AppPalette.inverseSurface,
        onInverseSurface: AppPalette.inverseOnSurface,
        outline: AppPalette.outline,
        outlineVariant: AppPalette.outlineVariant,
        error: AppPalette.error,
        onError: AppPalette.onError,
        errorContainer: AppPalette.errorContainer,
        onErrorContainer: AppPalette.onErrorContainer,
        surfaceContainerLowest: AppPalette.surfaceContainerLowest,
        surfaceContainerLow: AppPalette.surfaceContainerLow,
        surfaceContainer: AppPalette.surfaceContainer,
        surfaceContainerHigh: AppPalette.surfaceContainerHigh,
        surfaceContainerHighest: AppPalette.surfaceContainerHighest,
        surfaceTint: AppPalette.surfaceTint,
        brightness: Brightness.dark,
      ),

      // Geist as the app-wide default body font (headline/body both Geist).
      // textTheme: baseText.textTheme.apply(
      //   fontFamily: type.bodyDefault.fontFamily,
      //   bodyColor: AppPalette.onSurface,
      //   displayColor: AppPalette.onSurface,
      // ),

      textTheme: createObsidianNeonTextTheme(),

      // Divider Theme (1px subtle glass boundary)
      dividerTheme: const DividerThemeData(
        color: AppPalette.glassStroke,
        thickness: 1.0,
        space: 1.0,
      ),

      // Card Theme (Default dark glass baseline, 0.25rem = 4px radius)
      cardTheme: CardThemeData(
        color: AppPalette.glassFill,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(4.0),
          side: const BorderSide(color: AppPalette.glassStroke, width: 1.0),
        ),
      ),

      // Elevated & Outlined Buttons (48px height minimum for industrial touch targets)
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(88, 48),
          backgroundColor: AppPalette.glassFill,
          foregroundColor: AppPalette.primaryContainer,
          elevation: 0,
          side: const BorderSide(
              color: AppPalette.primaryContainer, width: 1.0),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4.0),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(88, 48),
          foregroundColor: AppPalette.secondary,
          side: const BorderSide(
              color: AppPalette.secondaryViolet, width: 1.0),
          backgroundColor: AppPalette.glassFill,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4.0),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),

      // App Bar / Top Navigation
      appBarTheme: const AppBarTheme(
        backgroundColor: AppPalette.surface,
        scrolledUnderElevation: 0,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppPalette.onSurface),
        titleTextStyle: TextStyle(
          color: AppPalette.onSurface,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),

      iconTheme: IconThemeData(
        color: AppPalette.onSurface,
        size: iconSpec.size19,
        fill: iconSpec.fill,
        weight: iconSpec.weight,
        grade: iconSpec.grade,
        opticalSize: iconSpec.opticalSize,
      ),

      // ── Component overrides ───────────────────────────────────────────────
      scrollbarTheme: ScrollbarThemeData(
        thickness: const WidgetStatePropertyAll(5),
        radius: const Radius.circular(2),
        trackColor: const WidgetStatePropertyAll(AppPalette.scrollbarTrack),
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.hovered)
              ? AppPalette.primaryContainer
              : AppPalette.scrollbarThumb,
        ),
        trackBorderColor: const WidgetStatePropertyAll(Colors.transparent),
        interactive: true,
      ),

      sliderTheme: SliderThemeData(
        trackHeight: 4,
        activeTrackColor: AppPalette.primaryContainer,
        inactiveTrackColor: AppPalette.sliderTrackBg,
        thumbColor: AppPalette.primaryContainer,
        overlayColor: AppPalette.a(AppPalette.primaryContainer, 0.15),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
        trackShape: const RoundedRectSliderTrackShape(),
        rangeTrackShape: const RectangularRangeSliderTrackShape(),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppPalette.primaryContainer
              : AppPalette.surfaceContainer,
        ),
        checkColor: const WidgetStatePropertyAll(AppPalette.onCyan),
        side: const BorderSide(color: AppPalette.glassStroke, width: 1),
        shape: RoundedRectangleBorder(borderRadius: radii.xsBorder),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: AppPalette.chromePanel,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radii.xlBorder,
          side: const BorderSide(color: AppPalette.glassStroke, width: 1),
        ),
        titleTextStyle: type.sans14Bold.copyWith(
          color: AppPalette.primaryContainer,
        ),
        contentTextStyle: type.mono10.copyWith(color: AppPalette.outline),
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: AppPalette.chromeHeader,
          borderRadius: radii.xsBorder,
          border: Border.all(color: AppPalette.glassStroke),
        ),
        textStyle: type.mono9.copyWith(color: AppPalette.onSurface),
        waitDuration: const Duration(milliseconds: 400),
        showDuration: const Duration(seconds: 3),
      ),

      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: ObsidianNeonTextStyles.titleMedium.copyWith(
          color: AppPalette.onSurface,
        ),
        menuStyle: MenuStyle(
          backgroundColor:
              const WidgetStatePropertyAll(AppPalette.surfaceContainer),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          side: const WidgetStatePropertyAll(
            BorderSide(color: AppPalette.glassStroke, width: 1),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: radii.defaultBorder),
          ),
        ),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: AppPalette.surfaceContainer,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radii.defaultBorder,
          side: const BorderSide(color: AppPalette.glassStroke, width: 1),
        ),
        textStyle: ObsidianNeonTextStyles.titleMedium.copyWith(
          color: AppPalette.onSurface,
        ),
      ),

      // Native text selection on dark glass surfaces.
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: AppPalette.primaryContainer,
        selectionColor: AppPalette.a(AppPalette.primaryContainer, 0.3),
        selectionHandleColor: AppPalette.primaryContainer,
      ),

      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        filled: true,
        fillColor: AppPalette.surfaceContainerLowest,
        hintStyle: type.mono10.copyWith(color: AppPalette.outline),
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        border: const UnderlineInputBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
          borderSide: BorderSide(color: AppPalette.glassStroke, width: 1),
        ),
        enabledBorder: const UnderlineInputBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
          borderSide: BorderSide(color: AppPalette.glassStroke, width: 1),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
          borderSide: BorderSide(color: AppPalette.primaryContainer, width: 1.5),
        ),
      ),

      // ── Workbench ThemeExtensions ─────────────────────────────────────────
      extensions: <ThemeExtension<dynamic>>[
        palette,
        type,
        spacing,
        radii,
        borders,
        shadows,
        durations,
        blur,
        iconSpec,
        ObsidianGlassTheme.standard(),
        ObsidianNeonTypography.standard(),
      ],
    );
  }

  /// System UI overlay (Windows title bar feel) — dark.
  static const SystemUiOverlayStyle systemOverlay = SystemUiOverlayStyle(
    statusBarColor: AppPalette.chromeHeader,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
  );
}

/// Convenience: `context.navTab(NavTabState.active)` etc.
extension ControlStylesX on BuildContext {
  InspectorTabStyle inspectorTab(InspectorTabState s) =>
      InspectorTabStyle.resolve(s);
  NavTabStyle navTab(NavTabState s) => NavTabStyle.resolve(s);
  KerfChipStyle kerfChip(KerfChipState s) => KerfChipStyle.resolve(s);
  SegmentedStyle segmented(SegmentedState s) => SegmentedStyle.resolve(s);
}
