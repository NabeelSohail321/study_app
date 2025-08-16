// views/admin/admin_course_view.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:study_app/controllers/chapter_controller.dart';
import 'package:study_app/models/chapter_model.dart';
import 'package:study_app/widgets/admin/chapter_card.dart';

import '../widgets/admin/edit_chapter_dialogue.dart';
import 'AdminLessonView.dart';

class AdminCourseView extends StatefulWidget {
  final String courseId;
  final String courseTitle;

  const AdminCourseView({
    required this.courseId,
    required this.courseTitle,
    Key? key,
  }) : super(key: key);

  @override
  State<AdminCourseView> createState() => _AdminCourseViewState();
}

class _AdminCourseViewState extends State<AdminCourseView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChapterController>().fetchChapters(widget.courseId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final chapterController = context.watch<ChapterController>();
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final screenSize = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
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
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: Text(
                    widget.courseTitle,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: isDarkMode ? Colors.white : Colors.black87,
                      shadows: [
                        Shadow(
                          color: Colors.black.withOpacity(0.25),
                          offset: Offset(1, 1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                sliver: chapterController.isLoading
                    ? SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
                    : chapterController.chapters.isEmpty
                    ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.list_alt, size: 64, color: Colors.grey),
                        SizedBox(height: 16),
                        Text(
                          'No Chapters Found',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: isDarkMode ? Colors.white : Colors.black87,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Add your first chapter to get started',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                    : SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final chapter = chapterController.chapters[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: ChapterCard(
                          chapter: chapter,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AdminLessonView(
                                  chapterId: chapter.id,
                                  chapterTitle: chapter.title,
                                  courseId: chapter.courseId,
                                ),
                              ),
                            );
                            // Navigate to lessons
                          },
                          onEdit: () {
                            _showEditChapterDialog(context, chapterController, chapter);
                          },
                          onDelete: () {
                            _showDeleteDialog(context, chapterController, chapter);
                          },
                        ),
                      );
                    },
                    childCount: chapterController.chapters.length,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Container(
        margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height*0.02),
        child: FloatingActionButton.extended(
          onPressed: () => _showAddChapterDialog(context, chapterController),
          icon: Icon(Icons.add),
          label: Text('New Chapter'),
          backgroundColor: theme.primaryColor,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      // floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }


  void _showAddChapterDialog(BuildContext context, ChapterController controller) {
    showDialog(
      context: context,
      builder: (context) => AddEditChapterDialog(
        title: 'Add Chapter',
        onSave: (title) {
          controller.addChapter(
            title: title,
            courseId: widget.courseId,
          );
        },
      ),
    );
  }

  void _showEditChapterDialog(
      BuildContext context,
      ChapterController controller,
      Chapter chapter,
      ) {
    showDialog(
      context: context,
      builder: (context) => AddEditChapterDialog(
        title: 'Edit Chapter',
        initialTitle: chapter.title,
        onSave: (title) {
          controller.updateChapter(
            chapterId: chapter.id,
            title: title,
          );
        },
      ),
    );
  }

  void _showDeleteDialog(
      BuildContext context,
      ChapterController controller,
      Chapter chapter,
      ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Chapter'),
        content: Text('Are you sure you want to delete this chapter?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              controller.deleteChapter(chapter.id, chapter.courseId);
              Navigator.pop(context);
            },
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}