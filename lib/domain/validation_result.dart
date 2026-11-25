enum CompatibilityStatus { compatible, manualCheck, partial, incompatible }

// order independent key for two part ids, used for confirmed pairs
String pairKey(int a, int b) => a < b ? '$a-$b' : '$b-$a';

class ValidationResult {
  final int componentId;
  final CompatibilityStatus status;
  final String message;
  // ids of parts this one definitely does not fit with
  final List<int> conflictsWith;
  // parts this one still needs a manual check against
  final List<int> manualWith;
  // parts whose manual check the user already confirmed
  final List<int> confirmedWith;

  const ValidationResult({
    required this.componentId,
    required this.status,
    required this.message,
    this.conflictsWith = const [],
    this.manualWith = const [],
    this.confirmedWith = const [],
  });
}