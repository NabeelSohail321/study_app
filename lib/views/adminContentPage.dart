import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:study_app/controllers/content_controller.dart';
import 'package:study_app/widgets/admin/course_card.dart';
import 'package:study_app/widgets/admin/add_course_dialogue.dart';
import 'package:study_app/widgets/admin/edit_course_dialogue.dart';

import '../models/course_model.dart';
import 'adminCourseView.dart';

class AdminContentPage extends StatefulWidget {
  const AdminContentPage({super.key});

  @override
  State<AdminContentPage> createState() => _AdminContentPageState();
}

class _AdminContentPageState extends State<AdminContentPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ContentController>().fetchCourses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final contentController = context.watch<ContentController>();
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final screenSize = MediaQuery.of(context).size;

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
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: Text(
                    'Course Management',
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
                sliver: contentController.isLoading
                    ? SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
                    : contentController.courses.isEmpty
                    ? SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.collections_bookmark,
                          size: 64,
                          color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No Courses Found',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: isDarkMode ? Colors.white : Colors.black87,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Create your first course to get started',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
                    : SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final course = contentController.courses[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: CourseCard(
                          course: course,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AdminCourseView(
                                  courseId: course.id,
                                  courseTitle: course.title,
                                ),
                              ),
                            );
                          },
                          onEdit: () {
                            _showEditCourseDialog(context, course);
                          },
                          onDelete: () {
                            _showDeleteDialog(context, course.id);
                          },
                        ),
                      );
                    },
                    childCount: contentController.courses.length,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: Container(
        margin: EdgeInsets.only(bottom: MediaQuery.of(context).size.height * 0.1),
        child: FloatingActionButton.extended(
          onPressed: () => _showAddCourseDialog(context),
          icon: Icon(Icons.add),
          label: Text('New Course'),
          backgroundColor: theme.primaryColor,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  void _showAddCourseDialog(BuildContext context) {
    final contentController = context.read<ContentController>();
    showDialog(
      context: context,
      builder: (context) => AddCourseDialog(
        onSave: (title, description) {
          contentController.addCourse(
            title: title,
            description: description,
            createdBy: 'admin',
          );
        },
      ),
    );
  }

  void _showEditCourseDialog(BuildContext context, Course course) {
    final contentController = context.read<ContentController>();
    showDialog(
      context: context,
      builder: (context) => EditCourseDialog(
        course: course,
        onSave: (title, description) {
          contentController.updateCourse(
            courseId: course.id,
            title: title,
            description: description,
          );
        },
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, String courseId) {
    final contentController = context.read<ContentController>();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Course'),
        content: Text('Are you sure you want to delete this course?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              contentController.deleteCourse(courseId);
              Navigator.pop(context);
            },
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}