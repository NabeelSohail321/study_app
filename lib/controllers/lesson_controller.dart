import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as path;
import 'package:study_app/models/lesson_model.dart';
import 'package:uuid/uuid.dart';

class LessonController with ChangeNotifier {
  final DatabaseReference _db = FirebaseDatabase.instance.ref();
  final FirebaseStorage _storage = FirebaseStorage.instance;
  bool _isLoading = false;
  bool _isUploadingVideo = false;
  double _videoUploadProgress = 0;
  String? _errorMessage;
  String? _pdfName;
  String? _pdfBase64;
  String? _videoUrl;
  List<Lesson> _lessons = [];
  Lesson? _currentLesson;
  StreamSubscription<DatabaseEvent>? _lessonsSubscription;

  bool get isLoading => _isLoading;
  bool get isUploadingVideo => _isUploadingVideo;
  double get videoUploadProgress => _videoUploadProgress;
  String? get errorMessage => _errorMessage;
  String? get pdfName => _pdfName;
  String? get pdfBase64 => _pdfBase64;
  String? get videoUrl => _videoUrl;
  List<Lesson> get lessons => _lessons;
  Lesson? get currentLesson => _currentLesson;

  @override
  void dispose() {
    _lessonsSubscription?.cancel();
    super.dispose();
  }

