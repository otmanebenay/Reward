import 'package:flutter/material.dart';

@immutable
class RewardPalette extends ThemeExtension<RewardPalette> {
  const RewardPalette({
    required this.background, required this.surface, required this.selected,
    required this.primary, required this.onPrimary, required this.text,
    required this.muted, required this.reward, required this.success,
    required this.reserved, required this.error, required this.outline,
  });

  final Color background, surface, selected, primary, onPrimary, text;
  final Color muted, reward, success, reserved, error, outline;

  @override
  RewardPalette copyWith({
    Color? background, Color? surface, Color? selected, Color? primary,
    Color? onPrimary, Color? text, Color? muted, Color? reward,
    Color? success, Color? reserved, Color? error, Color? outline,
  }) => RewardPalette(
    background: background ?? this.background, surface: surface ?? this.surface,
    selected: selected ?? this.selected, primary: primary ?? this.primary,
    onPrimary: onPrimary ?? this.onPrimary, text: text ?? this.text,
    muted: muted ?? this.muted, reward: reward ?? this.reward,
    success: success ?? this.success, reserved: reserved ?? this.reserved,
    error: error ?? this.error, outline: outline ?? this.outline,
  );

  @override
  RewardPalette lerp(ThemeExtension<RewardPalette>? other, double t) {
    if (other is! RewardPalette) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return RewardPalette(
      background: mix(background, other.background), surface: mix(surface, other.surface),
      selected: mix(selected, other.selected), primary: mix(primary, other.primary),
      onPrimary: mix(onPrimary, other.onPrimary), text: mix(text, other.text),
      muted: mix(muted, other.muted), reward: mix(reward, other.reward),
      success: mix(success, other.success), reserved: mix(reserved, other.reserved),
      error: mix(error, other.error), outline: mix(outline, other.outline),
    );
  }
}
