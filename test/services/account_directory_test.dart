import 'package:beancount_trans/models/reconciliation.dart';
import 'package:beancount_trans/services/account_directory.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('accountLabel', () {
    test('有描述时返回描述', () {
      expect(accountLabel('Assets:Savings:Bank:ICBC', '工行储蓄卡'), '工行储蓄卡');
    });

    test('描述为空或缺失时回退账户路径', () {
      expect(accountLabel('Expenses:Other', ''), 'Expenses:Other');
      expect(accountLabel('Expenses:Other', null), 'Expenses:Other');
      expect(accountLabel('Expenses:Other', '   '), 'Expenses:Other');
    });

    test('账户为空时返回空字符串', () {
      expect(accountLabel('', '任意描述'), '');
      expect(accountLabel('  ', '任意描述'), '');
    });
  });

  group('AccountNode', () {
    test('解析 description 并保留子节点描述', () {
      final node = AccountNode.fromJson(<String, Object?>{
        'id': 1,
        'account': 'Assets:Savings:Bank',
        'account_type': '资产账户',
        'description': '储蓄卡',
        'enable': true,
        'children': <Object?>[
          <String, Object?>{
            'id': 2,
            'account': 'Assets:Savings:Bank:ICBC',
            'account_type': '资产账户',
            'description': '工行储蓄卡',
            'enable': true,
          },
        ],
      });

      expect(node.description, '储蓄卡');

      final flat = AccountNode.flatTree(<AccountNode>[node]);
      expect(flat.map((e) => e.account).toList(), <String>[
        'Assets:Savings:Bank',
        'Assets:Savings:Bank:ICBC',
      ]);
      expect(flat.last.description, '工行储蓄卡');
    });
  });
}
