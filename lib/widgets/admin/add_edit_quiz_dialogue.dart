// lib/widgets/admin/add_edit_quiz_dialog.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:study_app/controllers/quiz_controller.dart';
import 'package:study_app/models/quiz_model.dart';

class AddEditQuizDialog extends StatefulWidget {
  final String courseId;
  final String? quizId;
  final bool isEditing;
  final Function(String)? onQuizCreated;

  const AddEditQuizDialog({
    required this.courseId,
    this.quizId,
    this.onQuizCreated,
    this.isEditing = false,
    Key? key,
  }) : super(key: key);

  @override
  _AddEditQuizDialogState createState() => _AddEditQuizDialogState();
}

class _AddEditQuizDialogState extends State<AddEditQuizDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  final Map<String, Map<String, dynamic>> _questions = {};
  final List<MapEntry<String, Map<String, dynamic>>> _questionEntries = [];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();

    if (widget.isEditing && widget.quizId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<QuizController>().getQuizById(widget.quizId!);
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final quizController = context.watch<QuizController>();
    final theme = Theme.of(context);
    final isDarkMode = theme.brightness == Brightness.dark;

    // If editing and quiz is loaded, set the form values
    if (widget.isEditing && quizController.currentQuiz != null && _titleController.text.isEmpty) {
      _titleController.text = quizController.currentQuiz!.title;
      // Convert the questions to the correct type
      final questions = quizController.currentQuiz!.questions;
      _questions.clear();
      questions.forEach((key, value) {
        _questions[key] = Map<String, dynamic>.from(value);
      });
      _updateQuestionEntries();
    }

    return AlertDialog(
      title: Text(widget.isEditing ? 'Edit Quiz' : 'Add New Quiz'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Quiz Title',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a title';
                  }
                  return null;
                },
              ),
              SizedBox(height: 20),
              Text(
                'Questions',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              ..._questionEntries.map((entry) => _buildQuestionCard(entry)).toList(),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: _addNewQuestion,
                child: Text('Add Question'),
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
          onPressed: () => _submitForm(quizController),
          child: Text(widget.isEditing ? 'Update' : 'Create'),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(MapEntry<String, Map<String, dynamic>> entry) {
    final questionId = entry.key;
    final questionData = entry.value;
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              questionData['question'] ?? 'Question',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 5),
            ...(questionData['options'] as Map<String, dynamic>?)?.entries.map(
                  (option) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: Row(
                  children: [
                    Text('${option.key}: '),
                    Text(option.value.toString()),
                    if (questionData['correctOption'] == option.key)
                      Icon(Icons.check, size: 16, color: Colors.green),
                  ],
                ),
              ),
            ) ?? [],
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                icon: Icon(Icons.delete, color: Colors.red),
                onPressed: () => _removeQuestion(questionId),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _addNewQuestion() {
    final questionId = 'q${_questions.length + 1}';
    _questions[questionId] = {
      'question': 'New Question ${_questions.length + 1}',
      'options': {
        'A': 'Option A',
        'B': 'Option B',
        'C': 'Option C',
        'D': 'Option D',
      },
      'correctOption': 'A',
    };
    _updateQuestionEntries();
  }

  void _removeQuestion(String questionId) {
    _questions.remove(questionId);
    _updateQuestionEntries();
  }

  void _updateQuestionEntries() {
    _questionEntries.clear();
    _questionEntries.addAll(_questions.entries);
    setState(() {});
  }

  Future<void> _submitForm(QuizController quizController) async {
    if (!_formKey.currentState!.validate()) return;

    if (_questions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please add at least one question')),
      );
      return;
    }

    if (widget.isEditing) {
      await quizController.updateQuiz(
        quizId: widget.quizId!,
        title: _titleController.text,
        questions: _questions,
      );
    } else {
      final quizId = await quizController.addQuiz(
        title: _titleController.text,
        courseId: widget.courseId,
        questions: _questions,
      );

      if (quizId != null && widget.onQuizCreated != null) {
        widget.onQuizCreated!(quizId);
      }
    }

    if (mounted && quizController.errorMessage == null) {
      Navigator.pop(context);
    }
  }
}