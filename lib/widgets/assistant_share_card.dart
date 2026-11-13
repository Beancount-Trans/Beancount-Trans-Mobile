import 'package:flutter/material.dart';

import '../theme/product_colors.dart';
import 'brand_logo.dart';
import 'markdown_content.dart';

/// 单轮分享内容：一问一答（对齐 Web 端 `AssistantShareTurn`）。
class AssistantShareTurn {
  const AssistantShareTurn({
    required this.userMessage,
    required this.assistantContent,
  });

  final String userMessage;
  final String assistantContent;
}

/// 分享图最多包含的对话轮数（对齐 Web 端 `MAX_SHARE_TURNS`）。
const int kMaxShareTurns = 10;

/// 分享卡片固定宽度（对齐 Web 端 `AssistantShareCard.vue` 的 `640px`）。
const double kAssistantShareCardWidth = 640;

const Color _kTextPrimary = ShareColors.text;
const Color _kTextFaint = ShareColors.textTertiary;
const Color _kAccent = ShareColors.accent;

/// 分享长图卡片：结构、配色与文案对齐 Web 端 `AssistantShareCard.vue`。
///
/// 固定浅色且不使用系统字体缩放：分享图不随 App 深色主题变化，保证同一批对话
/// 在不同设备上输出一致。
class AssistantShareCard extends StatelessWidget {
  const AssistantShareCard({super.key, required this.turns});

  final List<AssistantShareTurn> turns;

  @override
  Widget build(BuildContext context) {
    final lightTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _kAccent,
        brightness: Brightness.light,
      ),
    );

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.noScaling),
      child: Theme(
        data: lightTheme,
        child: Material(
          color: ShareColors.background,
          child: SizedBox(
            width: kAssistantShareCardWidth,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  for (var i = 0; i < turns.length; i += 1) ...[
                    if (i > 0) const SizedBox(height: 24),
                    _buildTurn(i),
                  ],
                  _buildFooter(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return const Padding(
      padding: EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          BrandLogo(size: 32, lineOnly: true),
          SizedBox(width: 10),
          Text(
            '财见',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: _kTextPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTurn(int index) {
    final turn = turns[index];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerRight,
          child: Container(
            constraints: const BoxConstraints(
              maxWidth: kAssistantShareCardWidth * 0.78,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: ShareColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              turn.userMessage.trim(),
              style: const TextStyle(
                fontSize: 14,
                height: 1.6,
                color: _kTextPrimary,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        MarkdownContent(
          content: turn.assistantContent,
          selectable: false,
          // 分享图不可滚动：表格收缩到卡片宽度内并换行，避免右侧内容被裁掉。
          fitTableWidth: true,
          baseStyle: const TextStyle(
            fontSize: 14,
            height: 1.6,
            color: _kTextPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '隐私提示：本图可能包含个人账本信息，请勿随意分享。',
            style: TextStyle(fontSize: 12, height: 1.5, color: _kTextFaint),
          ),
          const SizedBox(height: 6),
          const Text(
            '以上内容由 AI 生成，仅供参考，请注意甄别。',
            style: TextStyle(fontSize: 12, height: 1.5, color: _kTextFaint),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              _shareDate(),
              style: const TextStyle(fontSize: 12, color: _kTextFaint),
            ),
          ),
        ],
      ),
    );
  }

  /// 日期文案与 Web 端 `toLocaleDateString('zh-CN', { year, month: 'long', day })` 一致。
  String _shareDate() {
    final now = DateTime.now();
    return '${now.year}年${now.month}月${now.day}日';
  }
}
