// controllers/chapter_controller.dart
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:study_app/models/chapter_model.dart';

class ChapterController with ChangeNotifier {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  List<Chapter> _chapters = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Chapter> get chapters => _chapters;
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

  Future<void> fetchChapters(String courseId) async {
    setLoading(true);
    setError(null);
    try {
      final snapshot = await _db.child('Chapters').orderByChild('courseId').equalTo(courseId).get();
      print("Raw snapshot: ${snapshot.value}");

      if (snapshot.exists && snapshot.value != null && snapshot.value is Map) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        print("Parsed data: $data");

        _chapters = data.entries.map((e) {
          return Chapter.fromMap(
            e.key,
            Map<String, dynamic>.from(e.value),
          );
        }).toList();

        print("Chapters list: $_chapters");
      } else {
        _chapters = [];
        print("No chapters found.");
      }
    } catch (e, stackTrace) {
      print("Error fetching chapters: $e");
      print("StackTrace: $stackTrace");
      setError('Failed to fetch chapters: ${e.toString()}');
      _chapters = [];
    } finally {
      setLoading(false);
    }
  }

  Future<void> addChapter({
    required String title,
    required String courseId,
  }) async {
    setLoading(true);
    setError(null);
    try {
      final newChapterRef = _db.child('Chapters').push();
      await newChapterRef.set({
        'title': title,
        'courseId': courseId,
        'lessons': [],
      });

      // Add chapter to course's chapters list
      final courseRef = _db.child('Courses').child(courseId).child('chapters');
      final snapshot = await courseRef.get();
      List<dynamic> chapters = [];
      if (snapshot.exists) {
        chapters = List<dynamic>.from(snapshot.value as List);
      }
      chapters.add(newChapterRef.key);
      await courseRef.set(chapters);

      await fetchChapters(courseId); // Refresh the list
    } catch (e) {
      setError('Failed to add chapter: ${e.toString()}');
    } finally {
      setLoading(false);
    }
  }

  Future<void> updateChapter({
    required String chapterId,
    required String title,
  }) async {
    setLoading(true);
    setError(null);
    try {
      await _db.child('Chapters').child(chapterId).update({
        'title': title,
      });
      await fetchChapters(_chapters.firstWhere((c) => c.id == chapterId).courseId);
    } catch (e) {
      setError('Failed to update chapter: ${e.toString()}');
    } finally {
      setLoading(false);
    }
  }

  Future<void> deleteChapter(String chapterId, String courseId) async {
    setLoading(true);
    setError(null);
    try {
      // Remove chapter from course's chapters list
      final courseRef = _db.child('Courses').child(courseId).child('chapters');
      final snapshot = await courseRef.get();
      if (snapshot.exists) {
        List<dynamic> chapters = List<dynamic>.from(snapshot.value as List);
        chapters.remove(chapterId);
        await courseRef.set(chapters);
      }

      // Delete the chapter
      await _db.child('Chapters').child(chapterId).remove();

      await fetchChapters(courseId); // Refresh the list
    } catch (e) {
      setError('Failed to delete chapter: ${e.toString()}');
    } finally {
      setLoading(false);
    }
  }
}