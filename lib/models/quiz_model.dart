// lib/models/quiz_model.dart
import 'package:firebase_database/firebase_database.dart';

class Quiz {
  final String id;
  final String title;
  final String courseId;
  final Map<String, dynamic> questions;
  final DateTime? createdAt;

  Quiz({
    required this.id,
    required this.title,
    required this.courseId,
    required this.questions,
    this.createdAt,
  });

  factory Quiz.fromMap(String id, Map<String, dynamic> map) {
    return Quiz(
      id: id,
      title: map['title'] ?? '',
      courseId: map['courseId'] ?? '',
      questions: map['questions'] ?? {},
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'courseId': courseId,
      'questions': questions,
      if (createdAt == null) 'createdAt': ServerValue.timestamp,
    };
  }

  int get questionCount => questions.length;
}