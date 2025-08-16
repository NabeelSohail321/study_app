import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:study_app/controllers/lesson_controller.dart';
import 'package:study_app/controllers/quiz_controller.dart';
import 'package:study_app/models/lesson_model.dart';
import 'package:study_app/models/quiz_model.dart';

import '../widgets/admin/add_edit_quiz_dialogue.dart';
import '../widgets/admin/add_edit_lesson_dialogue.dart';
import '../widgets/admin/pdf_viewer_button.dart';
import '../widgets/admin/quiz_card_widget.dart';

class AdminLessonDetailView extends StatefulWidget {
  final Lesson lesson;
  final String courseId;

  const AdminLessonDetailView({
    required this.lesson,
    required this.courseId,
    Key? key,
  }) : super(key: key);

  @override
  State<AdminLessonDetailView> createState() => _AdminLessonDetailViewState();
}

class _AdminLessonDetailViewState extends State<AdminLessonDetailView> {
  late final WebViewController _webViewController;
  bool _isVideoLoading = true;
  bool _hasError = false;
  bool _isWebViewReady = false;

  @override
  void initState() {
    super.initState();

    // Initialize WebView controller
    _webViewController = WebViewController();

    // Delay WebView initialization to avoid platform channel conflicts
    Future.delayed(Duration.zero, _initializeWebView);

    // Initialize quiz data if needed
    if (widget.lesson.quizId != null && widget.lesson.quizId!.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<QuizController>().getQuizById(widget.lesson.quizId!);
      });
    }
  }

  Future<void> _initializeWebView() async {
    try {
      final String embedHtml = _buildHtml(widget.lesson.videoUrl);

      await _webViewController.setJavaScriptMode(JavaScriptMode.unrestricted);
      await _webViewController.setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (url) {
            if (mounted) {
              setState(() {
                _isVideoLoading = true;
                _hasError = false;
              });
            }
          },
          onPageFinished: (url) {
            if (mounted) {
              setState(() => _isVideoLoading = false);
            }
          },
          onWebResourceError: (error) {
            if (mounted) {
              setState(() {
                _isVideoLoading = false;
                _hasError = true;
              });
            }
            debugPrint('WebView Error: ${error.description}');
          },
        ),
      );

      await _webViewController.loadHtmlString(embedHtml);
      if (mounted) setState(() => _isWebViewReady = true);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isVideoLoading = false;
          _hasError = true;
        });
      }
      debugPrint('WebView initialization error: $e');
    }
  }

  String _getYoutubeEmbedUrl(String url) {
    final uri = Uri.parse(url);
    String? videoId;

    if (uri.host.contains('youtu.be')) {
      videoId = uri.pathSegments.first;
    } else if (uri.host.contains('youtube.com')) {
      videoId = uri.queryParameters['v'];
    }

    if (videoId == null || videoId.isEmpty) {
      throw Exception('Invalid YouTube URL');
    }

    return 'https://www.youtube.com/embed/$videoId'
        '?autoplay=1'
        '&controls=1'           // Show basic controls
        '&modestbranding=1'     // Remove YouTube logo from control bar
        '&rel=0'                // Don't show related videos
        '&fs=0'                 // Disable fullscreen button
        '&iv_load_policy=3'     // Hide annotations
        '&disablekb=1'          // Disable keyboard shortcuts
        '&playsinline=1'        // Inline playback on mobile
        '&enablejsapi=1';       // Enable JavaScript API (optional)
  }



  String _buildHtml(String videoUrl) {
    final embedUrl = _getYoutubeEmbedUrl(videoUrl);
    return '''
    <!DOCTYPE html>
    <html>
    <head>
      <meta name="viewport" content="width=device-width, initial-scale=1.0">
      <style>
        body {
          margin: 0;
          padding: 0;
          background-color: #000;
          overflow: hidden;
        }
        .video-container {
          position: absolute;
          top: 0;
          left: 0;
          width: 100%;
          height: 100%;
        }
        iframe {
          position: absolute;
          top: 0;
          left: 0;
          width: 100%;
          height: 100%;
          border: none;
        }
      </style>
    </head>
    <body>
      <div class="video-container">
        <iframe
          src="$embedUrl"
          frameborder="0"
          allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture"
          allowfullscreen>
        </iframe>
      </div>
    </body>
    </html>
  ''';
  }

  Future<void> _reloadWebView() async {
    if (mounted) {
      setState(() {
        _hasError = false;
        _isVideoLoading = true;
      });
    }
    try {
      await _webViewController.reload();
    } catch (e) {
      if (mounted) {
        setState(() {
          _isVideoLoading = false;
          _hasError = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;
    final quizController = context.watch<QuizController>();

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
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: MediaQuery.of(context).size.height * 0.4, // 40% of screen height
              flexibleSpace: Stack(
                fit: StackFit.expand,
                children: [
                  if (_isWebViewReady)
                    WebViewWidget(controller: _webViewController)
                  else
                    Container(color: Colors.black),

                  if (_isVideoLoading)
                    Container(
                      color: Colors.black.withOpacity(0.7),
                      child: Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            theme.primaryColor,
                          ),
                        ),
                      ),
                    ),

                  if (_hasError)
                    Container(
                      color: Colors.black54,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              color: Colors.white,
                              size: 48,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'Failed to load video',
                              style: TextStyle(color: Colors.white),
                            ),
                            SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: _reloadWebView,
                              child: Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              pinned: true,
              actions: [
                IconButton(
                  icon: Icon(Icons.edit, color: Colors.white),
                  onPressed: () => _showEditLessonDialog(context),
                ),
              ],
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Lesson title
                    Text(
                      widget.lesson.title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                    SizedBox(height: 16),

                    // Lesson Description
                    Text(
                      'Description',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black87,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      widget.lesson.description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDarkMode ? Colors.grey[300] : Colors.grey[800],
                      ),
                    ),
                    SizedBox(height: 24),

                    // PDF Notes Section
                    if (widget.lesson.noteBase64.isNotEmpty)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Study Notes',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: isDarkMode ? Colors.white : Colors.black87,
                            ),
                          ),
                          SizedBox(height: 8),
                          PdfViewerButton(
                            pdfBase64: widget.lesson.noteBase64,
                            pdfName: 'Lesson_Notes.pdf',
                          ),
                        ],
                      ),
                    SizedBox(height: 24),

                    // Quiz Section
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Quiz',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: isDarkMode ? Colors.white : Colors.black87,
                          ),
                        ),
                        if (widget.lesson.quizId == null || widget.lesson.quizId!.isEmpty)
                          TextButton.icon(
                            icon: Icon(Icons.add),
                            label: Text('Add Quiz'),
                            onPressed: () => _showAddQuizDialog(context),
                          ),
                      ],
                    ),
                    SizedBox(height: 8),

                    // Quiz Card or Empty State
                    if (widget.lesson.quizId != null && widget.lesson.quizId!.isNotEmpty)
                      quizController.currentQuiz != null
                          ? QuizCard(
                        quiz: quizController.currentQuiz!,
                        onEdit: () => _showEditQuizDialog(context),
                        onDelete: () => _showDeleteQuizDialog(context),
                      )
                          : Center(child: CircularProgressIndicator())
                    else
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDarkMode ? Colors.grey[800] : Colors.grey[200],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            'No quiz assigned to this lesson',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: isDarkMode ? Colors.grey[300] : Colors.grey[700],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditLessonDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AddEditLessonDialog(
        chapterId: widget.lesson.chapterId,
        courseId: widget.courseId,
        lessonId: widget.lesson.id,
        isEditing: true,
      ),
    ).then((_) {
      if (mounted) {
        context.read<LessonController>().clearPdf();
        Navigator.pop(context);
      }
    });
  }

  void _showAddQuizDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AddEditQuizDialog(
        courseId: widget.courseId,
        onQuizCreated: (quizId) {
          context.read<LessonController>().updateLesson(
            lessonId: widget.lesson.id,
            title: widget.lesson.title,
            chapterId: widget.lesson.chapterId,
            // videoUrl: widget.lesson.videoUrl,
            quizId: quizId,
            keepExistingPdf: true,
            description: widget.lesson.description,
          );
        },
      ),
    );
  }

  void _showEditQuizDialog(BuildContext context) {
    final quizController = context.read<QuizController>();
    if (quizController.currentQuiz == null) return;

    showDialog(
      context: context,
      builder: (context) => AddEditQuizDialog(
        courseId: widget.courseId,
        quizId: quizController.currentQuiz!.id,
        isEditing: true,
      ),
    );
  }

  void _showDeleteQuizDialog(BuildContext context) {
    final quizController = context.read<QuizController>();
    if (quizController.currentQuiz == null) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Quiz'),
        content: Text('Are you sure you want to delete this quiz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<LessonController>().updateLesson(
                lessonId: widget.lesson.id,
                title: widget.lesson.title,
                chapterId: widget.lesson.chapterId,
                // videoUrl: widget.lesson.videoUrl,
                quizId: '',
                keepExistingPdf: true,
                description: widget.lesson.description,
              );
              quizController.deleteQuiz(quizController.currentQuiz!.id);
              Navigator.pop(context);
            },
            child: Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _webViewController.clearCache();
    super.dispose();
  }
}