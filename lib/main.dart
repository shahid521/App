import 'package:flutter/material.dart';

import 'models.dart';
import 'sample_data.dart';
import 'screens/admin_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/ranks_screen.dart';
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

  void _updateQuestions(String subject, List<QuizQuestion> questions) {
    setState(() => _questions[subject] = List.of(questions));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        questions: _questions,
        onOpenAdmin: () => setState(() => _selectedTab = 3),
      ),
      const RanksScreen(),
      const ProfileScreen(),
      AdminScreen(
        questionsBySubject: _questions,
        onQuestionsChanged: _updateQuestions,
      ),
    ];

    return MaterialApp(
      title: 'Kankor Pro',
      debugShowCheckedModeBanner: false,
      theme: buildKankorTheme(),
      home: Scaffold(
        body: SafeArea(
          bottom: false,
          child: IndexedStack(index: _selectedTab, children: pages),
        ),
        bottomNavigationBar: AppNavigationBar(
          selectedIndex: _selectedTab,
          onDestinationSelected: (index) =>
              setState(() => _selectedTab = index),
        ),
      ),
    );
  }
}
