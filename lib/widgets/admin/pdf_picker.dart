import 'package:flutter/material.dart';
import 'package:study_app/controllers/lesson_controller.dart';
import 'package:provider/provider.dart';

class PdfPicker extends StatelessWidget {
  const PdfPicker({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final lessonController = context.watch<LessonController>();
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Lesson Notes (PDF)',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 8),
        GestureDetector(
          onTap: () async {
            try {
              await lessonController.pickPDF();
            } catch (e) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error selecting PDF: ${e.toString()}')),
              );
            }
          },
          child: Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(
                color: isDarkMode ? Colors.grey[700]! : Colors.grey[400]!,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.insert_drive_file,
                  color: theme.primaryColor,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    lessonController.pdfName ?? 'Select PDF File',
                    style: theme.textTheme.bodyMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (lessonController.pdfName != null)
                  IconButton(
                    icon: Icon(Icons.close, size: 20),
                    onPressed: () {
                      lessonController.clearPdf();
                    },
                  ),
              ],
            ),
          ),
        ),
        if (lessonController.errorMessage != null &&
            lessonController.errorMessage!.contains('PDF'))
          Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              lessonController.errorMessage!,
              style: TextStyle(color: Colors.red, fontSize: 12),
            ),
          ),
      ],
    );
  }
}