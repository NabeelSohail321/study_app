import 'package:study_app/models/quiz_result.dart';

class UserProgress {
  final Map<String, QuizResult> quizzesTaken;

  UserProgress({
    this.quizzesTaken = const {},
  });

  factory UserProgress.fromJson(Map<String, dynamic> json) {
    return UserProgress(
      quizzesTaken: (json['quizzesTaken'] as Map?)?.map(
            (key, value) => MapEntry(
          key,
          QuizResult.fromJson(Map<String, dynamic>.from(value)),
        ),
      ) ??
          {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'quizzesTaken': quizzesTaken.map((key, value) => MapEntry(key, value.toJson())),
    };
  }
}
