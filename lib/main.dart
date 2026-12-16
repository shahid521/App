import 'package:flutter/material.dart';

import 'models.dart';
import 'sample_data.dart';
import 'services/firebase_backend.dart';
import 'screens/admin_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/ranks_screen.dart';
import 'services/google_drive_backup.dart';
import 'services/google_sign_in_service.dart';
import 'services/offline_quiz_cache.dart';
import 'theme.dart';
import 'widgets/app_navigation_bar.dart';

void main() {
  runApp(const KankorApp());
}

class KankorApp extends StatefulWidget {
  const KankorApp({super.key});

  @override
  State<KankorApp> createState() => _KankorAppState();
}

class _KankorAppState extends State<KankorApp> {
  int _selectedTab = 0;
  final Map<String, List<QuizQuestion>> _questions = createSampleQuestions();
  final FirebaseBackend _backend = FirebaseBackend();
  final GoogleSignInService _googleSignIn = GoogleSignInService();
  late final OfflineQuizCacheService _offlineQuizCache =
      OfflineQuizCacheService(googleSignInService: _googleSignIn);
  late final GoogleDriveBackupService _driveBackup = GoogleDriveBackupService(
    googleSignInService: _googleSignIn,
  );

  @override
  void dispose() {
    _backend.dispose();
    _driveBackup.dispose();
    _offlineQuizCache.dispose();
    super.dispose();
  }

  void _updateQuestions(String subject, List<QuizQuestion> questions) {
    setState(() => _questions[subject] = List.of(questions));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kankor Pro',
      debugShowCheckedModeBanner: false,
      theme: buildKankorTheme(),
      home: AnimatedBuilder(
        animation: _backend,
        builder: (context, _) {
          final pages = [
            HomeScreen(
              questions: _questions,
              backend: _backend,
              offlineQuizCache: _offlineQuizCache,
              onOpenAdmin: () => setState(() => _selectedTab = 3),
            ),
            RanksScreen(backend: _backend),
            ProfileScreen(
              backend: _backend,
              questions: _questions,
              driveBackup: _driveBackup,
              googleSignIn: _googleSignIn,
              offlineQuizCache: _offlineQuizCache,
            ),
            AdminScreen(
              questionsBySubject: _questions,
              backend: _backend,
              onQuestionsChanged: _updateQuestions,
            ),
          ];
          return Scaffold(
            body: SafeArea(
              bottom: false,
              child: IndexedStack(index: _selectedTab, children: pages),
            ),
            bottomNavigationBar: AppNavigationBar(
              selectedIndex: _selectedTab,
              onDestinationSelected: (index) =>
                  setState(() => _selectedTab = index),
            ),
          );
        },
      ),
    );
  }
}
