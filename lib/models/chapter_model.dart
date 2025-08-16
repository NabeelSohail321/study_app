// models/chapter_model.dart
class Chapter {
  final String id;
  final String title;
  final String courseId;
  final List<String> lessons;

  Chapter({
    required this.id,
    required this.title,
    required this.courseId,
    required this.lessons,
  });

  factory Chapter.fromMap(String id, Map<String, dynamic> map) {
    return Chapter(
      id: id,
      title: map['title'] ?? '',
      courseId: map['courseId'] ?? '',
      lessons: List<String>.from(map['lessons'] ?? []),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'courseId': courseId,
      'lessons': lessons,
    };
  }
}