import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

/// ---------------------------------------------------------------------------
/// AppIconSpec — Material Symbols variation axes for the workbench.
///
/// The source pins every icon via CSS:
///   `.material-symbols-outlined { font-variation-settings:
///    'FILL' 0, 'wght' 400, 'GRAD' 0, 'opsz' 20; }`
/// so all icons share one fixed axis configuration (color comes from theme).
/// ---------------------------------------------------------------------------
@immutable
class AppIconSpec extends ThemeExtension<AppIconSpec> {
  const AppIconSpec();

  /// `'FILL' 0`
  double get fill => 0;

  /// `'wght' 400`
  double get weight => 400;

  /// `'GRAD' 0`
  double get grade => 0;

  /// `'opsz' 20`
  double get opticalSize => 20;

  // ── Sizes used in the source (`text-[Npx]` on icon spans) ─────────────────
  double get size12 => 12;
  double get size13 => 13;
  double get size14 => 14;
  double get size15 => 15;
  double get size16 => 16;
  double get size17 => 17;
  double get size18 => 18;
  double get size19 => 19;
  double get size20 => 20;
  double get size28 => 28;

  /// Builds an [Icon] with the pinned variation axes.
  Icon call(IconData icon, {double? size, Color? color}) => Icon(
    icon,
    size: size,
    color: color,
    fill: fill,
    weight: weight,
    grade: grade,
    opticalSize: opticalSize,
  );

  @override
  AppIconSpec copyWith() => const AppIconSpec();

  @override
  AppIconSpec lerp(AppIconSpec? other, double t) => const AppIconSpec();
}

extension AppIconSpecX on BuildContext {
  AppIconSpec get icons => Theme.of(this).extension<AppIconSpec>()!;
}

/// The 41 Material Symbols ligatures used by the source, as a typed registry.
/// (Kept in the theme layer so icon references stay centralized.)
abstract class WorkbenchSymbols {
  static const accountTree = Symbols.account_tree;
  static const air = Symbols.air;
  static const backspace = Symbols.backspace;
  static const checkCircle = Symbols.check_circle;
  static const chevronLeft = Symbols.chevron_left;
  static const close = Symbols.close;
  static const code = Symbols.code;
  static const colorize = Symbols.colorize;
  static const contentCut = Symbols.content_cut;
  static const controlCamera = Symbols.control_camera;
  static const dockToRight = Symbols.dock_to_right;
  static const expandMore = Symbols.expand_more;
  static const fileDownload = Symbols.file_download;
  static const filterCenterFocus = Symbols.filter_center_focus;
  static const fitScreen = Symbols.fit_screen;
  static const grid4x4 = Symbols.grid_4x4;
  static const gridView = Symbols.grid_view;
  static const inventory2 = Symbols.inventory_2;
  static const layers = Symbols.layers;
  static const lock = Symbols.lock;
  static const myLocation = Symbols.my_location;
  static const nearMe = Symbols.near_me;
  static const panTool = Symbols.pan_tool;
  static const pause = Symbols.pause;
  static const person = Symbols.person;
  static const pictureAsPdf = Symbols.picture_as_pdf;
  static const playArrow = Symbols.play_arrow;
  static const playCircle = Symbols.play_circle;
  static const playlistRemove = Symbols.playlist_remove;
  static const precisionManufacturing = Symbols.precision_manufacturing;
  static const refresh = Symbols.refresh;
  static const rotateRight = Symbols.rotate_right;
  static const safetyDivider = Symbols.safety_divider;
  static const speed = Symbols.speed;
  static const splitscreen = Symbols.splitscreen;
  static const squareFoot = Symbols.square_foot;
  static const straighten = Symbols.straighten;
  static const terminal = Symbols.terminal;
  static const tune = Symbols.tune;
  static const verified = Symbols.verified;
  static const waterDrop = Symbols.water_drop;
}
