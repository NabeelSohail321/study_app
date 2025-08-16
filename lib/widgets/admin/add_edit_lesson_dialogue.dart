import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:study_app/controllers/lesson_controller.dart';
import 'package:study_app/widgets/admin/pdf_picker.dart';

class AddEditLessonDialog extends StatefulWidget {
  final String chapterId;
  final String courseId;
  final String? lessonId;
  final bool isEditing;

  const AddEditLessonDialog({
    required this.chapterId,
    required this.courseId,
    this.lessonId,
    this.isEditing = false,
    Key? key,
  }) : super(key: key);

  @override
  _AddEditLessonDialogState createState() => _AddEditLessonDialogState();
}

class _AddEditLessonDialogState extends State<AddEditLessonDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _keepExistingPdf = false;
  bool _keepExistingVideo = false;

  @override
  void initState() {
    super.initState();
    if (widget.isEditing && widget.lessonId != null) {
      _loadLessonData();
    }
  }

  Future<void> _loadLessonData() async {
    final lessonController = context.read<LessonController>();
    await lessonController.getLessonById(widget.lessonId!);
    if (lessonController.currentLesson != null) {
      final lesson = lessonController.currentLesson!;
      _titleController.text = lesson.title;
      _descriptionController.text = lesson.description;
      // Set flags to keep existing files if they exist
      _keepExistingPdf = lesson.noteBase64 != null;
      _keepExistingVideo = lesson.videoUrl != null;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lessonController = context.watch<LessonController>();
    final theme = Theme.of(context);

    return WillPopScope(
      onWillPop: () async {
        if (lessonController.isUploadingVideo) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please wait until video upload completes')),
          );
          return false;
        }
        return true;
      },
      child: AlertDialog(
        title: Text(widget.isEditing ? 'Edit Lesson' : 'Add New Lesson'),
        content: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Lesson Title*',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a title';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
                const SizedBox(height: 16),
                Text(
                  'Lesson Video',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                if (lessonController.videoUrl != null && !lessonController.isUploadingVideo)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Video uploaded: ${lessonController.videoUrl!.split('/').last}',
                        style: const TextStyle(color: Colors.green),
                      ),
                      if (widget.isEditing)
                        CheckboxListTile(
                          title: const Text('Keep existing video'),
                          value: _keepExistingVideo,
                          onChanged: (value) {
                            setState(() {
                              _keepExistingVideo = value ?? false;
                            });
                          },
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                    ],
                  ),
                if (lessonController.isUploadingVideo)
                  Column(
                    children: [
                      LinearProgressIndicator(
                        value: lessonController.videoUploadProgress,
                        minHeight: 8,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Uploading: ${(lessonController.videoUploadProgress * 100).toStringAsFixed(1)}%',
                        style: const TextStyle(fontSize: 12),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Please wait, do not close the app...',
                        style: TextStyle(fontSize: 12, color: Colors.orange),
                      ),
                    ],
                  ),
                if (!lessonController.isUploadingVideo &&
                    (lessonController.videoUrl == null || !_keepExistingVideo))
                  ElevatedButton.icon(
                    onPressed: () => lessonController.pickAndUploadVideo(),
                    icon: const Icon(Icons.upload),
                    label: const Text('Upload Video'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  'Lesson Notes (PDF - Optional)',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                PdfPicker(),
                if (widget.isEditing && lessonController.pdfBase64 != null)
                  CheckboxListTile(
                    title: const Text('Keep existing PDF'),
                    value: _keepExistingPdf,
                    onChanged: (value) {
                      setState(() {
                        _keepExistingPdf = value ?? false;
                      });
                    },
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                  ),
                if (lessonController.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      lessonController.errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: lessonController.isUploadingVideo
                ? null
                : () {
              lessonController.clearPdf();
              lessonController.clearVideo();
              Navigator.pop(context);
            },
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: (lessonController.isUploadingVideo || lessonController.isLoading)
                ? null
                : () async {
              if (_formKey.currentState!.validate()) {
                if (!_keepExistingVideo && lessonController.videoUrl == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please upload a video')),
                  );
                  return;
                }

                if (widget.isEditing) {
                  await lessonController.updateLesson(
                    lessonId: widget.lessonId!,
                    title: _titleController.text.trim(),
                    description: _descriptionController.text.trim(),
                    chapterId: widget.chapterId,
                    quizId: '',
                    keepExistingPdf: _keepExistingPdf,
                    keepExistingVideo: _keepExistingVideo,
                  );
                } else {
                  await lessonController.addLesson(
                    title: _titleController.text.trim(),
                    description: _descriptionController.text.trim(),
                    chapterId: widget.chapterId,
                    courseId: widget.courseId,
                    quizId: '',
                  );
                }
                if (lessonController.errorMessage == null) {
                  Navigator.pop(context);
                } else {
                  setState(() {}); // Refresh to show error message
                }
              }
            },
            child: lessonController.isLoading
                ? const CircularProgressIndicator()
                : Text(widget.isEditing ? 'Update' : 'Add Lesson'),
          ),
        ],
      ),
    );
  }
}