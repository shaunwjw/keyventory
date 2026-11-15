import '../data/app_database.dart';
import 'spec_field_config.dart';
import 'validation_result.dart';

enum _Verdict { match, manual, mismatch }

List<ValidationResult> validateBuild({
  required List<Component> components,
  required List<ComponentSpec> allSpecs,
  required List<CompatibilityRule> rules,
}) {
  final specsByComponent = <int, List<ComponentSpec>>{};
  for (final spec in allSpecs) {
    specsByComponent.putIfAbsent(spec.componentId, () => []).add(spec);
  }

  // blank counts as not filled in
  String? specValue(int componentId, String key) {
    for (final s in specsByComponent[componentId] ?? const <ComponentSpec>[]) {
      if (s.specKey == key) {
        final v = s.specValue.trim();
        return v.isEmpty ? null : v;
      }
    }
    return null;
  }

  final results = <ValidationResult>[];

  for (final component in components) {
    final applicableRules = rules.where((r) =>
        r.categoryA == component.category || r.categoryB == component.category);

    CompatibilityStatus status = CompatibilityStatus.compatible;
    final messages = <String>[];
    final conflicting = <int>{};

    for (final rule in applicableRules) {
      // skipped when the build has this category (rule 4 and daughterboards)
      final skip = rule.skipIfPresent;
      if (skip != null && components.any((c) => c.category == skip)) continue;

      final isSideA = rule.categoryA == component.category;
      final otherCategory = isSideA ? rule.categoryB : rule.categoryA;

      final otherComponent = components
          .where((c) => c.category == otherCategory)
          .cast<Component?>()
          .firstWhere((c) => c != null, orElse: () => null);

      if (otherComponent == null) continue; // nothing to compare against yet

      // a is the part on the a side of the rule, b is the other one
      final partA = isSideA ? component : otherComponent;
      final partB = isSideA ? otherComponent : component;
      final aValue = specValue(partA.id, rule.specKeyA);
      final bValue = specValue(partB.id, rule.specKeyB);

      // conditional rule: only applies when a has the right value
      final onlyWhen = rule.onlyWhenValueA;
      if (onlyWhen != null &&
          aValue != null &&
          aValue.toLowerCase() != onlyWhen.toLowerCase()) {
        continue;
      }

      if (aValue == null || bValue == null) {
        status = _worse(status, CompatibilityStatus.partial);
        final missing = <String>[
          if (aValue == null)
            '${partA.name} has no "${labelFor(rule.specKeyA).toLowerCase()}" set',
          // b only matters once we know the rule applies
          if (bValue == null && (onlyWhen == null || aValue != null))
            '${partB.name} has no "${labelFor(rule.specKeyB).toLowerCase()}" set',
        ];
        messages.add(
          'Cannot check ${component.name} against ${otherComponent.name}: '
          '${missing.join(' and ')}.',
        );
        continue;
      }

      // required value rules skip the normal matching and the bundle logic
      final mustBe = rule.requiredValueB;
      final _Verdict verdict = mustBe != null
          ? (bValue.toLowerCase() == mustBe.toLowerCase()
              ? _Verdict.match
              : _Verdict.mismatch)
          : _compare(rule.operator, aValue, bValue);

      switch (verdict) {
        case _Verdict.match:
          break;
        case _Verdict.manual:
          status = _worse(status, CompatibilityStatus.manualCheck);
          messages.add(
            'Check ${labelFor(rule.specKeyA).toLowerCase()} between '
            '${partA.name} and ${partB.name} manually.',
          );
        case _Verdict.mismatch:
          status = _worse(status, CompatibilityStatus.incompatible);
          conflicting.add(otherComponent.id);
          if (mustBe != null) {
            messages.add(
              '${partA.name} is $aValue but ${partB.name} has '
              '${labelFor(rule.specKeyB).toLowerCase()} set to $bValue.',
            );
          } else {
            final thisValue = isSideA ? aValue : bValue;
            final otherValue = isSideA ? bValue : aValue;
            final thisKey = isSideA ? rule.specKeyA : rule.specKeyB;
            messages.add(
              '${component.name} does not fit ${otherComponent.name} '
              '(${labelFor(thisKey).toLowerCase()}: $thisValue vs $otherValue).',
            );
          }
      }
    }

    results.add(ValidationResult(
      componentId: component.id,
      status: status,
      message: messages.isEmpty ? 'Compatible' : messages.join(' '),
      conflictsWith: conflicting.toList(),
    ));
  }

  return results;
}

_Verdict _compare(String operator, String a, String b) {
  // kit included on either side means the user says it comes in the kit
  if (isKitIncluded(a) || isKitIncluded(b)) return _Verdict.match;
  // plain proprietary or universal, cant tell so ask for a manual check
  if (isManualCheck(a) || isManualCheck(b)) return _Verdict.manual;

  switch (operator) {
    case 'equals':
      return a.trim().toLowerCase() == b.trim().toLowerCase()
          ? _Verdict.match
          : _Verdict.mismatch;
    default:
      return _Verdict.mismatch;
  }
}

// severity follows the enum order: compatible, manualCheck, partial, incompatible
CompatibilityStatus _worse(
  CompatibilityStatus current,
  CompatibilityStatus candidate,
) =>
    candidate.index > current.index ? candidate : current;