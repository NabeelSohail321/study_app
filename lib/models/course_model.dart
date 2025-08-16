class Course {
  final String id;
  final String title;
  final String description;
  final String createdBy;
  final List<String> chapters;

  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.createdBy,
    required this.chapters,
  });

  factory Course.fromMap(String id, dynamic data) {
    // Safely convert the incoming data to a Map<String, dynamic>
    final map = _convertToSafeMap(data);

    return Course(
      id: id,
      title: map['title']?.toString() ?? 'Untitled Course',
      description: map['description']?.toString() ?? '',
      createdBy: map['createdBy']?.toString() ?? 'Unknown',
      chapters: _convertToChapterList(map['chapters']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'createdBy': createdBy,
      'chapters': chapters,
    };
  }

  // Helper method to safely convert any data to Map<String, dynamic>
  static Map<String, dynamic> _convertToSafeMap(dynamic data) {
    if (data is! Map) return {};
    final result = <String, dynamic>{};
    data.forEach((key, value) {
      result[key.toString()] = value;
    });
    return result;
  }

  // Helper method to safely convert chapters data
  static List<String> _convertToChapterList(dynamic chaptersData) {
    if (chaptersData is! List) return [];
    return chaptersData.map((item) => item.toString()).toList();
  }
}