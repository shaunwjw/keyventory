import 'package:flutter_test/flutter_test.dart';
import 'package:keyventory/data/app_database.dart';
import 'package:keyventory/domain/spec_field_config.dart';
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

  test('kit included on one side is compatible even if values differ', () {
    expect(
      _statusOf(outlineCheck(proprietaryKit, 'Outline B'), 2),
      CompatibilityStatus.compatible,
    );
  });

  test('plain universal or proprietary needs a manual check', () {
    expect(
      _statusOf(outlineCheck(universalManual, 'Outline B'), 2),
      CompatibilityStatus.manualCheck,
    );
  });

  test('kit included wins over a manual-check value on the other side', () {
    expect(
      _statusOf(outlineCheck(universalKit, proprietaryManual), 2),
      CompatibilityStatus.compatible,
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
}
