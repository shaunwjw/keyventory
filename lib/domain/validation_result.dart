enum CompatibilityStatus { compatible, manualCheck, partial, incompatible }

class ValidationResult {
  final int componentId;
  final CompatibilityStatus status;
  final String message;
  // ids of parts this one definitely does not fit with
  final List<int> conflictsWith;

  const ValidationResult({
    required this.componentId,
    required this.status,
    required this.message,
    this.conflictsWith = const [],
  });
}