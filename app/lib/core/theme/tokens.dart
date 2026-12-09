import 'package:flutter/material.dart';

/// Palette "Torneio": professional fishing gear. Navy and off-white as the
/// base, aqua for actions, light green for live status, gold for records.
/// See docs/DESIGN.md.
abstract final class PiscatioColors {
  static const navy = Color(0xFF0E2340);
  static const navy2 = Color(0xFF16304F);
  static const navy3 = Color(0xFF1F3B5E);
  static const aqua = Color(0xFF1FA3A0);

  /// Aqua dark enough for text on off-white.
  static const aquaInk = Color(0xFF0D706E);
  static const lime = Color(0xFFA9DC74);
  static const gold = Color(0xFFD9A62E);
  static const offWhite = Color(0xFFF6F4EE);
  static const sand = Color(0xFFE9E6DC);
  static const sandStrong = Color(0xFFDAD6CA);
  static const slate = Color(0xFF5B6B82);
  static const slateOnDark = Color(0xFFA9B8CC);

  /// The red of the fishing float, only in the brand mark.
  static const float = Color(0xFFE4262C);
  static const paper = Color(0xFFFFFFFF);
  static const errorLight = Color(0xFF9E1B1B);
  static const errorDark = Color(0xFFFFB4A8);
}

/// Radii follow hierarchy instead of one value everywhere.
abstract final class PiscatioRadii {
  static const slab = 24.0;
  static const sheet = 28.0;
  static const field = 14.0;
  static const thumb = 10.0;
  static const button = 16.0;
}

abstract final class PiscatioSizes {
  /// Minimum touch target for wet hands.
  static const minTouch = 56.0;

  /// Height of the primary action slab (Start trip, + Catch).
  static const actionSlab = 76.0;

  /// Horizontal page gutter.
  static const gutter = 20.0;
}

abstract final class PiscatioFonts {
  static const text = 'Archivo';
  static const expanded = 'ArchivoExpanded';
  static const condensed = 'ArchivoCondensed';

  /// Big numbers and headlines: tall and narrow, like a tournament board.
  static const display = 'BigShoulders';

  /// Typewriter face, only for the specimen-tag card (it is the metaphor).
  static const typed = 'CourierPrime';

  /// The wordmark: a heavy retro italic, like old lure packaging. Only for
  /// the name "Piscatio".
  static const brand = 'Shrikhand';
}

/// Semantic colors that Material's ColorScheme has no slot for.
@immutable
class PiscatioPalette extends ThemeExtension<PiscatioPalette> {
  const PiscatioPalette({
    required this.muted,
    required this.accentText,
    required this.record,
    required this.onRecord,
    required this.rule,
    required this.ruleStrong,
  });

  /// Secondary text.
  final Color muted;

  /// Accent used as text/icon color (darker on light for contrast).
  final Color accentText;

  /// Personal records and achievements.
  final Color record;
  final Color onRecord;

  /// Ruler ticks and quiet separators.
  final Color rule;
  final Color ruleStrong;

  static const light = PiscatioPalette(
    muted: PiscatioColors.slate,
    accentText: PiscatioColors.aquaInk,
    record: PiscatioColors.gold,
    onRecord: PiscatioColors.navy,
    rule: PiscatioColors.sandStrong,
    ruleStrong: PiscatioColors.slate,
  );

  static const dark = PiscatioPalette(
    muted: PiscatioColors.slateOnDark,
    accentText: PiscatioColors.aqua,
    record: PiscatioColors.gold,
    onRecord: PiscatioColors.navy,
    rule: PiscatioColors.navy3,
    ruleStrong: PiscatioColors.slateOnDark,
  );

  @override
  PiscatioPalette copyWith({
    Color? muted,
    Color? accentText,
    Color? record,
    Color? onRecord,
    Color? rule,
    Color? ruleStrong,
  }) => PiscatioPalette(
    muted: muted ?? this.muted,
    accentText: accentText ?? this.accentText,
    record: record ?? this.record,
    onRecord: onRecord ?? this.onRecord,
    rule: rule ?? this.rule,
    ruleStrong: ruleStrong ?? this.ruleStrong,
  );

  @override
  PiscatioPalette lerp(PiscatioPalette? other, double t) {
    if (other == null) return this;
    return PiscatioPalette(
      muted: Color.lerp(muted, other.muted, t)!,
      accentText: Color.lerp(accentText, other.accentText, t)!,
      record: Color.lerp(record, other.record, t)!,
      onRecord: Color.lerp(onRecord, other.onRecord, t)!,
      rule: Color.lerp(rule, other.rule, t)!,
      ruleStrong: Color.lerp(ruleStrong, other.ruleStrong, t)!,
    );
  }
}

extension PiscatioThemeX on BuildContext {
  PiscatioPalette get palette => Theme.of(this).extension<PiscatioPalette>()!;
}
