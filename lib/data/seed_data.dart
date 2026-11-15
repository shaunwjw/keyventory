import 'package:drift/drift.dart' show Value;
import 'app_database.dart';

// a part in the template catalogue. spec keys must match the keys in
// categorySpecFields, and values must match the options in spec_field_config
class _Part {
  final String name;
  final String manufacturer;
  final String category;
  final Map<String, String> specs;

  const _Part(this.name, this.manufacturer, this.category, this.specs);
}

class _Rule {
  final String categoryA;
  final String categoryB;
  final String specKeyA;
  final String specKeyB;
  final String operator;
  final String? skipIfPresent;
  // rule only applies when part a has this value for specKeyA
  final String? onlyWhenValueA;
  // part b must have exactly this value for specKeyB
  final String? requiredValueB;

  const _Rule(
    this.categoryA,
    this.categoryB,
    this.specKeyA,
    this.specKeyB,
    this.operator, {
    this.skipIfPresent,
    this.onlyWhenValueA,
    this.requiredValueB,
  });
}

const List<_Part> _catalogue = [
  // PCBs
  _Part('Venom60HE', 'GEONWORKS', 'PCB', {
    'layout': '60%',
    'technology': 'HE (Hall Effect)',
    'hotswap/solder': 'Hotswap',
    'pcb_outline': 'H60',
    'connector_type': 'USB-C',
    'stabilizer_support': 'Yes',
    'mounting': 'Universal',
    'thickness': '1.6mm',
    'db_compatibility': 'Unified C3/C4/C5',
  }),
  _Part('Zeix', 'SingaKBD', 'PCB', {
    'layout': '65%',
    'technology': 'MX (Mechanical)',
    'hotswap/solder': 'Hotswap',
    'pcb_outline': 'Proprietary (included with kit)',
    'connector_type': 'USB-C',
    'stabilizer_support': 'Yes',
    'mounting': 'Proprietary (included with kit)',
    'thickness': '1.6mm',
    'db_compatibility': 'Not supported',
  }),
  _Part('Fairholme', 'Studio Kestra', 'PCB', {
    'layout': '60%',
    'technology': 'MX (Mechanical)',
    'hotswap/solder': 'Hotswap',
    'pcb_outline': 'H60',
    'connector_type': 'USB-C',
    'stabilizer_support': 'Yes',
    'mounting': 'Proprietary (included with kit)',
    'thickness': '1.6mm',
    'db_compatibility': 'Unified C3/C4/C5',
  }),

  _Part('Wooting60 V1 PCB', 'Wooting', 'PCB', {
    'layout': '60%',
    'technology': 'HE (Hall Effect)',
    'hotswap/solder': 'Hotswap',
    'pcb_outline': 'GH60',
    'connector_type': 'USB-C',
    'stabilizer_support': 'No',
    'mounting': 'Universal (included with kit)',
    'thickness': '1.6mm',
    'db_compatibility': 'Not supported',
  }),

  // Cases
  _Part('Kohaku', 'SingaKBD', 'Case', {
    'layout': '65%',
    'pcb_outline': 'Proprietary (included with kit)',
    'mounting': 'Proprietary (included with kit)',
    'db_outline': 'Not supported',
  }),
  _Part('F2-60', 'GEONWORKS', 'Case', {
    'layout': '60%',
    'pcb_outline': 'H60',
    'mounting': 'Proprietary (included with kit)',
    'db_outline': 'Unified C3/C4/C5',
  }),
  _Part('F1-8X v2', 'GEONWORKS', 'Case', {
    'layout': '80%/TKL',
    'pcb_outline': 'H87',
    'mounting': 'Proprietary (included with kit)',
    'db_outline': 'Fly DB',
  }),

  // Plates
  _Part('GH60 Aluminum Plate', 'Unknown', 'Plate', {
    'material': 'Aluminum',
    'mounting': 'Universal',
    'layout': '60%',
    'stabilizer_support': 'Yes',
  }),
  _Part('F2-60 Leaf Spring Aluminum Plate', 'GEONWORKS', 'Plate', {
    'material': 'Aluminum',
    'mounting': 'Proprietary (included with kit)',
    'layout': '60%',
    'stabilizer_support': 'No',
  }),
  _Part('Kohaku Leaf Spring Aluminum Plate', 'SingaKBD', 'Plate', {
    'material': 'Aluminum',
    'mounting': 'Proprietary (included with kit)',
    'layout': '65%',
    'stabilizer_support': 'No',
  }),

  // Switches (bottom_out_force left blank: add real numbers yourself)
  _Part('Milky Yellow Pro', 'Gateron', 'Switch', {
    'stem_type': 'MX-stem',
    'technology': 'MX (Mechanical)',
  }),
  _Part('MX Brown', 'Cherry', 'Switch', {
    'stem_type': 'MX-stem',
    'technology': 'MX (Mechanical)',
  }),
  _Part('SKCM Orange', 'Alps Electric Co.', 'Switch', {
    'stem_type': 'Alps-stem',
    'technology': 'Alps',
  }),
  _Part('Raw HE', 'GEONWORKS', 'Switch', {
    'stem_type': 'MX-stem',
    'technology': 'HE (Hall Effect)',
  }),

  // Stabilizers
  _Part('Knight V4', 'Swagkeys', 'Stabilizer', {
    'stabilizer_mount': 'PCB-mount',
  }),
  _Part('Fourwraps V2', 'SSS', 'Stabilizer', {'stabilizer_mount': 'PCB-mount'}),
  _Part('Plate Mount Stabilizers', 'TX', 'Stabilizer', {
    'stabilizer_mount': 'Plate-mount',
  }),

  // Keycaps
  _Part('Black Snail', 'GMK', 'Keycap', {
    'profile': 'Cherry',
    'material': 'ABS',
    'stem_type': 'MX-stem',
  }),
  _Part('White on Black (WoB)', 'GMK', 'Keycap', {
    'profile': 'Cherry',
    'material': 'ABS',
    'stem_type': 'MX-stem',
  }),
  _Part('Katakana', 'Alephkeys', 'Keycap', {
    'profile': 'Cherry',
    'material': 'PBT',
    'stem_type': 'MX-stem',
  }),

  // Daughterboards
  _Part('Fairholme', 'Studio Kestra', 'Daughterboard', {
    'connector_type': 'USB-C',
    'db_compatibility': 'Universal (included with kit)',
    'db_outline': 'Unified C3/C4/C5',
  }),
  _Part('Fly Daughterboard', 'Wolf', 'Daughterboard', {
    'connector_type': 'USB-C',
    'db_compatibility': 'Universal (included with kit)',
    'db_outline': 'Fly DB',
  }),

  // Cables
  _Part('2M Black USB-C Cable', 'UGREEN', 'Cable', {'connector_type': 'USB-C'}),
  _Part('Pink Coiled Cable', 'OEM', 'Cable', {'connector_type': 'USB-C'}),
];

