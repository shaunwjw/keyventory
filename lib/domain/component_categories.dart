const Map<String, List<String>> categorySpecFields = {
  'PCB': ['layout', 'technology', 'hotswap/solder', 'pcb_outline', 'connector_type', 'stabilizer_support', 'mounting', 'thickness', 'db_compatibility'],
  'Switch': ['stem_type', 'bottom_out_force', 'technology'],
  'Case': ['layout', 'pcb_outline', 'mounting', 'db_outline'],
  'Stabilizer': ['stabilizer_mount'],
  'Keycap': ['profile', 'material', 'stem_type'],
  'Plate': ['material', 'mounting', 'layout', 'stabilizer_support'],
  'Daughterboard': ['connector_type', 'db_compatibility', 'db_outline'],
  'Cable': ['connector_type'],
};