import 'app_database.dart';

Future<void> seedDatabase(AppDatabase db) async {
  await db.transaction(() async {
    await _insertComponent(
      db,
      name: 'DZ60RGB v2',
      manufacturer: 'KPRepublic',
      category: 'PCB',
      specs: {
        'layout': '60%',
        'footprint': 'MX',
        'mounting': 'Tray',
      },
    );

    await _insertComponent(
      db,
      name: 'Gateron Yellow',
      manufacturer: 'Gateron',
      category: 'Switch',
      specs: {
        'stem_type': 'MX',
        'actuation_force': '50g',
        'technology': 'Linear',
      },
    );

    await _insertComponent(
      db,
      name: 'Gateron Black',
      manufacturer: 'Gateron',
      category: 'Switch',
      specs: {
        'stem_type': 'MX',
        'actuation_force': '80g',
        'technology': 'Linear',
      },
    );

    await _insertComponent(
      db,
      name: 'Alps SKCM Orange',
      manufacturer: 'Alps',
      category: 'Switch',
      specs: {
        'stem_type': 'Alps',
        'actuation_force': '60g',
        'technology': 'Tactile',
      },
    );

    await _insertComponent(
      db,
      name: 'SINGAKBD Kohaku',
      manufacturer: 'SINGAKBD',
      category: 'Case',
      specs: {
        'layout': '65%',
        'mounting': 'Poron Gasket Strip',
      },
    );

    // add more components here following the same pattern
  });
}

Future<void> _insertComponent(
  AppDatabase db, {
  required String name,
  required String manufacturer,
  required String category,
  required Map<String, String> specs,
}) async {
  final componentId = await db.into(db.components).insert(
        ComponentsCompanion.insert(
          name: name,
          manufacturer: manufacturer,
          category: category,
        ),
      );

  for (final entry in specs.entries) {
    await db.into(db.componentSpecs).insert(
          ComponentSpecsCompanion.insert(
            componentId: componentId,
            specKey: entry.key,
            specValue: entry.value,
          ),
        );
  }
}