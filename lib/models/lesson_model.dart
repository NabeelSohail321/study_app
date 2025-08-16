// models/lesson_model.dart
class Lesson {
  final String id;
  final String title;
  final String description; // Added
  final String chapterId;
  final String videoUrl;
  final String noteBase64;
  String? quizId;

  Lesson({
    required this.id,
    required this.title,
    required this.description, // Added
    required this.chapterId,
    required this.videoUrl,
    required this.noteBase64,
    this.quizId
  });

  factory Lesson.fromMap(String id, Map<String, dynamic> map) {
    return Lesson(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '', // Added
      chapterId: map['chapterId'] ?? '',
      videoUrl: map['videoUrl'] ?? '',
      noteBase64: map['noteBase64'] ?? '',
      quizId: map['quizId'] ?? ''
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description, // Added
      'chapterId': chapterId,
      'videoUrl': videoUrl,
      'noteBase64': noteBase64,
    };
  }
}