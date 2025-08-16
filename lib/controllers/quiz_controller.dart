// lib/controllers/quiz_controller.dart
import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:study_app/models/quiz_model.dart';

class QuizController with ChangeNotifier {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  bool _isLoading = false;
  String? _errorMessage;
  Quiz? _currentQuiz;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Quiz? get currentQuiz => _currentQuiz;

  Future<void> getQuizById(String quizId) async {
    _isLoading = true;
    notifyListeners();

    try {
      final snapshot = await _db.child('Quizzes').child(quizId).get();
      if (snapshot.exists) {
        _currentQuiz = Quiz.fromMap(
          quizId,
          Map<String, dynamic>.from(snapshot.value as Map),
        );
      } else {
        _currentQuiz = null;
      }
    } catch (e) {
      _errorMessage = 'Failed to fetch quiz: ${e.toString()}';
      _currentQuiz = null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> addQuiz({
    required String title,
    required String courseId,
    required Map<String, dynamic> questions,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final newQuizRef = _db.child('Quizzes').push();
      await newQuizRef.set({
        'title': title,
        'courseId': courseId,
        'questions': questions,
        'createdAt': ServerValue.timestamp,
      });
      return newQuizRef.key;
    } catch (e) {
      _errorMessage = 'Failed to add quiz: ${e.toString()}';
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateQuiz({
    required String quizId,
    required String title,
    required Map<String, dynamic> questions,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _db.child('Quizzes').child(quizId).update({
        'title': title,
        'questions': questions,
      });
    } catch (e) {
      _errorMessage = 'Failed to update quiz: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteQuiz(String quizId) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _db.child('Quizzes').child(quizId).remove();
      _currentQuiz = null;
    } catch (e) {
      _errorMessage = 'Failed to delete quiz: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}