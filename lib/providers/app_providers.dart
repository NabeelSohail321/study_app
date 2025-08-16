import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

import '../controllers/auth_controller.dart';
import '../controllers/chapter_controller.dart';
import '../controllers/content_controller.dart';
import '../controllers/lesson_controller.dart';
import '../controllers/quiz_controller.dart';


List<SingleChildWidget> appProviders = [
  ChangeNotifierProvider(create: (_) => AuthController()),
  ChangeNotifierProvider(create: (_) => ContentController()),
  ChangeNotifierProvider(create: (_) => ChapterController()),
  ChangeNotifierProvider(create: (_) => LessonController()),
  ChangeNotifierProvider(create: (_) => QuizController()),
];