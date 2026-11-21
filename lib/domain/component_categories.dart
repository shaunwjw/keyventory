const Map<String, List<String>> categorySpecFields = {
  'PCB': ['layout', 'technology', 'hotswap/solder', 'pcb_outline', 'connector_type', 'stabilizer_support', 'mounting', 'thickness', 'db_compatibility', 'kit'],
  'Switch': ['stem_type', 'bottom_out_force', 'technology'],
  'Case': ['layout', 'pcb_outline', 'mounting', 'db_outline', 'kit'],
  'Stabilizer': ['stabilizer_mount'],
  'Keycap': ['profile', 'material', 'stem_type'],
  'Plate': ['material', 'mounting', 'layout', 'stabilizer_support', 'kit'],
  'Daughterboard': ['connector_type', 'db_compatibility', 'db_outline', 'kit'],
  'Cable': ['connector_type'],
};

// true for categories the user made, every built in one has spec fields
bool isCustomCategory(String category) =>
    !categorySpecFields.containsKey(category);