// rule list
const List<_Rule> _rules = [
  _Rule('PCB', 'Case', 'layout', 'layout', 'equals'), // 1
  _Rule('PCB', 'Switch', 'technology', 'technology', 'equals'), // 2
  _Rule('PCB', 'Case', 'pcb_outline', 'pcb_outline', 'equals'), // 3
  _Rule(
    'PCB',
    'Cable',
    'connector_type',
    'connector_type',
    'equals',
    skipIfPresent: 'Daughterboard',
  ), // 4
  _Rule('PCB', 'Case', 'mounting', 'mounting', 'equals'), // 6
  _Rule(
    'PCB',
    'Daughterboard',
    'db_compatibility',
    'db_compatibility',
    'equals',
  ), // 7
  _Rule('Switch', 'Keycap', 'stem_type', 'stem_type', 'equals'), // 8
  _Rule('Case', 'Daughterboard', 'db_outline', 'db_outline', 'equals'), // 9
  _Rule(
    'Stabilizer',
    'PCB',
    'stabilizer_mount',
    'stabilizer_support',
    'equals',
    onlyWhenValueA: 'PCB-mount',
    requiredValueB: 'Yes',
  ), // 10a
  _Rule(
    'Stabilizer',
    'Plate',
    'stabilizer_mount',
    'stabilizer_support',
    'equals',
    onlyWhenValueA: 'Plate-mount',
    requiredValueB: 'Yes',
  ), // 10b
  _Rule('Case', 'Plate', 'mounting', 'mounting', 'equals'), // 11
  _Rule(
    'Daughterboard',
    'Cable',
    'connector_type',
    'connector_type',
    'equals',
  ), // 12
];

Future<void> seedDatabase(AppDatabase db) async {
  await db.transaction(() async {
    for (final part in _catalogue) {
      await _insertPart(db, part);
    }
    for (final rule in _rules) {
      await db
          .into(db.compatibilityRules)
          .insert(
            CompatibilityRulesCompanion.insert(
              categoryA: rule.categoryA,
              categoryB: rule.categoryB,
              specKeyA: rule.specKeyA,
              specKeyB: rule.specKeyB,
              operator: rule.operator,
              skipIfPresent: Value(rule.skipIfPresent),
              onlyWhenValueA: Value(rule.onlyWhenValueA),
              requiredValueB: Value(rule.requiredValueB),
            ),
          );
    }
  });
}

Future<void> _insertPart(AppDatabase db, _Part part) async {
  final componentId = await db
      .into(db.components)
      .insert(
        ComponentsCompanion.insert(
          name: part.name,
          manufacturer: part.manufacturer,
          category: part.category,
          quantity: const Value(0), // template: the user owns none yet
        ),
      );

  for (final entry in part.specs.entries) {
    await db
        .into(db.componentSpecs)
        .insert(
          ComponentSpecsCompanion.insert(
            componentId: componentId,
            specKey: entry.key,
            specValue: entry.value,
          ),
        );
  }
}
