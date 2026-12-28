import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_database.dart';

/// Page colours in the reader.
enum ReaderPaper {
  white('White', Color(0xFFFFFFFF), Color(0xFF1B1F1D)),
  sepia('Sepia', Color(0xFFF1E5CC), Color(0xFF3B2F1E)),
  dusk('Dusk', Color(0xFF2B312E), Color(0xFFD5DBD7)),
  night('Night', Color(0xFF0B0D0C), Color(0xFFB4BCB7));

  const ReaderPaper(this.label, this.background, this.ink);
  final String label;
  final Color background;
  final Color ink;

  bool get isDark => index >= dusk.index;
}

enum ReaderFont {
  literata('Literata', 'Literata'),
  figtree('Figtree', 'Figtree'),
  hyperlegible('Hyperlegible', 'AtkinsonHyperlegible');

  const ReaderFont(this.label, this.family);
  final String label;
  final String family;
}

class Settings {
  const Settings({
    this.themeMode = ThemeMode.system,
    this.dailyGoal = 15,
    this.onboarded = false,
    this.paper,
    this.font = ReaderFont.literata,
    this.fontSize = 19,
    this.lineHeight = 1.6,
    this.paged = true,
  });

  final ThemeMode themeMode;

  /// Minutes of reading a day.
  final int dailyGoal;
  final bool onboarded;

  /// Null follows the app theme.
  final ReaderPaper? paper;
  final ReaderFont font;
  final double fontSize;
  final double lineHeight;

  /// Turn pages, rather than scroll through each chapter.
  final bool paged;

  static const minFontSize = 14.0;
  static const maxFontSize = 32.0;

  Settings copyWith({
    ThemeMode? themeMode,
    int? dailyGoal,
    bool? onboarded,
    ReaderPaper? paper,
    ReaderFont? font,
    double? fontSize,
    double? lineHeight,
    bool? paged,
  }) => Settings(
    themeMode: themeMode ?? this.themeMode,
    dailyGoal: dailyGoal ?? this.dailyGoal,
    onboarded: onboarded ?? this.onboarded,
    paper: paper ?? this.paper,
    font: font ?? this.font,
    fontSize: fontSize ?? this.fontSize,
    lineHeight: lineHeight ?? this.lineHeight,
    paged: paged ?? this.paged,
  );
}

T? _at<T>(List<T> values, int? index) =>
    index == null || index < 0 || index >= values.length ? null : values[index];

/// Device preferences. Loaded synchronously, so there is no theme flash.
class SettingsNotifier extends Notifier<Settings> {
  static const _theme = 'booknest_theme_mode';
  static const _goal = 'daily_goal';
  static const _onboarded = 'onboarding_complete';
  static const _paper = 'reader_paper';
  static const _font = 'reader_font';
  static const _size = 'reader_font_size';
  static const _line = 'reader_line_height';
  static const _paged = 'reader_paged';

  @override
  Settings build() {
    final p = ref.watch(sharedPreferencesProvider);
    return Settings(
      themeMode: _at(ThemeMode.values, p.getInt(_theme)) ?? ThemeMode.system,
      dailyGoal: p.getInt(_goal) ?? 15,
      onboarded: p.getBool(_onboarded) ?? false,
      paper: _at(ReaderPaper.values, p.getInt(_paper)),
      font: _at(ReaderFont.values, p.getInt(_font)) ?? ReaderFont.literata,
      fontSize: p.getDouble(_size) ?? 19,
      lineHeight: p.getDouble(_line) ?? 1.6,
      paged: p.getBool(_paged) ?? true,
    );
  }

  Future<void> update(Settings Function(Settings) change) async {
    final s = state = change(state);
    final p = ref.read(sharedPreferencesProvider);
    await p.setInt(_theme, s.themeMode.index);
    await p.setInt(_goal, s.dailyGoal);
    await p.setBool(_onboarded, s.onboarded);
    if (s.paper != null) await p.setInt(_paper, s.paper!.index);
    await p.setInt(_font, s.font.index);
    await p.setDouble(_size, s.fontSize);
    await p.setDouble(_line, s.lineHeight);
    await p.setBool(_paged, s.paged);
  }
}

final settingsProvider = NotifierProvider<SettingsNotifier, Settings>(
  SettingsNotifier.new,
);
