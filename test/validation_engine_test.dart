import 'package:flutter_test/flutter_test.dart';
import 'package:keyventory/data/app_database.dart';
import 'package:keyventory/domain/validation_engine.dart';
import 'package:keyventory/domain/validation_result.dart';

Component _component(int id, String category) => Component(
      id: id,
      name: '$category $id',
      manufacturer: 'Test',
      category: category,
      ownershipStatus: 'user-owned',
      quantity: 1,
      createdAt: DateTime(2026),
    );

ComponentSpec _spec(int componentId, String key, String value) => ComponentSpec(
      id: 0,
      componentId: componentId,
      specKey: key,
      specValue: value,
    );

CompatibilityRule _rule(
  String categoryA,
  String categoryB,
  String keyA,
  String keyB,
) =>
    CompatibilityRule(
      id: 0,
      categoryA: categoryA,
      categoryB: categoryB,
      specKeyA: keyA,
      specKeyB: keyB,
      operator: 'equals',
    );

void main() {
  final technologyRule = _rule('PCB', 'Switch', 'technology', 'technology');

  test('TC_03: matching technology is compatible', () {
    final results = validateBuild(
      components: [_component(1, 'PCB'), _component(2, 'Switch')],
      allSpecs: [
        _spec(1, 'technology', 'MX (Mechanical)'),
        _spec(2, 'technology', 'MX (Mechanical)'),
      ],
      rules: [technologyRule],
    );

    final switchResult = results.firstWhere((r) => r.componentId == 2);
    expect(switchResult.status, CompatibilityStatus.compatible);
  });

  test('TC_04: mismatched technology is incompatible, with an explanation', () {
    final results = validateBuild(
      components: [_component(1, 'PCB'), _component(2, 'Switch')],
      allSpecs: [
        _spec(1, 'technology', 'MX (Mechanical)'),
        _spec(2, 'technology', 'ALPS'),
      ],
      rules: [technologyRule],
    );

    final switchResult = results.firstWhere((r) => r.componentId == 2);
    expect(switchResult.status, CompatibilityStatus.incompatible);
    expect(switchResult.message, contains('does not fit'));
  });

  test('a missing spec results in partial compatibility', () {
    final results = validateBuild(
      components: [_component(1, 'PCB'), _component(2, 'Switch')],
      allSpecs: [
        _spec(1, 'technology', 'MX (Mechanical)'),
        // the switch has no technology spec at all
      ],
      rules: [technologyRule],
    );

    final switchResult = results.firstWhere((r) => r.componentId == 2);
    expect(switchResult.status, CompatibilityStatus.partial);
  });

  test('a component with no applicable rules is compatible by default', () {
    final results = validateBuild(
      components: [_component(1, 'Cable')],
      allSpecs: [],
      rules: [technologyRule],
    );

    expect(results.single.status, CompatibilityStatus.compatible);
  });
}