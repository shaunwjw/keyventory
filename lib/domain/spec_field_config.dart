// describes how each spec field is entered in the form, and which special
// values the validation engine treats differently

enum SpecFieldType { text, dropdown }

// the four bundle options
//add them to any field's options list
const String proprietaryKit = 'Proprietary (included with kit)';
const String universalKit = 'Universal (included with kit)';
const String proprietaryManual = 'Proprietary';
const String universalManual = 'Universal';

const List<String> kitIncludedOptions = [proprietaryKit, universalKit];
const List<String> manualCheckOptions = [proprietaryManual, universalManual];
const List<String> bundleOptions = [
  proprietaryKit,
  universalKit,
  proprietaryManual,
  universalManual,
];

bool isKitIncluded(String value) => kitIncludedOptions.contains(value);
bool isManualCheck(String value) => manualCheckOptions.contains(value);

class SpecFieldConfig {
  final SpecFieldType type;
  final List<String> options;

  const SpecFieldConfig.text()
      : type = SpecFieldType.text,
        options = const [];
  const SpecFieldConfig.dropdown(this.options)
      : type = SpecFieldType.dropdown;
}

// TODO: replace these placeholder options
const _layoutOptions = ['60%', '65%', '75%', '80%/TKL', '96%','100%/Full-size'];
const _technologyOptions = ['MX (Mechanical)', 'HE (Hall Effect)', 'Alps'];
const _hotswapOptions = ['Hotswap', 'Solder'];
const _pcbOutlineOptions = ['GH60', 'H60', 'H87', 'H88', ...bundleOptions];
const _connectorOptions = ['USB-C', 'Micro-USB', 'Mini-USB'];
const _stabilizerOptions = ['Plate-mount','PCB-mount'];
const _mountingOptions = [...bundleOptions];
const _thicknessOptions = ['1.2mm', '1.6mm'];
const _stemOptions = ['MX-stem', 'Alps-stem'];
const _dbOutlineOptions = ['Not supported', 'Unified C3/C4/C5', 'Fly DB', ...bundleOptions];
const _profileOptions = ['Cherry', 'DCS', 'OEM', 'XDA', 'SA'];
const _keycapMaterialOptions = ['ABS', 'PBT'];
const _plateMaterialOptions = ['Aluminum', 'Carbon Fiber', 'Polycarbonate', 'FR4'];
const _dbCompatibilityOptions = ['Not supported', 'Unified C3/C4/C5', 'Fly DB',...bundleOptions];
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
};

SpecFieldConfig configFor(String category, String key) =>
    specFieldConfigs['$category.$key'] ??
    specFieldConfigs[key] ??
    const SpecFieldConfig.text();

// 'layout' or 'Keycap.material': the id that custom options are stored under
String configIdFor(String category, String key) =>
    specFieldConfigs.containsKey('$category.$key') ? '$category.$key' : key;

// 'pcb_outline' -> 'Pcb outline'
String labelFor(String key) {
  final spaced = key.replaceAll('_', ' ');
  return spaced[0].toUpperCase() + spaced.substring(1);
}

