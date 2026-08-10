import 'package:flutter_bloc_project_starter/features/chapter_one/domain/module_models.dart';
import 'package:flutter_bloc_project_starter/features/chapter_one/domain/wallet.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Wallet', () {
    test('grants an idempotent reward', () {
      final Wallet wallet = Wallet();
      expect(wallet.grant(eventId: 'reward', amount: 20), isTrue);
      expect(wallet.grant(eventId: 'reward', amount: 20), isFalse);
      expect(wallet.balance, 20);
    });

    test('prevents purchases with insufficient balance', () {
      final Wallet wallet = Wallet(balance: 10);
      expect(wallet.purchase(eventId: 'module', cost: 20), isFalse);
      expect(wallet.balance, 10);
    });
  });

  test('module must be purchased before installation', () {
    const UpgradeModule module = UpgradeModule.basicQuantitySensor;
    final ModuleInventory inventory = ModuleInventory();
    expect(inventory.install(module), isFalse);
    expect(inventory.purchase(module, inventory.installed), isTrue);
    expect(inventory.install(module), isTrue);
  });
}
