import '../data/app_database.dart';
import 'validation_result.dart';

// slots that need to be filled for a build to count as complete
const List<String> requiredSlots = [
  'PCB',
  'Case',
  'Plate',
  'Switch',
  'Stabilizer',
  'Keycap',
];

// order the sections show up in on the build details screen
const List<String> buildSlotOrder = [
  'Case',
  'Keycap',
  'Switch',
  'Plate',
  'Stabilizer',
  'PCB',
  'Daughterboard',
  'Cable',  
];

// categories that ask how many when assigned, everything else just gets 1
const Set<String> quantityPromptCategories = {'Switch'};

class BuildReport {
  final List<Component> components;
  final List<ValidationResult> results;

  const BuildReport({required this.components, required this.results});

  int get filledSlots => requiredSlots
      .where((slot) => components.any((c) => c.category == slot))
      .length;

  double get progress => filledSlots / requiredSlots.length;

  // pairs of parts that dont fit, a bad pair counts once not twice
  int get conflicts {
    final pairs = <String>{};
    for (final r in results) {
      for (final other in r.conflictsWith) {
        final low = r.componentId < other ? r.componentId : other;
        final high = r.componentId < other ? other : r.componentId;
        pairs.add('$low-$high');
      }
    }
    return pairs.length;
  }

  // parts we couldnt fully verify, manual check or missing info
  int get toCheck => results
      .where((r) =>
          r.status == CompatibilityStatus.manualCheck ||
          r.status == CompatibilityStatus.partial)
      .length;

  // short text for the cards, like "1 conflict, 2 to check"
  String get issuesText {
    final parts = <String>[];
    if (conflicts > 0) {
      parts.add(conflicts == 1 ? '1 conflict' : '$conflicts conflicts');
    }
    if (toCheck > 0) parts.add('$toCheck to check');
    return parts.isEmpty ? 'no issues' : parts.join(', ');
  }

  CompatibilityStatus statusOf(int componentId) {
    for (final r in results) {
      if (r.componentId == componentId) return r.status;
    }
    return CompatibilityStatus.compatible;
  }
}