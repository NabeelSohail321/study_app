import 'package:flutter/material.dart';
import 'package:study_app/models/lesson_model.dart';

class LessonCard extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const LessonCard({
    required this.lesson,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final hasNotes = lesson.noteBase64.isNotEmpty;
    final hasQuiz = lesson.quizId?.isNotEmpty ?? false;

    return Card(
      elevation: 4,
      margin: EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      color: isDarkMode ? Colors.grey[850] : Colors.white,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title and Actions Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      lesson.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, size: 20),
                        onPressed: onEdit,
                        color: theme.primaryColor,
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, size: 20),
                        onPressed: onDelete,
                        color: Colors.red,
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 8),

              // Description
              if (lesson.description.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Text(
                    lesson.description,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

              // Video URL
              if (lesson.videoUrl.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.video_library,
                        size: 18,
                        color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Video: ${_shortenUrl(lesson.videoUrl)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),

              // Status Indicators
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // PDF Notes Indicator
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: hasNotes
                          ? (isDarkMode
                          ? theme.primaryColor.withOpacity(0.2)
                          : theme.primaryColor.withOpacity(0.2))
                          : Colors.grey.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.picture_as_pdf,
                          size: 14,
                          color: hasNotes
                              ? theme.primaryColor
                              : isDarkMode ? Colors.grey[500] : Colors.grey[600],
                        ),
                        SizedBox(width: 4),
                        Text(
                          hasNotes ? 'PDF' : 'No PDF',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: hasNotes
                                ? theme.primaryColor
                                : isDarkMode ? Colors.grey[500] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),

                  // Quiz Indicator
                  if (lesson.quizId != null)
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: hasQuiz
                            ? (isDarkMode
                            ? Colors.green.withOpacity(0.2)
                            : Colors.green.withOpacity(0.2))
                            : Colors.grey.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.quiz,
                            size: 14,
                            color: hasQuiz
                                ? Colors.green
                                : isDarkMode ? Colors.grey[500] : Colors.grey[600],
                          ),
                          SizedBox(width: 4),
                          Text(
                            hasQuiz ? 'Quiz' : 'No Quiz',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: hasQuiz
                                  ? Colors.green
                                  : isDarkMode ? Colors.grey[500] : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _shortenUrl(String url) {
    if (url.length <= 30) return url;
    return '${url.substring(0, 15)}...${url.substring(url.length - 10)}';
  }
}