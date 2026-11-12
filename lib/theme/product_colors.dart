import 'package:flutter/material.dart';

/// 财见产品色中 Material 3 槽位之外的语义色与图表色。
///
/// 真源：《财见产品色规范》§2.3 / §3。状态芯片只从这里取色，
/// 不再读 `secondaryContainer` / `tertiaryContainer`。
@immutable
class ProductColors extends ThemeExtension<ProductColors> {
  const ProductColors({
    required this.statusNeutral,
    required this.onStatusNeutral,
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.danger,
    required this.dangerContainer,
    required this.onDangerContainer,
    required this.chart1,
    required this.chart2,
    required this.chart3,
    required this.chart4,
  });

  final Color statusNeutral;
  final Color onStatusNeutral;
  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color danger;
  final Color dangerContainer;
  final Color onDangerContainer;
  final Color chart1;
  final Color chart2;
  final Color chart3;
  final Color chart4;

  static const ProductColors light = ProductColors(
    statusNeutral: Color(0xFFEFEEE8),
    onStatusNeutral: Color(0xFF5A666D),
    success: Color(0xFF1B7A4B),
    successContainer: Color(0xFFE3F1E9),
    onSuccessContainer: Color(0xFF145636),
    warning: Color(0xFF8A5A12),
    warningContainer: Color(0xFFF6EBD8),
    onWarningContainer: Color(0xFF5E3C08),
    danger: Color(0xFFA3342B),
    dangerContainer: Color(0xFFF6E3E0),
    onDangerContainer: Color(0xFF74231C),
    chart1: Color(0xFF1E5A8A),
    chart2: Color(0xFF2B3338),
    chart3: Color(0xFF5A666D),
    chart4: Color(0xFF7A868D),
  );

  static const ProductColors dark = ProductColors(
    statusNeutral: Color(0xFF1E2428),
    onStatusNeutral: Color(0xFFC9D0D4),
    success: Color(0xFF62C08E),
    successContainer: Color(0xFF16301F),
    onSuccessContainer: Color(0xFF9FD9B8),
    warning: Color(0xFFE3AE5A),
    warningContainer: Color(0xFF33240B),
    onWarningContainer: Color(0xFFEBC98F),
    danger: Color(0xFFE58F88),
    dangerContainer: Color(0xFF361411),
    onDangerContainer: Color(0xFFF0B7B1),
    chart1: Color(0xFF6FA3CB),
    chart2: Color(0xFFC9D0D4),
    chart3: Color(0xFFA3ADB3),
    chart4: Color(0xFF7A868D),
  );

  @override
  ProductColors copyWith({
    Color? statusNeutral,
    Color? onStatusNeutral,
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? danger,
    Color? dangerContainer,
    Color? onDangerContainer,
    Color? chart1,
    Color? chart2,
    Color? chart3,
    Color? chart4,
  }) {
    return ProductColors(
      statusNeutral: statusNeutral ?? this.statusNeutral,
      onStatusNeutral: onStatusNeutral ?? this.onStatusNeutral,
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      danger: danger ?? this.danger,
      dangerContainer: dangerContainer ?? this.dangerContainer,
      onDangerContainer: onDangerContainer ?? this.onDangerContainer,
      chart1: chart1 ?? this.chart1,
      chart2: chart2 ?? this.chart2,
      chart3: chart3 ?? this.chart3,
      chart4: chart4 ?? this.chart4,
    );
  }

  @override
  ProductColors lerp(ThemeExtension<ProductColors>? other, double t) {
    if (other is! ProductColors) return this;
    return ProductColors(
      statusNeutral: Color.lerp(statusNeutral, other.statusNeutral, t)!,
      onStatusNeutral: Color.lerp(onStatusNeutral, other.onStatusNeutral, t)!,
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(successContainer, other.successContainer, t)!,
      onSuccessContainer:
          Color.lerp(onSuccessContainer, other.onSuccessContainer, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(warningContainer, other.warningContainer, t)!,
      onWarningContainer:
          Color.lerp(onWarningContainer, other.onWarningContainer, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerContainer: Color.lerp(dangerContainer, other.dangerContainer, t)!,
      onDangerContainer:
          Color.lerp(onDangerContainer, other.onDangerContainer, t)!,
      chart1: Color.lerp(chart1, other.chart1, t)!,
      chart2: Color.lerp(chart2, other.chart2, t)!,
      chart3: Color.lerp(chart3, other.chart3, t)!,
      chart4: Color.lerp(chart4, other.chart4, t)!,
    );
  }
}

/// 分享卡固定亮色（不跟随暗色主题）。
class ShareColors {
  const ShareColors._();

  static const background = Color(0xFFFCFBF8);
  static const text = Color(0xFF14181A);
  static const textSecondary = Color(0xFF5A666D);
  static const textTertiary = Color(0xFF7A868D);
  static const border = Color(0xFFE2E0D8);
  static const accent = Color(0xFF1B5079);
  static const surface = Color(0xFFF7F6F2);
}
