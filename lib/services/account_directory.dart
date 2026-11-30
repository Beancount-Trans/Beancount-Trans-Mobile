import '../core/api_client.dart';
import '../models/reconciliation.dart';

/// 账户展示名：优先描述，描述为空时回退账户路径。
String accountLabel(String account, String? description) {
  final path = account.trim();
  if (path.isEmpty) return '';
  final text = (description ?? '').trim();
  return text.isEmpty ? path : text;
}

/// 账户目录：把账户路径映射为账户描述，移动端界面只展示描述。
class AccountDirectory {
  AccountDirectory._();

  static final AccountDirectory instance = AccountDirectory._();

  final Map<String, String> _descriptions = <String, String>{};
  List<AccountNode> _nodes = const <AccountNode>[];
  bool _loaded = false;
  Future<void>? _loading;
  int _generation = 0;

  /// 账户树节点（已展平），供对账账户选择器复用。
  List<AccountNode> get nodes => _nodes;

  /// 加载并缓存账户树；失败时静默降级，界面回退账户路径。
  Future<void> ensureLoaded() {
    if (_loaded) return Future<void>.value();
    final existing = _loading;
    if (existing != null) return existing;
    final future = _load();
    _loading = future;
    return future.whenComplete(() {
      if (identical(_loading, future)) _loading = null;
    });
  }

  String label(String account) =>
      accountLabel(account, _descriptions[account.trim()]);

  /// 退出登录 / 登录态失效时清空，避免跨用户复用描述。
  void clear() {
    _generation += 1;
    _descriptions.clear();
    _nodes = const <AccountNode>[];
    _loaded = false;
    _loading = null;
  }

  Future<void> _load() async {
    final generation = _generation;
    try {
      final response = await ApiClient.instance.get<Object?>('/account/tree/');
      final data = response.data;
      final roots = data is List
          ? data
                .whereType<Map>()
                .map((e) => AccountNode.fromJson(e.cast<String, Object?>()))
                .toList()
          : <AccountNode>[];
      final nodes = AccountNode.flatTree(roots);
      final descriptions = <String, String>{};
      for (final node in nodes) {
        final path = node.account.trim();
        final description = node.description.trim();
        if (path.isNotEmpty && description.isNotEmpty) {
          descriptions[path] = description;
        }
      }
      if (generation != _generation) return;
      _nodes = nodes;
      _descriptions
        ..clear()
        ..addAll(descriptions);
      _loaded = true;
    } catch (_) {
      // 描述仅用于展示：请求失败时保持空映射，界面继续使用账户路径。
    }
  }
}
