// lib/widgets/pdf_viewer_button.dart
import 'package:flutter/material.dart';

import '../../views/pdf_viewer_screen.dart';

class PdfViewerButton extends StatelessWidget {
  final String pdfBase64;
  final String pdfName;

  const PdfViewerButton({
    required this.pdfBase64,
    required this.pdfName,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    return ElevatedButton.icon(
      icon: Icon(Icons.picture_as_pdf),
      label: Text('View Notes PDF'),
      style: ElevatedButton.styleFrom(
        foregroundColor: isDarkMode ? Colors.white : Colors.black87, backgroundColor: isDarkMode ? Colors.grey[800] : Colors.grey[200],
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      onPressed: () {
        // Navigator.push(
        //   context,
        //   MaterialPageRoute(
        //     builder: (context) => PdfViewerScreen(
        //       pdfBase64: pdfBase64,
        //       pdfName: pdfName,
        //     ),
        //   ),
        // );
      },
    );
  }
}