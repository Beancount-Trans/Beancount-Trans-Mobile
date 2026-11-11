import 'package:flutter/material.dart';

/// 品牌 Logo（财见图标）：统一填充方式，供开屏、登录、Copilot 空态复用。
///
/// [lineOnly] 为 true 时去掉深色底块，只保留三条线条；浅色主题下中线条换成
/// 深蓝绿，避免暖白线条在浅色背景上不可见。
class BrandLogo extends StatelessWidget {
  const BrandLogo({
    super.key,
    required this.size,
    this.lineOnly = false,
    this.semanticLabel = '财见',
  });

  final double size;
  final bool lineOnly;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final asset = lineOnly
        ? (dark
              ? 'assets/images/logo_lines_dark.png'
              : 'assets/images/logo_lines_light.png')
        : 'assets/images/logo.png';
    final image = Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: semanticLabel,
    );
    if (lineOnly) return image;
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.22),
      child: image,
    );
  }
}
