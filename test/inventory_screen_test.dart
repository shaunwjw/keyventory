import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:keyventory/data/app_database.dart';
import 'package:keyventory/domain/inventory_item.dart';
import 'package:keyventory/presentation/inventory/inventory_screen.dart';
import 'package:keyventory/presentation/providers.dart';

Component _part(int id, String name, String category, {int quantity = 1}) =>
    Component(
      id: id,
      name: name,
      manufacturer: 'Test',
      category: category,
      ownershipStatus: 'user-owned',
      quantity: quantity,
      createdAt: DateTime(2026),
    );

// fake data in place of the database
Widget _harness(List<InventoryItem> items) {
  return ProviderScope(
    overrides: [
      inventoryProvider.overrideWith((ref) => Stream.value(items)),
      allSpecsProvider.overrideWith(
        (ref) => Stream.value(const <ComponentSpec>[]),
      ),
    ],
    child: const MaterialApp(home: InventoryScreen()),
  );
}

// tall screen so the lazy list builds every card
void _useTallScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  final items = [
    InventoryItem(_part(1, 'Zeix', 'PCB'), 0),
    InventoryItem(_part(2, 'Gateron Yellow', 'Switch', quantity: 70), 60),
    InventoryItem(_part(3, 'Cherry MX Brown', 'Switch', quantity: 0), 0),
  ];

  testWidgets('shows stock for owned parts and flags parts not owned', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_harness(items));
    await tester.pumpAndSettle();

    expect(find.text('2 owned | 3 parts in total'), findsOneWidget);
    expect(find.text('1 of 1 available'), findsOneWidget);
    expect(find.text('10 of 70 available'), findsOneWidget);
    expect(find.text('Not owned (tap to set quantity)'), findsOneWidget);
  });

  testWidgets('owned parts are listed before parts not owned', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_harness(items));
    await tester.pumpAndSettle();

    final owned = tester.getTopLeft(find.text('Gateron Yellow')).dy;
    final notOwned = tester.getTopLeft(find.text('Cherry MX Brown')).dy;
    expect(owned, lessThan(notOwned));
  });

  testWidgets('a category chip narrows the list to that category', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_harness(items));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Switch'));
    await tester.pumpAndSettle();

    expect(find.text('Zeix'), findsNothing);
    expect(find.text('Gateron Yellow'), findsOneWidget);
  });

  testWidgets('search narrows the list by name', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_harness(items));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'gat');
    await tester.pumpAndSettle();

    expect(find.text('Gateron Yellow'), findsOneWidget);
    expect(find.text('Zeix'), findsNothing);
    expect(find.text('Cherry MX Brown'), findsNothing);
  });

  testWidgets('owned only hides parts with quantity zero', (tester) async {
    _useTallScreen(tester);
    await tester.pumpWidget(_harness(items));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilterChip, 'Owned only'));
    await tester.pumpAndSettle();

    expect(find.text('Cherry MX Brown'), findsNothing);
    expect(find.text('Zeix'), findsOneWidget);
  });
}