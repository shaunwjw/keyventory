import '../data/app_database.dart';
import 'validation_engine.dart';
import 'validation_result.dart';

class Recommendation {
  final Component component;
  final ValidationResult result;

  const Recommendation(this.component, this.result);
}

List<Recommendation> rankCandidates({
  required List<Component> buildComponents,
  required List<Component> candidates,
  required List<ComponentSpec> allSpecs,
  required List<CompatibilityRule> rules,
}) {
  final recommendations = <Recommendation>[];

  for (final candidate in candidates) {
    final results = validateBuild(
      components: [...buildComponents, candidate],
      allSpecs: allSpecs,
      rules: rules,
    );
    final result = results.firstWhere((r) => r.componentId == candidate.id);
    recommendations.add(Recommendation(candidate, result));
  }

  recommendations.sort((a, b) {
    final byStatus = a.result.status.index.compareTo(b.result.status.index);
    if (byStatus != 0) return byStatus;
    return a.component.name.compareTo(b.component.name);
  });

  return recommendations;
}