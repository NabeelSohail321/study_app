// controllers/content_controller.dart
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:study_app/models/course_model.dart';
import 'package:study_app/models/chapter_model.dart';

class ContentController with ChangeNotifier {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  List<Course> _courses = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Course> get courses => _courses;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> fetchCourses() async {
    setLoading(true);
    setError(null);
    try {
      final snapshot = await _db.child('Courses').get();
      print('Fetching courses - snapshot exists: ${snapshot.exists}');

      if (snapshot.exists) {
        final data = snapshot.value;
        print('Raw data received: $data');

        if (data is Map) {
          final coursesMap = data.map((key, value) =>
              MapEntry(key.toString(), value)
          ).cast<String, dynamic>();

          print('Processing ${coursesMap.length} courses');

          _courses = coursesMap.entries.map((entry) {
            try {
              final course = Course.fromMap(entry.key, entry.value);
              print('Successfully parsed course: ${course.title}');
              return course;
            } catch (e, stack) {
              print('Error parsing course ${entry.key}: $e\n$stack');
              return Course(
                id: entry.key,
                title: 'Invalid Course',
                description: 'Could not parse course data',
                createdBy: 'system',
                chapters: [],
              );
            }
          }).toList();

          print('Successfully loaded ${_courses.length} courses');
        } else {
          print('Data is not in expected Map format');
          _courses = [];
        }
      } else {
        print('No courses found in database');
        _courses = [];
      }
    } catch (e, stack) {
      print('Error fetching courses: $e\n$stack');
      setError('Failed to load courses: ${e.toString()}');
      _courses = [];
    } finally {
      setLoading(false);
      notifyListeners();
      print('Course fetch completed');
    }
  }

  Future<void> addCourse({
    required String title,
    required String description,
    required String createdBy,
  }) async {
    setLoading(true);
    setError(null);
    try {
      final newCourseRef = _db.child('Courses').push();
      await newCourseRef.set({
        'title': title,
        'description': description,
        'createdBy': createdBy,
        'chapters': [],
      });
      await fetchCourses(); // Refresh the list
    } catch (e) {
      setError('Failed to add course: ${e.toString()}');
    } finally {
      setLoading(false);
    }
  }

  Future<void> updateCourse({
    required String courseId,
    required String title,
    required String description,
  }) async {
    setLoading(true);
    setError(null);
    try {
      await _db.child('Courses').child(courseId).update({
        'title': title,
        'description': description,
        // Preserve existing createdBy and chapters
      });
      await fetchCourses(); // Refresh the list
    } catch (e) {
      setError('Failed to update course: ${e.toString()}');
    } finally {
      setLoading(false);
    }
  }

  Future<void> deleteCourse(String courseId) async {
    setLoading(true);
    setError(null);
    try {
      await _db.child('Courses').child(courseId).remove();
      await fetchCourses(); // Refresh the list
    } catch (e) {
      setError('Failed to delete course: ${e.toString()}');
    } finally {
      setLoading(false);
    }
  }
}