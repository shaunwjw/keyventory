import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keyventory/data/app_database.dart';
import 'package:keyventory/domain/build_report.dart';
import 'package:keyventory/domain/validation_result.dart';
import 'package:keyventory/presentation/builds/build_detail_screen.dart';
import 'package:keyventory/presentation/providers.dart';

Component _part(int id, String name, String category) => Component(
      id: id,
      name: name,
      manufacturer: 'Test',
      category: category,
      ownershipStatus: 'user-owned',
      quantity: 1,
      createdAt: DateTime(2026),
    );

ValidationResult _result(int id, CompatibilityStatus status, String message) =>
    ValidationResult(componentId: id, status: status, message: message);

// fake data in place of the database
Widget _harness({
  required List<Component> components,
  required List<ValidationResult> results,
  Map<int, int> quantities = const {},
  List<ComponentSpec> specs = const [],
}) {
  final build = Build(
    id: 1,
    name: 'Daily Driver',
    status: 'planned',
    createdAt: DateTime(2026),
  );

  return ProviderScope(
    overrides: [
      selectedBuildIdProvider.overrideWith((ref) => 1),
      selectedBuildProvider.overrideWith((ref) => Stream.value(build)),
      selectedBuildComponentsProvider.overrideWith(
        (ref) => Stream.value(components),
      ),
      buildValidationProvider.overrideWith((ref) async => results),
      buildReportProvider.overrideWith(
        (ref, id) async => BuildReport(components: components, results: results),
      ),
      selectedBuildQuantitiesProvider.overrideWith(
        (ref) => Stream.value(quantities),
      ),
      allSpecsProvider.overrideWith((ref) => Stream.value(specs)),
    ],
    child: const MaterialApp(home: BuildDetailScreen()),
  );
}

// tall screen so the lazy list builds every section
void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 3000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('an empty build still shows a section for every category', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_harness(components: [], results: []));
    await tester.pumpAndSettle();

    for (final category in buildSlotOrder) {
      expect(find.text(category), findsOneWidget);
    }
    expect(find.text('Others'), findsOneWidget);
    expect(find.text('No PCB assigned'), findsOneWidget);
  });

  testWidgets('a compatible part shows a Compatible chip and no warning', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_harness(
      components: [_part(1, 'Zeix', 'PCB')],
      results: [_result(1, CompatibilityStatus.compatible, 'Compatible')],
    ));
    await tester.pumpAndSettle();

    expect(find.text('Zeix'), findsOneWidget);
    expect(find.text('Compatible'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsNothing);
  });

  testWidgets('an incompatible pair shows red chips and the explanation', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_harness(
      components: [_part(1, 'Zeix', 'PCB'), _part(2, 'Kohaku', 'Case')],
      results: [
        _result(1, CompatibilityStatus.incompatible,
            'Zeix does not fit Kohaku (layout: 60% vs 65%).'),
        _result(2, CompatibilityStatus.incompatible,
            'Kohaku does not fit Zeix (layout: 65% vs 60%).'),
      ],
    ));
    await tester.pumpAndSettle();

    expect(find.text('Incompatible'), findsNWidgets(2));
    expect(find.text('Zeix does not fit Kohaku (layout: 60% vs 65%).'), findsOneWidget);
    expect(find.text('Kohaku does not fit Zeix (layout: 65% vs 60%).'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_rounded), findsNWidgets(2));
  });

  testWidgets('each status gets its own label and colour', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_harness(
      components: [
        _part(1, 'Zeix', 'PCB'),
        _part(2, 'Kohaku', 'Case'),
        _part(3, 'Plate A', 'Plate'),
        _part(4, 'Gateron Yellow', 'Switch'),
      ],
      results: [
        _result(1, CompatibilityStatus.compatible, 'Compatible'),
        _result(2, CompatibilityStatus.manualCheck, 'check this one'),
        _result(3, CompatibilityStatus.partial, 'info missing'),
        _result(4, CompatibilityStatus.incompatible, 'does not fit'),
      ],
    ));
    await tester.pumpAndSettle();

    Color? chipColor(String label) =>
        tester.widget<Chip>(find.widgetWithText(Chip, label)).labelStyle?.color;

    expect(chipColor('Compatible'), Colors.green);
    expect(chipColor('Check manually'), Colors.blue);
    expect(chipColor('Partially Compatible'), Colors.orange);
    expect(chipColor('Incompatible'), Colors.red);
  });

  testWidgets('every assigned part has Replace and Remove, even when compatible', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_harness(
      components: [_part(1, 'Zeix', 'PCB')],
      results: [_result(1, CompatibilityStatus.compatible, 'Compatible')],
    ));
    await tester.pumpAndSettle();

    expect(find.text('Replace'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);
  });

  testWidgets('only switches offer a quantity change', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_harness(
      components: [_part(1, 'Gateron Yellow', 'Switch'), _part(2, 'Zeix', 'PCB')],
      results: [
        _result(1, CompatibilityStatus.compatible, 'Compatible'),
        _result(2, CompatibilityStatus.compatible, 'Compatible'),
      ],
      quantities: {1: 60},
    ));
    await tester.pumpAndSettle();

    expect(find.text('x60 | tap to change'), findsOneWidget);
    expect(find.textContaining('tap to change'), findsOneWidget);
  });

  testWidgets('parts from user made categories land in Others with their notes', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_harness(
      components: [_part(5, 'Grey Deskmat', 'Deskmat')],
      results: [_result(5, CompatibilityStatus.compatible, 'Compatible')],
      specs: [
        const ComponentSpec(
          id: 1,
          componentId: 5,
          specKey: 'notes',
          specValue: 'large grey one',
        ),
      ],
    ));
    await tester.pumpAndSettle();

    expect(find.text('Grey Deskmat'), findsOneWidget);
    expect(find.text('Deskmat\nlarge grey one'), findsOneWidget);
    // no compatibility chip for a custom part
    expect(find.text('Compatible'), findsNothing);
  });

    testWidgets('a manual check offers Mark as checked', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_harness(
      components: [_part(1, 'Zeix', 'PCB'), _part(2, 'Kohaku', 'Case')],
      results: const [
        ValidationResult(
          componentId: 1,
          status: CompatibilityStatus.manualCheck,
          message: 'Check mounting between Zeix and Kohaku manually.',
          manualWith: [2],
        ),
        ValidationResult(
          componentId: 2,
          status: CompatibilityStatus.manualCheck,
          message: 'Check mounting between Zeix and Kohaku manually.',
          manualWith: [1],
        ),
      ],
    ));
    await tester.pumpAndSettle();

    expect(find.text('Mark as checked'), findsNWidgets(2));
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('a confirmed pair shows green with a note and an undo', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_harness(
      components: [_part(1, 'Zeix', 'PCB'), _part(2, 'Kohaku', 'Case')],
      results: const [
        ValidationResult(
          componentId: 1,
          status: CompatibilityStatus.compatible,
          message: 'Compatible',
          confirmedWith: [2],
        ),
        ValidationResult(
          componentId: 2,
          status: CompatibilityStatus.compatible,
          message: 'Compatible',
          confirmedWith: [1],
        ),
      ],
    ));
    await tester.pumpAndSettle();

    expect(find.text('Compatible'), findsNWidgets(2));
    expect(find.text('Mark as checked'), findsNothing);
    expect(find.text('Undo'), findsNWidgets(2));
    expect(find.text('Checked manually with Kohaku'), findsOneWidget);
    expect(find.text('Checked manually with Zeix'), findsOneWidget);
  });
}