  Future<void> pickPDF() async {
    try {
      setLoading(true);
      setError(null);

      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: true,
      );

      if (result == null) return;

      final file = result.files.single;
      if (file.bytes != null) {
        _pdfName = file.name;
        _pdfBase64 = base64Encode(file.bytes!);
      } else if (file.path != null) {
        final fileBytes = await File(file.path!).readAsBytes();
        _pdfName = file.name;
        _pdfBase64 = base64Encode(fileBytes);
      }

      notifyListeners();
    } catch (e) {
      setError('Failed to pick PDF: ${e.toString()}');
    } finally {
      setLoading(false);
    }
  }

  Future<void> pickAndUploadVideo() async {
    try {
      setError(null);
      _isUploadingVideo = true;
      _videoUploadProgress = 0;
      notifyListeners();

      final result = await FilePicker.platform.pickFiles(
        type: FileType.video,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        _isUploadingVideo = false;
        notifyListeners();
        return;
      }

      final platformFile = result.files.single;
      final file = platformFile.path != null ? File(platformFile.path!) : null;

      if (file == null || !file.existsSync()) {
        setError("Selected video file cannot be accessed.");
        _isUploadingVideo = false;
        notifyListeners();
        return;
      }

      final fileName = '${Uuid().v4()}${path.extension(file.path)}';
      final ref = _storage.ref().child('lesson_videos/$fileName');

      final uploadTask = ref.putFile(file);
      final streamSubscription = uploadTask.snapshotEvents.listen((taskSnapshot) {
        _videoUploadProgress = taskSnapshot.bytesTransferred / taskSnapshot.totalBytes;
        notifyListeners();
      });

      final taskSnapshot = await uploadTask;
      _videoUrl = await taskSnapshot.ref.getDownloadURL();

      await streamSubscription.cancel();
    } catch (e) {
      setError('Failed to upload video: ${e.toString()}');
      _videoUrl = null;
    } finally {
      _isUploadingVideo = false;
      _videoUploadProgress = 0;
      notifyListeners();
    }
  }

  void clearPdf() {
    _pdfName = null;
    _pdfBase64 = null;
    notifyListeners();
  }

  void clearVideo() {
    _videoUrl = null;
    notifyListeners();
  }

  void setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  Future<void> fetchLessons(String chapterId) async {
    setLoading(true);
    setError(null);
    try {
      _lessonsSubscription?.cancel();

      _lessonsSubscription = _db.child('Lessons')
          .orderByChild('chapterId')
          .equalTo(chapterId)
          .onValue
          .listen((event) {
        if (event.snapshot.exists) {
          final rawData = event.snapshot.value as Map;
          try {
            _lessons = rawData.entries.map((e) {
              return Lesson.fromMap(e.key, Map<String, dynamic>.from(e.value));
            }).toList();
          } catch (e) {
            setError("Data format error: ${e.toString()}");
            _lessons = [];
          }
        } else {
          _lessons = [];
        }
        notifyListeners();
      });
    } catch (e) {
      setError('Failed to fetch lessons: ${e.toString()}');
      _lessons = [];
      notifyListeners();
    } finally {
      setLoading(false);
    }
  }

  Future<void> getLessonById(String lessonId) async {
    setLoading(true);
    setError(null);
    try {
      final snapshot = await _db.child('Lessons').child(lessonId).get();
      if (snapshot.exists) {
        _currentLesson = Lesson.fromMap(
          lessonId,
          Map<String, dynamic>.from(snapshot.value as Map),
        );
        // Preload existing data for editing
        _pdfBase64 = _currentLesson?.noteBase64;
        _pdfName = _currentLesson?.noteBase64 != null ? 'Existing Notes.pdf' : null;
        _videoUrl = _currentLesson?.videoUrl;
      } else {
        _currentLesson = null;
      }
    } catch (e) {
      setError('Failed to fetch lesson: ${e.toString()}');
      _currentLesson = null;
    } finally {
      setLoading(false);
    }
  }

  Future<void> addLesson({
    required String title,
    required String chapterId,
    required String quizId,
    required String courseId,
    required String description,
  }) async {
    if (_videoUrl == null) {
      setError('Please upload a video');
      return;
    }

    setLoading(true);
    setError(null);
    try {
      final newLessonRef = _db.child('Lessons').push();
      final lessonId = newLessonRef.key!;

      await newLessonRef.set({
        'title': title,
        'chapterId': chapterId,
        'videoUrl': _videoUrl,
        'noteBase64': _pdfBase64,
        'quizId': quizId,
        'courseId': courseId,
        'createdAt': ServerValue.timestamp,
        'description': description,
      });

      // Add to chapter's lessons list
      await _db.child('Chapters').child(chapterId).child('lessons').runTransaction((mutableData) async {
        final currentData = mutableData.value as List<dynamic>? ?? [];
        final lessons = List<String>.from(currentData);
        lessons.add(lessonId);
        mutableData.value = lessons;
        return mutableData;
      } as TransactionHandler);

      clearPdf();
      clearVideo();
    } catch (e) {
      setError('Failed to add lesson: ${e.toString()}');
    } finally {
      setLoading(false);
    }
  }

  Future<void> updateLesson({
    required String lessonId,
    required String title,
    required String chapterId,
    required String quizId,
    required String description,
    bool keepExistingPdf = false,
    bool keepExistingVideo = false,
  }) async {
    if (!keepExistingVideo && _videoUrl == null) {
      setError('Please upload a video');
      return;
    }

    setLoading(true);
    setError(null);
    try {
      final updates = {
        'title': title,
        'quizId': quizId,
        'description': description,
        if (!keepExistingPdf) 'noteBase64': _pdfBase64,
        if (!keepExistingVideo) 'videoUrl': _videoUrl,
        'updatedAt': ServerValue.timestamp,
      };

      await _db.child('Lessons').child(lessonId).update(updates);

      if (!keepExistingPdf) clearPdf();
      if (!keepExistingVideo) clearVideo();
    } catch (e) {
      setError('Failed to update lesson: ${e.toString()}');
    } finally {
      setLoading(false);
    }
  }

  Future<void> deleteLesson(String lessonId, String chapterId) async {
    setLoading(true);
    setError(null);
    try {
      // Get lesson data first to delete associated storage files
      final snapshot = await _db.child('Lessons').child(lessonId).get();
      if (snapshot.exists) {
        final lesson = Lesson.fromMap(lessonId, Map<String, dynamic>.from(snapshot.value as Map));

        // Delete video from storage if it's a Firebase Storage URL
        if (lesson.videoUrl?.contains('firebasestorage.googleapis.com') ?? false) {
          try {
            final ref = _storage.refFromURL(lesson.videoUrl!);
            await ref.delete();
          } catch (e) {
            print('Failed to delete video: $e');
          }
        }
      }

      // Remove from Lessons
      await _db.child('Lessons').child(lessonId).remove();

      // Remove from Chapter's lessons list
      await _db.child('Chapters').child(chapterId).child('lessons').runTransaction((mutableData) async {
        final currentData = mutableData.value as List<dynamic>? ?? [];
        final lessons = List<String>.from(currentData);
        lessons.remove(lessonId);
        mutableData.value = lessons;
        return mutableData;
      } as TransactionHandler);
    } catch (e) {
      setError('Failed to delete lesson: ${e.toString()}');
    } finally {
      setLoading(false);
    }
  }
}