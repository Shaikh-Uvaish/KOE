import 'package:go_router/go_router.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/recognition/presentation/recognition_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../features/translation/presentation/translation_result_screen.dart';

class AppRouter {
  static final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const SplashScreen()),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/recognition',
        builder: (context, state) => const RecognitionScreen(),
      ),
      GoRoute(
        path: '/result',
        builder: (context, state) => TranslationResultScreen(
          words: (state.extra as List?)?.cast<String>() ?? const [],
        ),
      ),
    ],
  );
}