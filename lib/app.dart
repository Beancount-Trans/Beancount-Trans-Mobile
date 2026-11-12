import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'core/route_observer.dart';
import 'pages/assistant/assistant_chat_page.dart';
import 'pages/login_page.dart';
import 'pages/splash_page.dart';
import 'services/update_service.dart';
import 'state/auth_store.dart';
import 'state/theme_store.dart';
import 'theme/product_colors.dart';
import 'widgets/update_dialog.dart';

/// 品牌主色：财见深钢蓝（规范 action-600）。
const Color _brandSeed = Color(0xFF1B5079);

/// 应用根组件：亮/暗主题由 [ThemeStore] 的外观偏好决定。
class BeancountTransApp extends StatelessWidget {
  const BeancountTransApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: ThemeStore.instance,
      builder: (context, _) => MaterialApp(
        title: '财见',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(Brightness.light),
        darkTheme: _buildTheme(Brightness.dark),
        themeMode: ThemeStore.instance.mode,
        home: const UpdateGate(child: AuthGate()),
        navigatorObservers: [routeObserver],
      ),
    );
  }

  static ThemeData _buildTheme(Brightness brightness) {
    final bool isLight = brightness == Brightness.light;
    // fromSeed 只生成 tonal 基线，随后按规范逐项覆盖，避免派生出规范外的色。
    final ColorScheme base = ColorScheme.fromSeed(
      seedColor: _brandSeed,
      brightness: brightness,
    );
    final ColorScheme scheme = isLight
        ? base.copyWith(
            primary: const Color(0xFF1B5079),
            onPrimary: const Color(0xFFF7F6F2),
            primaryContainer: const Color(0xFFDCE8F2),
            onPrimaryContainer: const Color(0xFF123A5A),
            secondary: const Color(0xFF5A666D),
            onSecondary: const Color(0xFFF7F6F2),
            secondaryContainer: const Color(0xFFEFEEE8),
            onSecondaryContainer: const Color(0xFF2B3338),
            tertiary: const Color(0xFF5A666D),
            onTertiary: const Color(0xFFF7F6F2),
            tertiaryContainer: const Color(0xFFEFEEE8),
            onTertiaryContainer: const Color(0xFF2B3338),
            error: const Color(0xFFA3342B),
            onError: const Color(0xFFF7F6F2),
            errorContainer: const Color(0xFFF6E3E0),
            onErrorContainer: const Color(0xFF74231C),
            surface: const Color(0xFFF7F6F2),
            onSurface: const Color(0xFF14181A),
            surfaceContainer: const Color(0xFFFCFBF8),
            surfaceContainerHighest: const Color(0xFFEFEEE8),
            onSurfaceVariant: const Color(0xFF5A666D),
            outline: const Color(0xFF8C8A80),
            outlineVariant: const Color(0xFFE2E0D8),
          )
        : base.copyWith(
            primary: const Color(0xFF6FA3CB),
            onPrimary: const Color(0xFF0E1215),
            primaryContainer: const Color(0xFF17293A),
            onPrimaryContainer: const Color(0xFFC7DCEB),
            secondary: const Color(0xFFC9D0D4),
            onSecondary: const Color(0xFF0E1215),
            secondaryContainer: const Color(0xFF1E2428),
            onSecondaryContainer: const Color(0xFFE6EAEC),
            tertiary: const Color(0xFFC9D0D4),
            onTertiary: const Color(0xFF0E1215),
            tertiaryContainer: const Color(0xFF1E2428),
            onTertiaryContainer: const Color(0xFFE6EAEC),
            error: const Color(0xFFE58F88),
            onError: const Color(0xFF0E1215),
            errorContainer: const Color(0xFF361411),
            onErrorContainer: const Color(0xFFF0B7B1),
            surface: const Color(0xFF0E1215),
            onSurface: const Color(0xFFE6EAEC),
            surfaceContainer: const Color(0xFF14181A),
            surfaceContainerHighest: const Color(0xFF1E2428),
            onSurfaceVariant: const Color(0xFFC9D0D4),
            outline: const Color(0xFF5A666D),
            outlineVariant: const Color(0xFF2B3338),
          );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      extensions: <ThemeExtension<dynamic>>[
        isLight ? ProductColors.light : ProductColors.dark,
      ],
      // 顶栏固定用页面底色：Material 3 在内容滚到 AppBar 下方时会直接把背景换成
      // surfaceContainer（与 elevation 无关，scrolledUnderElevation=0 拦不住），
      // 表现为「下拉变色」。显式指定 backgroundColor 后，静止与滚动两种状态都用
      // 同一个颜色，长截图拼接时顶部区域也就稳定了。
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}

/// 认证门：启动中 → 启动页；未登录 → 登录页；已登录 → Copilot 对话页。
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AuthStore.instance,
      builder: (context, _) {
        switch (AuthStore.instance.status) {
          case AuthStatus.unknown:
            return const SplashPage();
          case AuthStatus.loggedOut:
            return const LoginPage();
          case AuthStatus.loggedIn:
            return const AssistantChatPage();
        }
      },
    );
  }
}

/// 启动后自动检查更新：等启动页结束（登录态不再是 unknown）再检查，
/// 避免更新弹窗盖在启动页上；整个进程只检查一次，失败静默忽略。
class UpdateGate extends StatefulWidget {
  const UpdateGate({super.key, required this.child});

  final Widget child;

  @override
  State<UpdateGate> createState() => _UpdateGateState();
}

class _UpdateGateState extends State<UpdateGate> {
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    AuthStore.instance.addListener(_maybeCheck);
  }

  @override
  void dispose() {
    AuthStore.instance.removeListener(_maybeCheck);
    super.dispose();
  }

  void _maybeCheck() {
    // 调试构建的构建号取自 pubspec，通常落后于线上滚动构建，必然提示更新；
    // 本地开发不自动检查，仍可在「我的」页手动检查。
    if (kDebugMode) return;
    if (_checked || AuthStore.instance.status == AuthStatus.unknown) return;
    _checked = true;
    AuthStore.instance.removeListener(_maybeCheck);
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  Future<void> _check() async {
    if (!mounted) return;
    try {
      final info = await UpdateService.instance.checkForUpdate();
      if (info == null || !mounted) return;
      // 用户点过「稍后」的版本不再自动提醒（手动检查不受此限制）
      if (await UpdateService.instance.isVersionSkipped(info.latestBuild)) {
        return;
      }
      if (!mounted) return;
      await showUpdateDialog(context, info);
    } catch (error) {
      debugPrint('检查更新失败：$error');
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
