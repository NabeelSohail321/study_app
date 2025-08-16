// widgets/admin/add_lesson_dialog.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:study_app/controllers/lesson_controller.dart';
import 'package:study_app/widgets/admin/pdf_picker.dart';

class AddLessonDialog extends StatefulWidget {
  final String chapterId;
  final String courseId;

  const AddLessonDialog({
    required this.chapterId,
    required this.courseId,
    Key? key,
  }) : super(key: key);

  @override
  _AddLessonDialogState createState() => _AddLessonDialogState();
}

class _AddLessonDialogState extends State<AddLessonDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _videoUrlController = TextEditingController();
  final _quizIdController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _videoUrlController.dispose();
    _quizIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lessonController = context.watch<LessonController>();
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text('Add New Lesson'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Lesson Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _videoUrlController,
                decoration: InputDecoration(
                  labelText: 'Video URL (YouTube embed)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a video URL';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _quizIdController,
                decoration: InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              PdfPicker(),
              if (lessonController.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Text(
                    lessonController.errorMessage!,
                    style: TextStyle(color: Colors.red),
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: lessonController.isLoading
              ? null
              : () async {
            if (_formKey.currentState!.validate()) {
              await lessonController.addLesson(
                title: _titleController.text.trim(),
                chapterId: widget.chapterId,
                // videoUrl: _videoUrlController.text.trim(),
                quizId: '',
                courseId: widget.courseId, description:_quizIdController.text ,
              );
              if (lessonController.errorMessage == null) {
                Navigator.pop(context);
              }
            }
          },
          child: lessonController.isLoading
              ? CircularProgressIndicator()
              : Text('Add Lesson'),
        ),
      ],
    );
  }
}