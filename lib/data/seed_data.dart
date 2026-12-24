import 'package:drift/drift.dart' show Value;
import 'app_database.dart';
import '../domain/component_categories.dart';
import '../domain/spec_field_config.dart';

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

// each kit lists the categories that get its name as a kit option
// the case is always part of its own kit
const List<_Kit> _kits = [
  _Kit('F1-8x v2 Barebones Kit', ['Case', 'Plate']),
  _Kit('F2-84 Barebones Kit', ['Case', 'Plate']),
  _Kit('Frog TKL F13 Barebones Kit', ['Case', 'Plate']),
  _Kit('Kohaku Barebones Kit', ['Case', 'PCB', 'Plate']),
  _Kit('F2-60 Barebones Kit', ['Case', 'PCB', 'Plate', 'Daughterboard']),
  _Kit('Keychron Q2 Barebones Kit', ['Case', 'PCB', 'Plate', 'Daughterboard']),
  _Kit('Tofu60 3.0 Barebones Kit', ['Case', 'PCB', 'Plate', 'Daughterboard']),
];

const List<_Part> _catalogue = [
  // PCBs
  _Part('Kohaku Zeix Hotswap PCB', 'Zeix', 'PCB', {
    'layout': '65%',
    'technology': 'MX (Mechanical)',
    'hotswap/solder': 'Hotswap',
    'pcb_outline': 'Proprietary (included with kit)',
    'connector_type': 'USB-C',
    'stabilizer_support': 'Yes',
    'mounting': 'Proprietary (included with kit)',
    'thickness': '1.6mm',
    'db_compatibility': 'Not supported',
    'kit': 'Kohaku Barebones Kit',
  }),

  _Part('Fairholme Hotswap PCB', 'Studio Kestra', 'PCB', {
    'layout': '60%',
    'technology': 'MX (Mechanical)',
    'hotswap/solder': 'Hotswap',
    'pcb_outline': 'H60',
    'connector_type': 'USB-C',
    'stabilizer_support': 'Yes',
    'mounting': 'Proprietary (included with kit)',
    'thickness': '1.6mm',
    'db_compatibility': 'Unified C3, Fly DB',
    'kit': 'F2-60 Barebones Kit',
  }),

  _Part('Keychron Q2 Hotswap PCB', 'Keychron', 'PCB', {
    'layout': '65%',
    'technology': 'MX (Mechanical)',
    'hotswap/solder': 'Hotswap',
    'pcb_outline': 'Proprietary (included with kit)',
    'connector_type': 'USB-C',
    'stabilizer_support': 'Yes',
    'mounting': 'Proprietary (included with kit)',
    'thickness': '1.6mm',
    'db_compatibility': 'Proprietary (included with kit)',
    'kit': 'Keychron Q2 Barebones Kit',
  }),

  _Part('Tofu60 3.0 Hotswap PCB', 'KBDFANS', 'PCB', {
    'layout': '60%',
    'technology': 'MX (Mechanical)',
    'hotswap/solder': 'Hotswap',
    'pcb_outline': 'Proprietary (included with kit)',
    'connector_type': 'USB-C',
    'stabilizer_support': 'Yes',
    'mounting': 'Proprietary (included with kit)',
    'thickness': '1.6mm',
    'db_compatibility': 'Proprietary (included with kit)',
    'kit': 'Tofu60 3.0 Barebones Kit',
  }),

  _Part('Venom60HE PCB', 'GEONWORKS', 'PCB', {
    'layout': '60%',
    'technology': 'HE (Hall Effect)',
    'hotswap/solder': 'Hotswap',
    'pcb_outline': 'H60, GH60',
    'connector_type': 'USB-C',
    'stabilizer_support': 'Yes',
    'mounting': 'Universal',
    'thickness': '1.6mm',
    'db_compatibility': 'Unified C3, Fly DB',
  }),

  _Part('Venom87HE PCB', 'GEONWORKS', 'PCB', {
    'layout': '80%/TKL',
    'technology': 'HE (Hall Effect)',
    'hotswap/solder': 'Hotswap',
    'pcb_outline': 'H87',
    'connector_type': 'USB-C',
    'stabilizer_support': 'Yes',
    'mounting': 'Universal',
    'thickness': '1.6mm',
    'db_compatibility': 'Fly DB, Unified C3',
  }),

  _Part('Venom88HE PCB', 'GEONWORKS', 'PCB', {
    'layout': '80%/TKL',
    'technology': 'HE (Hall Effect)',
    'hotswap/solder': 'Hotswap',
    'pcb_outline': 'H88',
    'connector_type': 'USB-C',
    'stabilizer_support': 'Yes',
    'mounting': 'Universal',
    'thickness': '1.6mm',
    'db_compatibility': 'Fly DB, Unified C3',
  }),

  _Part('Wooting 60 v1 PCB', 'Wooting', 'PCB', {
    'layout': '60%',
    'technology': 'HE (Hall Effect)',
    'hotswap/solder': 'Hotswap',
    'pcb_outline': 'GH60',
    'connector_type': 'USB-C',
    'stabilizer_support': 'No',
    'mounting': 'Universal',
    'thickness': '1.6mm',
    'db_compatibility': 'Not supported',
  }),

  _Part('Galatea F12/F13 Solder PCB', 'Studio Kestra', 'PCB', {
    'layout': '80%/TKL',
    'technology': 'MX (Mechanical)',
    'hotswap/solder': 'Solder',
    'pcb_outline': 'H87, H88',
    'connector_type': 'USB-C',
    'stabilizer_support': 'Yes',
    'mounting': 'Universal',
    'thickness': '1.6mm',
    'db_compatibility': 'Unified C3, Fly DB',
  }),

  _Part('Apollo 88H-T-SC F13 Hotswap PCB', 'Gondolindrim', 'PCB', {
    'layout': '80%/TKL',
    'technology': 'MX (Mechanical)',
    'hotswap/solder': 'Hotswap',
    'pcb_outline': 'H88',
    'connector_type': 'USB-C',
    'stabilizer_support': 'Yes',
    'mounting': 'Universal',
    'thickness': '1.6mm',
    'db_compatibility': 'Unified C3, Fly DB',
  }),

  _Part('Nova87HT F12 Hotswap PCB', 'GEONWORKS', 'PCB', {
    'layout': '80%/TKL',
    'technology': 'MX (Mechanical)',
    'hotswap/solder': 'Hotswap',
    'pcb_outline': 'H87',
    'connector_type': 'USB-C',
    'stabilizer_support': 'Yes',
    'mounting': 'Universal',
    'thickness': '1.6mm',
    'db_compatibility': 'Unified C3, Fly DB',
  }),

  // cases
  _Part('F1-8x v2 Case', 'GEONWORKS', 'Case', {
    'layout': '80%/TKL',
    'pcb_outline': 'H87',
    'mounting': 'Proprietary (included with kit)',
    'db_outline': 'Fly DB',
    'kit': 'F1-8x v2 Barebones Kit',
  }),

  _Part('Frog TKL F13 Case', 'GEONWORKS', 'Case', {
    'layout': '80%/TKL',
    'pcb_outline': 'H88',
    'mounting': 'Proprietary (included with kit)',
    'db_outline': 'Not supported',
    'kit': 'Frog TKL F13 Barebones Kit',
  }),

  _Part('Kohaku Case', 'SINGAKBD', 'Case', {
    'layout': '65%',
    'pcb_outline': 'Proprietary (included with kit)',
    'mounting': 'Proprietary (included with kit)',
    'db_outline': 'Not supported',
    'kit': 'Kohaku Barebones Kit',
  }),

  _Part('F2-60 Case', 'GEONWORKS', 'Case', {
    'layout': '60%',
    'pcb_outline': 'H60',
    'mounting': 'Proprietary (included with kit)',
    'db_outline': 'Unified C3',
    'kit': 'F2-60 Barebones Kit',
  }),

  _Part('Keychron Q2 Case', 'Keychron', 'Case', {
    'layout': '65%',
    'pcb_outline': 'Proprietary (included with kit)',
    'mounting': 'Proprietary (included with kit)',
    'db_outline': 'Proprietary (included with kit)',
    'kit': 'Keychron Q2 Barebones Kit',
  }),

  _Part('Tofu60 3.0 Case', 'KBDFANS', 'Case', {
    'layout': '60%',
    'pcb_outline': 'Proprietary (included with kit)',
    'mounting': 'Proprietary (included with kit)',
    'db_outline': 'Proprietary (included with kit)',
    'kit': 'Tofu60 3.0 Barebones Kit',
  }),

  _Part('Frog Mini Legerra T Case', 'GEONWORKS', 'Case', {
    'layout': '60%',
    'pcb_outline': 'GH60',
    'mounting': 'Universal',
    'db_outline': 'Not supported',
  }),

  _Part('Generic GH60 Plastic Case', 'OEM', 'Case', {
    'layout': '60%',
    'pcb_outline': 'GH60',
    'mounting': 'Universal',
    'db_outline': 'Not supported',
  }),

  // plates
  _Part('F1-8x v2 Aluminum Leaf Spring Plate', 'GEONWORKS', 'Plate', {
    'material': 'Aluminum',
    'mounting': 'Proprietary (included with kit)',
    'layout': '80%/TKL',
    'stabilizer_support': 'No',
    'kit': 'F1-8x v2 Barebones Kit',
  }),

  _Part('F1-8x v2 Polycarbonate Sandwich Plate', 'GEONWORKS', 'Plate', {
    'material': 'Polycarbonate',
    'mounting': 'Proprietary (included with kit)',
    'layout': '80%/TKL',
    'stabilizer_support': 'No',
    'kit': 'F1-8x v2 Barebones Kit',
  }),

  _Part('Frog TKL F13 Aluminum Plate', 'GEONWORKS', 'Plate', {
    'material': 'Aluminum',
    'mounting': 'Proprietary (included with kit)',
    'layout': '80%/TKL',
    'stabilizer_support': 'No',
    'kit': 'Frog TKL F13 Barebones Kit',
  }),

  _Part('Kohaku Leaf Spring Aluminum Plate', 'SINGAKBD', 'Plate', {
    'material': 'Aluminum',
    'mounting': 'Proprietary (included with kit)',
    'layout': '65%',
    'stabilizer_support': 'No',
    'kit': 'Kohaku Barebones Kit',
  }),

  _Part('F2-60 Leaf Spring Aluminum Plate', 'GEONWORKS', 'Plate', {
    'material': 'Aluminum',
    'mounting': 'Proprietary (included with kit)',
    'layout': '60%',
    'stabilizer_support': 'No',
    'kit': 'F2-60 Barebones Kit',
  }),

  _Part('Keychron Q2 FR4 Plate', 'Keychron', 'Plate', {
    'material': 'FR4',
    'mounting': 'Proprietary (included with kit)',
    'layout': '65%',
    'stabilizer_support': 'No',
    'kit': 'Keychron Q2 Barebones Kit',
  }),

  _Part('Tofu60 3.0 Carbon Fiber Plate', 'KBDFANS', 'Plate', {
    'material': 'Carbon Fiber',
    'mounting': 'Proprietary (included with kit)',
    'layout': '60%',
    'stabilizer_support': 'No',
    'kit': 'Tofu60 3.0 Barebones Kit',
  }),

  _Part('Generic 60% Aluminum Plate', 'OEM', 'Plate', {
    'material': 'Aluminum',
    'mounting': 'Universal',
    'layout': '60%',
    'stabilizer_support': 'Yes',
  }),

  // daughterboards
  _Part('Fairholme Daughterboard', 'Studio Kestra', 'Daughterboard', {
    'connector_type': 'USB-C',
    'db_compatibility': 'Unified C3',
    'db_outline': 'Unified C3',
    'kit': 'F2-60 Barebones Kit',
  }),

  _Part('Keychron Q2 Daughterboard', 'Keychron', 'Daughterboard', {
    'connector_type': 'USB-C',
    'db_compatibility': 'Proprietary (included with kit)',
    'db_outline': 'Proprietary (included with kit)',
    'kit': 'Keychron Q2 Barebones Kit',
  }),

  _Part('Tofu60 3.0 Daughterboard', 'KBDFANS', 'Daughterboard', {
    'connector_type': 'USB-C',
    'db_compatibility': 'Proprietary (included with kit)',
    'db_outline': 'Proprietary (included with kit)',
    'kit': 'Tofu60 3.0 Barebones Kit',
  }),

  _Part('Generic C3 Unified Daughterboard', 'OEM', 'Daughterboard', {
    'connector_type': 'USB-C',
    'db_compatibility': 'Unified C3',
    'db_outline': 'Unified C3',
  }),

  _Part('Generic Fly Daughterboard', 'OEM', 'Daughterboard', {
    'connector_type': 'USB-C',
    'db_compatibility': 'Fly DB',
    'db_outline': 'Fly DB',
  }),

  // switches
  // insert bottom out force manually
  _Part('MX2A Black Linear Switch', 'Cherry', 'Switch', {
    'stem_type': 'MX-stem',
    'bottom_out_force': '80g',
    'technology': 'MX (Mechanical)',
  }),

  _Part('MX1A Black Clear-Top Linear Switch', 'Cherry', 'Switch', {
    'stem_type': 'MX-stem',
    'bottom_out_force': '80g',
    'technology': 'MX (Mechanical)',
  }),

  _Part('MX2A Orange Linear Switch', 'Cherry', 'Switch', {
    'stem_type': 'MX-stem',
    'bottom_out_force': '70g',
    'technology': 'MX (Mechanical)',
  }),

  _Part('MX1A Red Linear Switch', 'Cherry', 'Switch', {
    'stem_type': 'MX-stem',
    'bottom_out_force': '60g',
    'technology': 'MX (Mechanical)',
  }),

  _Part('MX1A Brown Tactile Switch', 'Cherry', 'Switch', {
    'stem_type': 'MX-stem',
    'bottom_out_force': '60g',
    'technology': 'MX (Mechanical)',
  }),

  _Part('MX1A Blue Clicky Switch', 'Cherry', 'Switch', {
    'stem_type': 'MX-stem',
    'bottom_out_force': '64g',
    'technology': 'MX (Mechanical)',
  }),

  _Part('Milky Yellow Pro Linear Switch', 'Gateron', 'Switch', {
    'stem_type': 'MX-stem',
    'bottom_out_force': '62g',
    'technology': 'MX (Mechanical)',
  }),

  _Part('Type R Tactile Switch', 'Gateron', 'Switch', {
    'stem_type': 'MX-stem',
    'bottom_out_force': '60g',
    'technology': 'MX (Mechanical)',
  }),

  _Part('Raw HE Linear Switch', 'GEONWORKS', 'Switch', {
    'stem_type': 'MX-stem',
    'bottom_out_force': '50g',
    'technology': 'HE (Hall Effect)',
  }),

  _Part('Raptor HE Linear Switch', 'GEONWORKS', 'Switch', {
    'stem_type': 'MX-stem',
    'bottom_out_force': '52g',
    'technology': 'HE (Hall Effect)',
  }),

  _Part('SKCM Orange Tactile Switch', 'Alps Electric Co.', 'Switch', {
    'stem_type': 'Alps-stem',
    'bottom_out_force': '62.5g',
    'technology': 'Alps',
  }),

  // stabilizers
  _Part('Knight V4 Clip-In Stabilizers', 'SwagKeys', 'Stabilizer', {
    'stabilizer_mount': 'PCB-mount',
  }),

  _Part(
    'Typeplus x YIKB Screw-In Stabilizers',
    'Typeplus x YIKB',
    'Stabilizer',
    {'stabilizer_mount': 'PCB-mount'},
  ),

  _Part('TX Plate Mount Stabilizers', 'TX', 'Stabilizer', {
    'stabilizer_mount': 'Plate-mount',
  }),

  // keycaps
  _Part('White on Black (WoB) Keycaps', 'GMK', 'Keycap', {
    'profile': 'Cherry',
    'material': 'ABS',
    'stem_type': 'MX-stem',
  }),

  _Part('Black Snail Keycaps', 'GMK', 'Keycap', {
    'profile': 'Cherry',
    'material': 'ABS',
    'stem_type': 'MX-stem',
  }),

  _Part('Villanelle Keycaps', 'GMK', 'Keycap', {
    'profile': 'Cherry',
    'material': 'ABS',
    'stem_type': 'MX-stem',
  }),

  _Part('Katakana Keycaps', 'Alephkey', 'Keycap', {
    'profile': 'Cherry',
    'material': 'PBT',
    'stem_type': 'MX-stem',
  }),

  _Part('Alps Keycaps', 'Tai-Hao', 'Keycap', {
    'profile': 'OEM',
    'material': 'ABS',
    'stem_type': 'Alps-stem',
  }),

  // cables
  _Part('Black Straight USB-C Cable', 'UGREEN', 'Cable', {
    'connector_type': 'USB-C',
  }),
  _Part('Red Coiled USB-C Cable', 'OEM', 'Cable', {'connector_type': 'USB-C'}),
  _Part('Black Straight Micro-USB Cable', 'OEM', 'Cable', {
    'connector_type': 'Micro-USB',
  }),
];

