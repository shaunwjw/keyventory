import 'package:flutter/material.dart';
import '../domain/validation_result.dart';

// colours and labels for the four statuses, used by a few screens
const Map<CompatibilityStatus, Color> statusColors = {
  CompatibilityStatus.compatible: Colors.green,
  CompatibilityStatus.manualCheck: Colors.blue,
  CompatibilityStatus.partial: Colors.orange,
  CompatibilityStatus.incompatible: Colors.red,
};

const Map<CompatibilityStatus, String> statusLabels = {
  CompatibilityStatus.compatible: 'Compatible',
  CompatibilityStatus.manualCheck: 'Check manually',
  CompatibilityStatus.partial: 'Partially Compatible',
  CompatibilityStatus.incompatible: 'Incompatible',
};