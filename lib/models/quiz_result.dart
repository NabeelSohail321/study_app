class QuizResult {
  final int score;
  final int total;
  final DateTime timestamp;

  QuizResult({
    required this.score,
    required this.total,
    required this.timestamp,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      score: json['score'] ?? 0,
      total: json['total'] ?? 0,
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'total': total,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
