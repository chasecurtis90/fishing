/// Result of evaluating a [FishingConditionAlert] against live conditions.
class ConditionMatchResult {
  const ConditionMatchResult({
    required this.matches,
    required this.summary,
    required this.details,
  });

  final bool matches;
  final String summary;
  final List<ConditionMatchDetail> details;
}

class ConditionMatchDetail {
  const ConditionMatchDetail({
    required this.label,
    required this.passed,
    required this.explanation,
  });

  final String label;
  final bool passed;
  final String explanation;
}
