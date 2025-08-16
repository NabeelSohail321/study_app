// // lib/views/pdf_viewer_screen.dart
// import 'dart:async';
// import 'dart:io';
// import 'dart:convert';
// import 'package:flutter/material.dart';
// import 'package:path_provider/path_provider.dart';
// import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
//
// class PdfViewerScreen extends StatefulWidget {
//   final String pdfBase64;
//   final String pdfName;
//
//   const PdfViewerScreen({
//     required this.pdfBase64,
//     required this.pdfName,
//     Key? key,
//   }) : super(key: key);
//
//   @override
//   _PdfViewerScreenState createState() => _PdfViewerScreenState();
// }
//
// class _PdfViewerScreenState extends State<PdfViewerScreen> {
//   late PdfViewerController _pdfViewerController;
//   bool _isLoading = true;
//   late String _localPath;
//
//   @override
//   void initState() {
//     super.initState();
//     _pdfViewerController = PdfViewerController();
//     loadPdf();
//   }
//
//   Future<void> loadPdf() async {
//     try {
//       final directory = await getApplicationDocumentsDirectory();
//       final file = File('${directory.path}/${widget.pdfName}');
//       await file.writeAsBytes(base64Decode(widget.pdfBase64));
//
//       if (mounted) {
//         setState(() {
//           _localPath = file.path;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Failed to load PDF: $e')),
//         );
//         setState(() => _isLoading = false);
//       }
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.pdfName),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.zoom_in),
//             onPressed: () => _pdfViewerController.zoomLevel += 0.5,
//           ),
//           IconButton(
//             icon: Icon(Icons.zoom_out),
//             onPressed: () => _pdfViewerController.zoomLevel -= 0.5,
//           ),
//         ],
//       ),
//       body: _isLoading
//           ? Center(child: CircularProgressIndicator())
//           : SfPdfViewer.file(
//         File(_localPath),
//         controller: _pdfViewerController,
//         onDocumentLoaded: (PdfDocumentLoadedDetails details) {
//           setState(() => _isLoading = false);
//         },
//         onDocumentLoadFailed: (PdfDocumentLoadFailedDetails details) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(content: Text('Failed to load PDF document')),
//           );
//           setState(() => _isLoading = false);
//         },
//       ),
//     );
//   }
// }