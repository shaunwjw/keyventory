import 'package:flutter_test/flutter_test.dart';
import 'package:keyventory/data/app_database.dart';
import 'package:keyventory/domain/recommendation_engine.dart';
import 'package:keyventory/domain/spec_field_config.dart';
import 'package:keyventory/domain/validation_result.dart';

Component _component(int id, String category, String name) => Component(
      id: id,
      name: name,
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

void main() {
  final technologyRule = CompatibilityRule(
    id: 0,
    categoryA: 'PCB',
    categoryB: 'Switch',
    specKeyA: 'technology',
    specKeyB: 'technology',
    operator: 'equals',
  );

  test('TC_05: compatible switches rank above incompatible ones', () {
    final pcb = _component(1, 'PCB', 'DZ60RGB v2');
    final mxSwitch = _component(2, 'Switch', 'Gateron Yellow');
    final alpsSwitch = _component(3, 'Switch', 'Alps SKCM Orange');

    final specs = [
      _spec(1, 'technology', 'MX (Mechanical)'),
      _spec(2, 'technology', 'MX (Mechanical)'),
      _spec(3, 'technology', 'ALPS'),
    ];

    // alps passed in first on purpose, so the test proves sorting works
    final ranked = rankCandidates(
      buildComponents: [pcb],
      candidates: [alpsSwitch, mxSwitch],
      allSpecs: specs,
      rules: [technologyRule],
    );

    expect(ranked.first.component.id, 2);
    expect(ranked.first.result.status, CompatibilityStatus.compatible);
    expect(ranked.last.component.id, 3);
    expect(ranked.last.result.status, CompatibilityStatus.incompatible);
  });

  test('check-manually parts rank between compatible and incompatible', () {
    final pcb = _component(1, 'PCB', 'DZ60RGB v2');
    final compatible = _component(2, 'Switch', 'Gateron Yellow');
    final manual = _component(3, 'Switch', 'Mystery Switch');
    final incompatible = _component(4, 'Switch', 'Alps SKCM Orange');

    final specs = [
      _spec(1, 'technology', 'MX (Mechanical)'),
      _spec(2, 'technology', 'MX (Mechanical)'),
      _spec(3, 'technology', universalManual),
      _spec(4, 'technology', 'ALPS'),
    ];

    final ranked = rankCandidates(
      buildComponents: [pcb],
      candidates: [incompatible, manual, compatible],
      allSpecs: specs,
      rules: [technologyRule],
    );

    expect(ranked.map((r) => r.component.id).toList(), [2, 3, 4]);
  });
}