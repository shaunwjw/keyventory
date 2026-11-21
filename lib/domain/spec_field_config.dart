// describes how each spec field is entered in the form, and which special
// values the validation engine treats differently

enum SpecFieldType { text, dropdown, multiSelect }

// the four bundle options
//add them to any field's options list
const String proprietaryKit = 'Proprietary (included with kit)';
const String universalKit = 'Universal (included with kit)';
const String proprietaryManual = 'Proprietary';
const String universalManual = 'Universal';
// db option that cant be combined with any other
const String notSupported = 'Not supported';

const List<String> kitIncludedOptions = [proprietaryKit, universalKit];
const List<String> manualCheckOptions = [proprietaryManual, universalManual];
const List<String> bundleOptions = [
  proprietaryKit,
  universalKit,
  proprietaryManual,
  universalManual,
];

// the spec key a part uses to say which kit it belongs to
const String kitKey = 'kit';

// categories that can be part of a kit
const Set<String> kitCategories = {'PCB', 'Case', 'Plate', 'Daughterboard'};

// what a case can say its kit also includes, the case itself is always in
const List<String> kitIncludableCategories = ['PCB', 'Plate', 'Daughterboard'];

bool isKitIncluded(String value) => kitIncludedOptions.contains(value);
bool isProprietaryKit(String value) => value == proprietaryKit;
// both universal values, a universal part follows a common standard
bool isUniversal(String value) =>
    value == universalKit || value == universalManual;
bool isManualCheck(String value) => manualCheckOptions.contains(value);

class SpecFieldConfig {
  final SpecFieldType type;
  final List<String> options;
  // custom options are stored under this id when it differs from the plain key
  final String? optionsId;

  const SpecFieldConfig.text()
    : type = SpecFieldType.text,
      options = const [],
      optionsId = null;
  const SpecFieldConfig.dropdown(this.options)
    : type = SpecFieldType.dropdown,
      optionsId = null;
  const SpecFieldConfig.multi(this.options, {this.optionsId})
    : type = SpecFieldType.multiSelect;
}

const _layoutOptions = [
  '60%',
  '65%',
  '75%',
  '80%/TKL',
  '96%',
  '100%/Full-size',
];
const _technologyOptions = ['MX (Mechanical)', 'HE (Hall Effect)', 'Alps'];
const _hotswapOptions = ['Hotswap', 'Solder'];
const _pcbOutlineOptions = ['GH60', 'H60', 'H87', 'H88', ...bundleOptions];
const _connectorOptions = ['USB-C', 'Micro-USB', 'Mini-USB'];
const _stabilizerOptions = ['Plate-mount', 'PCB-mount'];
const _mountingOptions = [...bundleOptions];
const _thicknessOptions = ['1.2mm', '1.6mm'];
const _stemOptions = ['MX-stem', 'Alps-stem'];
const _dbOutlineOptions = [
  'Not supported',
  'Unified C3',
  'Fly DB',
  ...bundleOptions,
];
const _profileOptions = ['Cherry', 'DCS', 'OEM', 'XDA', 'SA'];
const _keycapMaterialOptions = ['ABS', 'PBT'];
const _plateMaterialOptions = [
  'Aluminum',
  'Carbon Fiber',
  'Polycarbonate',
  'FR4',
];
const _dbCompatibilityOptions = [
  'Not supported',
  'Unified C3',
  'Fly DB',
  ...bundleOptions,
];
const _stabilizerSupportOptions = ['Yes', 'No'];

// keyed by spec key. "Category.key" entries override the plain key, which is
// how Keycap material and Plate material get different option lists.
// A key that isn't listed here is a plain text field
const Map<String, SpecFieldConfig> specFieldConfigs = {
  'layout': SpecFieldConfig.dropdown(_layoutOptions),
  'technology': SpecFieldConfig.dropdown(_technologyOptions),
  'hotswap/solder': SpecFieldConfig.dropdown(_hotswapOptions),
  'pcb_outline': SpecFieldConfig.dropdown(_pcbOutlineOptions),
  'connector_type': SpecFieldConfig.dropdown(_connectorOptions),
  'stabilizer_mount': SpecFieldConfig.dropdown(_stabilizerOptions),
  'stabilizer_support': SpecFieldConfig.dropdown(_stabilizerSupportOptions),
  'mounting': SpecFieldConfig.dropdown(_mountingOptions),
  'thickness': SpecFieldConfig.dropdown(_thicknessOptions),
  'stem_type': SpecFieldConfig.dropdown(_stemOptions),
  'db_outline': SpecFieldConfig.dropdown(_dbOutlineOptions),
  'profile': SpecFieldConfig.dropdown(_profileOptions),
  'Keycap.material': SpecFieldConfig.dropdown(_keycapMaterialOptions),
  'Plate.material': SpecFieldConfig.dropdown(_plateMaterialOptions),
  'db_compatibility': SpecFieldConfig.dropdown(_dbCompatibilityOptions),
  'PCB.kit': SpecFieldConfig.dropdown([]),
  'Case.kit': SpecFieldConfig.dropdown([]),
  'Plate.kit': SpecFieldConfig.dropdown([]),
  'Daughterboard.kit': SpecFieldConfig.dropdown([]),
  'PCB.pcb_outline': SpecFieldConfig.multi(
    _pcbOutlineOptions,
    optionsId: 'pcb_outline',
  ),
  'PCB.db_compatibility': SpecFieldConfig.multi(
    _dbCompatibilityOptions,
    optionsId: 'db_compatibility',
  ),
};

SpecFieldConfig configFor(String category, String key) =>
    specFieldConfigs['$category.$key'] ??
    specFieldConfigs[key] ??
    const SpecFieldConfig.text();


// 'layout' or 'Keycap.material': the id that custom options are stored under
String configIdFor(String category, String key) {
  final override = specFieldConfigs['$category.$key'];
  if (override == null) return key;
  return override.optionsId ?? '$category.$key';
}

// 'pcb_outline' -> 'Pcb outline'
String labelFor(String key) {
  final spaced = key.replaceAll('_', ' ');
  return spaced[0].toUpperCase() + spaced.substring(1);
}

// 'A, B' becomes ['A', 'B'], a single value comes back as a one item list
List<String> splitValues(String value) => value
    .split(',')
    .map((v) => v.trim())
    .where((v) => v.isNotEmpty)
    .toList();