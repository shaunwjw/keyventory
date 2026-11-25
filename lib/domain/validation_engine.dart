import '../data/app_database.dart';
import 'spec_field_config.dart';
import 'validation_result.dart';

enum _Verdict { match, manual, mismatch, needsKit }

// a verdict plus a bit of explanation for the message when theres one
class _Outcome {
  final _Verdict verdict;
  final String detail;
  const _Outcome(this.verdict, [this.detail = '']);
}

List<ValidationResult> validateBuild({
  required List<Component> components,
  required List<ComponentSpec> allSpecs,
  required List<CompatibilityRule> rules,
  Set<String> confirmedPairs = const {},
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
    final applicableRules = rules.where(
      (r) =>
          r.categoryA == component.category ||
          r.categoryB == component.category,
    );

    CompatibilityStatus status = CompatibilityStatus.compatible;
    final messages = <String>[];
    final conflicting = <int>{};
    final manualWith = <int>{};
    final confirmed = <int>{};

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

      final kitA = specValue(partA.id, kitKey);
      final kitB = specValue(partB.id, kitKey);

      // required value rules skip the normal matching and the kit logic
      final mustBe = rule.requiredValueB;
      final _Outcome outcome;
      if (mustBe != null) {
        outcome = _Outcome(
          bValue.toLowerCase() == mustBe.toLowerCase()
              ? _Verdict.match
              : _Verdict.mismatch,
        );
      } else {
        outcome = _compare(
          rule.operator,
          partA,
          partB,
          aValue,
          bValue,
          kitA,
          kitB,
        );
      }

      // a manual check the user confirmed for this pair counts as a match
      var verdict = outcome.verdict;
      if (verdict == _Verdict.manual &&
          confirmedPairs.contains(pairKey(partA.id, partB.id))) {
        confirmed.add(otherComponent.id);
        verdict = _Verdict.match;
      }

      switch (verdict) {
        case _Verdict.match:
          break;
        case _Verdict.manual:
          manualWith.add(otherComponent.id);
          status = _worse(status, CompatibilityStatus.manualCheck);
          messages.add(
            'Check ${labelFor(rule.specKeyA).toLowerCase()} between '
            '${partA.name} and ${partB.name} manually.',
          );
        case _Verdict.needsKit:
          // nothing links the two parts to the same kit, so treated as a mismatch
          status = _worse(status, CompatibilityStatus.incompatible);
          conflicting.add(otherComponent.id);
          final noKit = <String>[
            if (kitA == null) partA.name,
            if (kitB == null) partB.name,
          ];
          messages.add(
            '${component.name} does not fit ${otherComponent.name}: both say '
            '"included with kit" but ${noKit.join(' and ')} '
            '${noKit.length == 1 ? 'has' : 'have'} no kit set.',
          );
        case _Verdict.mismatch:
          status = _worse(status, CompatibilityStatus.incompatible);
          conflicting.add(otherComponent.id);
          if (mustBe != null) {
            messages.add(
              '${partA.name} is $aValue but ${partB.name} has '
              '${labelFor(rule.specKeyB).toLowerCase()} set to $bValue.',
            );
          } else if (outcome.detail.isNotEmpty) {
            messages.add(
              '${component.name} does not fit ${otherComponent.name} '
              '(${outcome.detail}).',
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

    results.add(
      ValidationResult(
        componentId: component.id,
        status: status,
        message: messages.isEmpty ? 'Compatible' : messages.join(' '),
        conflictsWith: conflicting.toList(),
        manualWith: manualWith.toList(),
        confirmedWith: confirmed.toList(),
      ),
    );
  }

  return results;
}

// values can be a comma separated list, a side with several values fits if any of them fits
_Outcome _compare(
  String operator,
  Component partA,
  Component partB,
  String aValue,
  String bValue,
  String? kitA,
  String? kitB,
) {
  final aTokens = splitValues(aValue);
  final bTokens = splitValues(bValue);

  // one value on each side is the normal case
  if (aTokens.length <= 1 && bTokens.length <= 1) {
    return _compareOne(operator, partA, partB, aValue, bValue, kitA, kitB);
  }

  // every pairing is judged on its own and the best result wins
  _Outcome? best;
  for (final a in aTokens) {
    for (final b in bTokens) {
      final outcome = _compareOne(operator, partA, partB, a, b, kitA, kitB);
      if (best == null || _rank(outcome.verdict) < _rank(best.verdict)) {
        best = outcome;
      }
    }
  }
  return best ?? const _Outcome(_Verdict.mismatch);
}

// lower is better
int _rank(_Verdict verdict) => switch (verdict) {
  _Verdict.match => 0,
  _Verdict.manual => 1,
  _Verdict.needsKit => 2,
  _Verdict.mismatch => 3,
};

_Outcome _compareOne(
  String operator,
  Component partA,
  Component partB,
  String aValue,
  String bValue,
  String? kitA,
  String? kitB,
) {
  final aFromKit = isKitIncluded(aValue);
  final bFromKit = isKitIncluded(bValue);
  // a universal value follows a common standard, so the kit rules never rule it out
  final involvesUniversal = isUniversal(aValue) || isUniversal(bValue);

  // both say included with kit
  if (aFromKit && bFromKit) {
    // categories that cant carry a kit cant be checked, so trust the user
    if (!kitCategories.contains(partA.category) ||
        !kitCategories.contains(partB.category)) {
      return const _Outcome(_Verdict.match);
    }

    final sameKit =
        kitA != null &&
        kitB != null &&
        kitA.toLowerCase() == kitB.toLowerCase();
    if (sameKit) return const _Outcome(_Verdict.match);

    // different or missing kits, a universal part can still fit so it only needs a look
    if (involvesUniversal) return const _Outcome(_Verdict.manual);

    if (kitA == null || kitB == null) return const _Outcome(_Verdict.needsKit);
    return _Outcome(
      _Verdict.mismatch,
      '${partA.name} is from the "$kitA" kit, ${partB.name} is from "$kitB"',
    );
  }

  // exactly one side is from a kit
  if (aFromKit != bFromKit) {
    final proprietaryPart = isProprietaryKit(aValue)
        ? partA
        : (isProprietaryKit(bValue) ? partB : null);
    // a proprietary kit part only fits its own kit, a universal other side is the exception
    if (proprietaryPart != null && !involvesUniversal) {
      return _Outcome(
        _Verdict.mismatch,
        '${proprietaryPart.name} is proprietary and only fits parts from its own kit',
      );
    }
    // everything else cant be verified
    return const _Outcome(_Verdict.manual);
  }

  // plain proprietary or universal, cant tell so ask for a manual check
  if (isManualCheck(aValue) || isManualCheck(bValue)) {
    return const _Outcome(_Verdict.manual);
  }

  switch (operator) {
    case 'equals':
      return aValue.trim().toLowerCase() == bValue.trim().toLowerCase()
          ? const _Outcome(_Verdict.match)
          : const _Outcome(_Verdict.mismatch);
    default:
      return const _Outcome(_Verdict.mismatch);
  }
}

// severity follows the enum order: compatible, manualCheck, partial, incompatible
CompatibilityStatus _worse(
  CompatibilityStatus current,
  CompatibilityStatus candidate,
) => candidate.index > current.index ? candidate : current;