// a kit and which categories get its name as a kit option
class _Kit {
  final String name;
  final List<String> categories;
  const _Kit(this.name, this.categories);
}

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
  _Rule('Plate', 'Case', 'layout', 'layout', 'equals'), // 13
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
    // create the kit options so the dropdowns have them
    for (final kit in _kits) {
      for (final category in kit.categories) {
        await db.addSpecOption('$category.kit', kit.name);
      }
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

// lists every problem found in the template data, an empty list means it is consistent
List<String> checkSeedData() {
  final problems = <String>[];

  // kit names per category, built from _kits
  final declaredKits = <String, Set<String>>{};
  for (final kit in _kits) {
    for (final category in kit.categories) {
      if (!kitCategories.contains(category)) {
        problems.add(
          'kit "${kit.name}" lists $category, which cannot be in a kit',
        );
      }
      declaredKits.putIfAbsent(category, () => {}).add(kit.name);
    }
  }

  final seen = <String>{};

  for (final part in _catalogue) {
    final label = '${part.category} "${part.name}"';

    if (!seen.add('${part.category}|${part.name}')) {
      problems.add('$label appears more than once');
    }

    final fields = categorySpecFields[part.category];
    if (fields == null) {
      problems.add('$label has a category that is not in categorySpecFields');
      continue;
    }

    var saysKitIncluded = false;

    for (final entry in part.specs.entries) {
      final key = entry.key;
      final value = entry.value;
            // notes are free text on every category
      if (key == 'notes') continue;

      if (!fields.contains(key)) {
        problems.add(
          '$label has "$key", which is not a field of ${part.category}',
        );
        continue;
      }

      final config = configFor(part.category, key);

      // multi select fields hold several options separated by commas
      final tokens = config.type == SpecFieldType.multiSelect
          ? splitValues(value)
          : [value];

      if (tokens.any(isKitIncluded)) saysKitIncluded = true;
      if (config.type == SpecFieldType.text) continue;

      if (key == kitKey) {
        final declared = declaredKits[part.category] ?? const <String>{};
        if (!declared.contains(value)) {
          problems.add(
            '$label has kit "$value", which _kits does not declare for ${part.category}',
          );
        }
        continue;
      }

      for (final token in tokens) {
        if (!config.options.contains(token)) {
          problems.add(
            '$label has $key "$token", which is not one of its options',
          );
        }
      }

      if (config.type == SpecFieldType.multiSelect) {
        if (value != tokens.join(', ')) {
          problems.add(
            '$label writes $key as "$value", expected "${tokens.join(', ')}"',
          );
        }
        if (tokens.length != tokens.toSet().length) {
          problems.add('$label lists the same $key option twice');
        }
        if (tokens.length > 1 && tokens.contains(notSupported)) {
          problems.add(
            '$label combines "$notSupported" with other $key options',
          );
        }
      }
    }

    // with the kit missing the engine marks it incompatible
    if (saysKitIncluded &&
        kitCategories.contains(part.category) &&
        (part.specs[kitKey] ?? '').isEmpty) {
      problems.add('$label says "included with kit" but has no kit');
    }
  }

  // every rule has to point at fields that exist on both categories
  void checkRuleField(_Rule rule, String category, String key) {
    if (!(categorySpecFields[category]?.contains(key) ?? false)) {
      problems.add(
        'rule ${rule.categoryA}/${rule.categoryB} uses "$key", which is not a field of $category',
      );
    }
  }

  for (final rule in _rules) {
    checkRuleField(rule, rule.categoryA, rule.specKeyA);
    checkRuleField(rule, rule.categoryB, rule.specKeyB);
  }

  return problems;
}
