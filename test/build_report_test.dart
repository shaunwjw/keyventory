import 'package:flutter_test/flutter_test.dart';
import 'package:keyventory/data/app_database.dart';
import 'package:keyventory/domain/build_report.dart';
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

void main() {
  test('filled slots count distinct required categories only', () {
    final report = BuildReport(
      components: [
        _component(1, 'PCB'),
        _component(2, 'Switch'),
        _component(3, 'Switch'), // second switch must not add a slot
        _component(4, 'Daughterboard'), // optional so not a required slot
      ],
      results: const [],
    );

    expect(report.filledSlots, 2);
    expect(report.progress, closeTo(2 / requiredSlots.length, 0.0001));
  });

  test('a bad pair counts as one conflict even though both parts are flagged', () {
    final report = BuildReport(
      components: [_component(1, 'PCB'), _component(2, 'Switch')],
      results: const [
        ValidationResult(
          componentId: 1,
          status: CompatibilityStatus.incompatible,
          message: 'x',
          conflictsWith: [2],
        ),
        ValidationResult(
          componentId: 2,
          status: CompatibilityStatus.incompatible,
          message: 'y',
          conflictsWith: [1],
        ),
      ],
    );

    expect(report.conflicts, 1);
    expect(report.issuesText, '1 conflict');
  });

  test('to check counts manual check and partial parts', () {
    final report = BuildReport(
      components: [
        _component(1, 'PCB'),
        _component(2, 'Case'),
        _component(3, 'Plate'),
      ],
      results: const [
        ValidationResult(
          componentId: 1,
          status: CompatibilityStatus.manualCheck,
          message: 'a',
        ),
        ValidationResult(
          componentId: 2,
          status: CompatibilityStatus.partial,
          message: 'b',
        ),
        ValidationResult(
          componentId: 3,
          status: CompatibilityStatus.compatible,
          message: 'c',
        ),
      ],
    );

    expect(report.conflicts, 0);
    expect(report.toCheck, 2);
    expect(report.issuesText, '2 to check');
    expect(report.statusOf(3), CompatibilityStatus.compatible);
    expect(report.statusOf(99), CompatibilityStatus.compatible);
  });
}