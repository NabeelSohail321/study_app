import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:study_app/controllers/lesson_controller.dart';
import 'package:study_app/models/lesson_model.dart';
import 'package:study_app/widgets/admin/lesson_card.dart';

import '../widgets/admin/add_edit_lesson_dialogue.dart';
import 'AdminLessonDetailView.dart';

class AdminLessonView extends StatefulWidget {
  final String chapterId;
  final String chapterTitle;
  final String courseId;

  const AdminLessonView({
    required this.chapterId,
    required this.chapterTitle,
    required this.courseId,
    Key? key,
  }) : super(key: key);

  @override
  State<AdminLessonView> createState() => _AdminLessonViewState();
}

class _AdminLessonViewState extends State<AdminLessonView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LessonController>().fetchLessons(widget.chapterId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final lessonController = context.watch<LessonController>();
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDarkMode
              ? LinearGradient(
            colors: [Color(0xFF121212), Color(0xFF263238)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          )
              : LinearGradient(
            colors: [Color(0xFFE0F7FA), Color(0xFF80DEEA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            // Custom Header (replacing SliverAppBar)
            Container(
              padding: EdgeInsets.fromLTRB(16, 48, 16, 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDarkMode
                      ? [Color(0xFF006064), Color(0xFF263238)]
                      : [Color(0xFF006064), Color(0xFF80DEEA)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      widget.chapterTitle,
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: lessonController.isLoading
                  ? Center(child: CircularProgressIndicator())
                  : lessonController.lessons.isEmpty
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.list_alt,
                      size: 64,
                      color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No Lessons Found',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Add your first lesson to get started',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                padding: EdgeInsets.all(16),
                itemCount: lessonController.lessons.length,
                itemBuilder: (context, index) {
                  final lesson = lessonController.lessons[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12.0),
                    child: LessonCard(
                      lesson: lesson,
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (context) {
                          return AdminLessonDetailView(
                            lesson: lesson,
                            courseId: widget.courseId,
                          );
                        },));
                        // Navigate to lesson details
                      },
                      onEdit: () {
                        _showEditLessonDialog(context, lesson);
                      },
                      onDelete: () {
                        _showDeleteDialog(context, lesson);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Container(
        margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height*0.015),
        child: FloatingActionButton.extended(
          onPressed: () => _showAddLessonDialog(context),
          icon: Icon(Icons.add),
          label: Text('New Lesson'),
          backgroundColor: theme.primaryColor,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
      // floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  void _showAddLessonDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AddEditLessonDialog(
        chapterId: widget.chapterId,
        courseId: widget.courseId,
      ),
    ).then((_) {
      context.read<LessonController>().clearPdf();
    });
  }

  void _showEditLessonDialog(BuildContext context, Lesson lesson) {
    showDialog(
      context: context,
      builder: (context) => AddEditLessonDialog(
        chapterId: widget.chapterId,
        courseId: widget.courseId,
        lessonId: lesson.id,
        isEditing: true,
      ),
    ).then((_) {
      context.read<LessonController>().clearPdf();
    });
  }

  void _showDeleteDialog(BuildContext context, Lesson lesson) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Lesson'),
        content: Text('Are you sure you want to delete this lesson?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<LessonController>().deleteLesson(
                lesson.id,
                widget.chapterId,
              );
              Navigator.pop(context);
            },
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}