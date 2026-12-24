import 'package:flutter_test/flutter_test.dart';
import 'package:keyventory/data/app_database.dart';
import 'package:keyventory/domain/spec_field_config.dart';
import 'package:keyventory/domain/validation_engine.dart';
import 'package:keyventory/domain/validation_result.dart';
import 'package:keyventory/domain/component_categories.dart';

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
  String a,
  String b,
  String keyA,
  String keyB, {
  String? skipIfPresent,
  String? onlyWhenValueA,
  String? requiredValueB,
}) => CompatibilityRule(
  id: 0,
  categoryA: a,
  categoryB: b,
  specKeyA: keyA,
  specKeyB: keyB,
  operator: 'equals',
  skipIfPresent: skipIfPresent,
  onlyWhenValueA: onlyWhenValueA,
  requiredValueB: requiredValueB,
);

CompatibilityStatus _statusOf(List<ValidationResult> results, int id) =>
    results.firstWhere((r) => r.componentId == id).status;

void main() {
  final outlineRule = _rule('PCB', 'Case', 'pcb_outline', 'pcb_outline');

    // pcb is id 1, case is id 2, both say included with kit, kits can be null
  List<ValidationResult> kitCheck(String? pcbKit, String? caseKit) {
    return validateBuild(
      components: [_component(1, 'PCB'), _component(2, 'Case')],
      allSpecs: [
        _spec(1, 'pcb_outline', proprietaryKit),
        _spec(2, 'pcb_outline', proprietaryKit),
        if (pcbKit != null) _spec(1, 'kit', pcbKit),
        if (caseKit != null) _spec(2, 'kit', caseKit),
      ],
      rules: [outlineRule],
    );
  }

    // pcb is id 1, the other part is id 2, both carry the same spec key
  CompatibilityStatus pairStatus(
    String otherCategory,
    String key,
    String pcbValue,
    String otherValue, {
    String? pcbKit,
    String? otherKit,
  }) {
    final results = validateBuild(
      components: [_component(1, 'PCB'), _component(2, otherCategory)],
      allSpecs: [
        _spec(1, key, pcbValue),
        _spec(2, key, otherValue),
        if (pcbKit != null) _spec(1, 'kit', pcbKit),
        if (otherKit != null) _spec(2, 'kit', otherKit),
      ],
      rules: [_rule('PCB', otherCategory, key, key)],
    );
    return _statusOf(results, 2);
  }

  // the two stabilizer rules from the seed
  final stabilizerRules = [
    _rule(
      'Stabilizer',
      'PCB',
      'stabilizer_mount',
      'stabilizer_support',
      onlyWhenValueA: 'PCB-mount',
      requiredValueB: 'Yes',
    ),
    _rule(
      'Stabilizer',
      'Plate',
      'stabilizer_mount',
      'stabilizer_support',
      onlyWhenValueA: 'Plate-mount',
      requiredValueB: 'Yes',
    ),
  ];

  // pcb is id 1, plate is id 2, stabilizer is id 3, null means not set
  CompatibilityStatus stabilizerStatus({
    String? mount,
    String? pcbSupport,
    String? plateSupport,
  }) {
    final results = validateBuild(
      components: [
        _component(1, 'PCB'),
        _component(2, 'Plate'),
        _component(3, 'Stabilizer'),
      ],
      allSpecs: [
        if (pcbSupport != null) _spec(1, 'stabilizer_support', pcbSupport),
        if (plateSupport != null) _spec(2, 'stabilizer_support', plateSupport),
        if (mount != null) _spec(3, 'stabilizer_mount', mount),
      ],
      rules: stabilizerRules,
    );
    return _statusOf(results, 3);
  }

  List<ValidationResult> outlineCheck(String pcbValue, String caseValue) {
    return validateBuild(
      components: [_component(1, 'PCB'), _component(2, 'Case')],
      allSpecs: [
        _spec(1, 'pcb_outline', pcbValue),
        _spec(2, 'pcb_outline', caseValue),
      ],
      rules: [outlineRule],
    );
  }

    test('proprietary kit part next to a non kit value is incompatible', () {
    expect(
      _statusOf(outlineCheck(proprietaryKit, 'Outline B'), 2),
      CompatibilityStatus.incompatible,
    );
    expect(
      _statusOf(outlineCheck(proprietaryManual, proprietaryKit), 2),
      CompatibilityStatus.incompatible,
    );
  });

    test('universal kit part next to a non kit value is a manual check', () {
    expect(
      _statusOf(outlineCheck(universalKit, 'Outline B'), 2),
      CompatibilityStatus.manualCheck,
    );
    expect(
      _statusOf(outlineCheck(universalKit, proprietaryManual), 2),
      CompatibilityStatus.manualCheck,
    );
  });

  test('plain universal or proprietary needs a manual check', () {
    expect(
      _statusOf(outlineCheck(universalManual, 'Outline B'), 2),
      CompatibilityStatus.manualCheck,
    );
  });

  test('kit included next to a plain value needs a manual check', () {
    expect(
      _statusOf(outlineCheck(universalKit, proprietaryManual), 2),
      CompatibilityStatus.manualCheck,
    );
  });

  test('different real values are incompatible', () {
    expect(
      _statusOf(outlineCheck('Outline A', 'Outline B'), 2),
      CompatibilityStatus.incompatible,
    );
  });

  test('matching ignores case, so custom options like "usb-c" still match', () {
    expect(
      _statusOf(outlineCheck('USB-C', 'usb-c'), 2),
      CompatibilityStatus.compatible,
    );
  });

  test('a blank spec value counts as missing (partial)', () {
    expect(
      _statusOf(outlineCheck('Outline A', '  '), 2),
      CompatibilityStatus.partial,
    );
  });

  test('PCB/cable rule is skipped when the build has a daughterboard', () {
    final cableRule = _rule(
      'PCB',
      'Cable',
      'connector_type',
      'connector_type',
      skipIfPresent: 'Daughterboard',
    );
    final specs = [
      _spec(1, 'connector_type', 'USB-C'),
      _spec(2, 'connector_type', 'Micro-USB'),
    ];

    final withoutDaughterboard = validateBuild(
      components: [_component(1, 'PCB'), _component(2, 'Cable')],
      allSpecs: specs,
      rules: [cableRule],
    );
    expect(
      _statusOf(withoutDaughterboard, 2),
      CompatibilityStatus.incompatible,
    );

    final withDaughterboard = validateBuild(
      components: [
        _component(1, 'PCB'),
        _component(2, 'Cable'),
        _component(3, 'Daughterboard'),
      ],
      allSpecs: specs,
      rules: [cableRule],
    );
    expect(_statusOf(withDaughterboard, 2), CompatibilityStatus.compatible);
  });

    test('pcb mount stabilizer is fine when the pcb supports it, plate ignored', () {
    expect(
      stabilizerStatus(mount: 'PCB-mount', pcbSupport: 'Yes', plateSupport: 'No'),
      CompatibilityStatus.compatible,
    );
  });

  test('pcb mount stabilizer is incompatible when the pcb says no', () {
    expect(
      stabilizerStatus(mount: 'PCB-mount', pcbSupport: 'No', plateSupport: 'Yes'),
      CompatibilityStatus.incompatible,
    );
  });

  test('plate mount stabilizer is fine when the plate supports it, pcb ignored', () {
    expect(
      stabilizerStatus(mount: 'Plate-mount', pcbSupport: 'No', plateSupport: 'Yes'),
      CompatibilityStatus.compatible,
    );
  });

  test('plate mount stabilizer is incompatible when the plate says no', () {
    expect(
      stabilizerStatus(mount: 'Plate-mount', pcbSupport: 'Yes', plateSupport: 'No'),
      CompatibilityStatus.incompatible,
    );
  });

  test('stabilizer with no mount type is partial', () {
    expect(
      stabilizerStatus(pcbSupport: 'Yes', plateSupport: 'Yes'),
      CompatibilityStatus.partial,
    );
  });

  test('missing pcb support on a pcb mount stabilizer is partial', () {
    expect(
      stabilizerStatus(mount: 'PCB-mount', plateSupport: 'Yes'),
      CompatibilityStatus.partial,
    );
  });

    test('both included with kit and the same kit is compatible', () {
    final results = kitCheck('Kohaku', 'kohaku'); // case does not matter
    expect(_statusOf(results, 1), CompatibilityStatus.compatible);
    expect(_statusOf(results, 2), CompatibilityStatus.compatible);
  });

  test('both included with kit but different kits is incompatible', () {
    final results = kitCheck('Kohaku', 'F2-60');
    expect(_statusOf(results, 2), CompatibilityStatus.incompatible);
    final message = results.firstWhere((r) => r.componentId == 2).message;
    expect(message, contains('Kohaku'));
    expect(message, contains('F2-60'));
  });

    test('both included with kit and a kit missing is incompatible', () {
    expect(
      _statusOf(kitCheck('Kohaku', null), 2),
      CompatibilityStatus.incompatible,
    );
    expect(
      _statusOf(kitCheck(null, null), 1),
      CompatibilityStatus.incompatible,
    );

    // counts as a conflict pair like any other mismatch
    final results = kitCheck('Kohaku', null);
    expect(results.firstWhere((r) => r.componentId == 1).conflictsWith, [2]);
  });

  test('different kits count as one conflict not two', () {
    final results = kitCheck('Kohaku', 'F2-60');
    expect(results.firstWhere((r) => r.componentId == 1).conflictsWith, [2]);
    expect(results.firstWhere((r) => r.componentId == 2).conflictsWith, [1]);
  });

  test('categories that cannot be in a kit are trusted', () {
    final results = validateBuild(
      components: [_component(1, 'Switch'), _component(2, 'Keycap')],
      allSpecs: [
        _spec(1, 'stem_type', proprietaryKit),
        _spec(2, 'stem_type', proprietaryKit),
      ],
      rules: [_rule('Switch', 'Keycap', 'stem_type', 'stem_type')],
    );
    expect(_statusOf(results, 2), CompatibilityStatus.compatible);
  });

    test('a pcb listing several outlines fits a case with any of them', () {
    expect(
      pairStatus('Case', 'pcb_outline', 'GH60, H60', 'H60'),
      CompatibilityStatus.compatible,
    );
    expect(
      pairStatus('Case', 'pcb_outline', 'GH60, H60', 'GH60'),
      CompatibilityStatus.compatible,
    );
  });

  test('a case outline missing from the pcb list is incompatible', () {
    expect(
      pairStatus('Case', 'pcb_outline', 'GH60, H60', 'H87'),
      CompatibilityStatus.incompatible,
    );
  });

  test('a pcb listing several daughterboard standards fits any of them', () {
    expect(
      pairStatus(
        'Daughterboard',
        'db_compatibility',
        'Unified C3/C4/C5, Fly DB',
        'Fly DB',
      ),
      CompatibilityStatus.compatible,
    );
    expect(
      pairStatus('Daughterboard', 'db_compatibility', 'Unified C3/C4/C5', 'Fly DB'),
      CompatibilityStatus.incompatible,
    );
  });

  test('a kit included value inside a list still needs the same kit', () {
    final sameKit = pairStatus(
      'Case',
      'pcb_outline',
      proprietaryKit,
      proprietaryKit,
      pcbKit: 'Kohaku',
      otherKit: 'Kohaku',
    );
    expect(sameKit, CompatibilityStatus.compatible);

    final differentKit = pairStatus(
      'Case',
      'pcb_outline',
      proprietaryKit,
      proprietaryKit,
      pcbKit: 'Kohaku',
      otherKit: 'F2-60',
    );
    expect(differentKit, CompatibilityStatus.incompatible);
  });

    test('a list with a real value still fails against a proprietary kit part', () {
    expect(
      pairStatus(
        'Case',
        'pcb_outline',
        'GH60, $proprietaryKit',
        proprietaryKit,
        pcbKit: 'Kohaku',
        otherKit: 'F2-60',
      ),
      CompatibilityStatus.incompatible,
    );
  });

  test('plain universal next to a list needs a manual check', () {
    expect(
      pairStatus('Case', 'pcb_outline', 'GH60, H60', universalManual),
      CompatibilityStatus.manualCheck,
    );
  });

    test('plate layout has to match case layout', () {
    CompatibilityStatus layoutStatus(String plateLayout, String caseLayout) {
      final results = validateBuild(
        components: [_component(1, 'Plate'), _component(2, 'Case')],
        allSpecs: [
          _spec(1, 'layout', plateLayout),
          _spec(2, 'layout', caseLayout),
        ],
        rules: [_rule('Plate', 'Case', 'layout', 'layout')],
      );
      return _statusOf(results, 1);
    }

    expect(layoutStatus('60%', '60%'), CompatibilityStatus.compatible);
    expect(layoutStatus('60%', '65%'), CompatibilityStatus.incompatible);
  });

    test('parts from user made categories are never checked', () {
    final results = validateBuild(
      components: [
        _component(1, 'PCB'),
        _component(2, 'Case'),
        _component(3, 'Deskmat'),
      ],
      allSpecs: [
        _spec(1, 'layout', '60%'),
        _spec(2, 'layout', '65%'),
        _spec(3, 'notes', 'large grey one'),
      ],
      rules: [_rule('PCB', 'Case', 'layout', 'layout')],
    );

    expect(_statusOf(results, 3), CompatibilityStatus.compatible);
    expect(results.firstWhere((r) => r.componentId == 3).conflictsWith, isEmpty);
    // the real mismatch next to it is still caught
    expect(_statusOf(results, 1), CompatibilityStatus.incompatible);
  });

  test('only categories outside the built in ones count as custom', () {
    expect(isCustomCategory('Deskmat'), isTrue);
    expect(isCustomCategory('PCB'), isFalse);
    expect(isCustomCategory('Daughterboard'), isFalse);
  });

    test('a universal part next to a proprietary kit part is a manual check', () {
    expect(
      _statusOf(outlineCheck(proprietaryKit, universalManual), 2),
      CompatibilityStatus.manualCheck,
    );
    expect(
      _statusOf(outlineCheck(universalManual, proprietaryKit), 2),
      CompatibilityStatus.manualCheck,
    );
  });

  test('a universal kit part from another kit is a manual check', () {
    expect(
      pairStatus('Case', 'pcb_outline', universalKit, proprietaryKit,
          pcbKit: 'Kohaku', otherKit: 'F2-60'),
      CompatibilityStatus.manualCheck,
    );
    // no kit set at all on a universal kit part is also just a manual check
    expect(
      pairStatus('Case', 'pcb_outline', universalKit, universalKit),
      CompatibilityStatus.manualCheck,
    );
    // the same kit still counts as compatible
    expect(
      pairStatus('Case', 'pcb_outline', universalKit, proprietaryKit,
          pcbKit: 'Kohaku', otherKit: 'Kohaku'),
      CompatibilityStatus.compatible,
    );
  });

  test('a universal part is still judged by the other rules', () {
    CompatibilityStatus statusFor(String caseLayout) {
      final results = validateBuild(
        components: [_component(1, 'PCB'), _component(2, 'Case')],
        allSpecs: [
          _spec(1, 'layout', '60%'),
          _spec(2, 'layout', caseLayout),
          _spec(1, 'mounting', universalManual),
          _spec(2, 'mounting', proprietaryKit),
        ],
        rules: [
          _rule('PCB', 'Case', 'layout', 'layout'),
          _rule('PCB', 'Case', 'mounting', 'mounting'),
        ],
      );
      return _statusOf(results, 1);
    }

    // layout fine, mounting is universal against a kit part
    expect(statusFor('60%'), CompatibilityStatus.manualCheck);
    // layout wrong, the worst result wins even though mounting is only a manual check
    expect(statusFor('65%'), CompatibilityStatus.incompatible);
  });

    test('a manual check the user confirmed counts as compatible', () {
    final components = [_component(1, 'PCB'), _component(2, 'Case')];
    final specs = [
      _spec(1, 'pcb_outline', universalManual),
      _spec(2, 'pcb_outline', 'Outline B'),
    ];

    final before = validateBuild(
      components: components,
      allSpecs: specs,
      rules: [outlineRule],
    );
    expect(_statusOf(before, 1), CompatibilityStatus.manualCheck);
    expect(before.firstWhere((r) => r.componentId == 1).manualWith, [2]);

    final after = validateBuild(
      components: components,
      allSpecs: specs,
      rules: [outlineRule],
      confirmedPairs: {pairKey(2, 1)},
    );
    expect(_statusOf(after, 1), CompatibilityStatus.compatible);
    expect(_statusOf(after, 2), CompatibilityStatus.compatible);
    expect(after.firstWhere((r) => r.componentId == 1).confirmedWith, [2]);
  });

  test('confirming never hides a real mismatch', () {
    final results = validateBuild(
      components: [_component(1, 'PCB'), _component(2, 'Case')],
      allSpecs: [
        _spec(1, 'pcb_outline', universalManual),
        _spec(2, 'pcb_outline', 'Outline B'),
        _spec(1, 'layout', '60%'),
        _spec(2, 'layout', '65%'),
      ],
      rules: [outlineRule, _rule('PCB', 'Case', 'layout', 'layout')],
      confirmedPairs: {pairKey(1, 2)},
    );
    expect(_statusOf(results, 1), CompatibilityStatus.incompatible);
  });

  test('a confirmation only covers its own pair', () {
    final results = validateBuild(
      components: [
        _component(1, 'PCB'),
        _component(2, 'Case'),
        _component(3, 'Plate'),
      ],
      allSpecs: [
        _spec(1, 'pcb_outline', universalManual),
        _spec(2, 'pcb_outline', 'Outline B'),
        _spec(1, 'mounting', universalManual),
        _spec(3, 'mounting', 'Tray'),
      ],
      rules: [outlineRule, _rule('PCB', 'Plate', 'mounting', 'mounting')],
      confirmedPairs: {pairKey(1, 2)},
    );
    final pcb = results.firstWhere((r) => r.componentId == 1);
    expect(pcb.status, CompatibilityStatus.manualCheck);
    expect(pcb.manualWith, [3]);
    expect(pcb.confirmedWith, [2]);
  });

  test('pair keys do not depend on order', () {
    expect(pairKey(3, 1), pairKey(1, 3));
  });
}
