class CaseTypePredictionResult {
  final String caseTypeId;
  final String caseTypeName;
  final String probability;
  final bool imageUsed;
  final List<String> allProbabilities;

  const CaseTypePredictionResult({
    required this.caseTypeId,
    required this.caseTypeName,
    required this.probability,
    required this.imageUsed,
    required this.allProbabilities,
  });

  factory CaseTypePredictionResult.fromJson(Map<String, dynamic> json) {
    return CaseTypePredictionResult(
      caseTypeId: json['case_type_id']?.toString() ?? '',
      caseTypeName: json['case_type_name']?.toString() ?? 'غير معروف',
      probability: json['probability']?.toString() ?? '',
      imageUsed: json['image_used'] == true,
      allProbabilities:
          (json['all_probabilities'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}
