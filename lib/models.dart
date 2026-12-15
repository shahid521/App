import 'package:flutter/material.dart';

class StudySubject {
  const StudySubject({
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
  });

  final String name;
  final String description;
  final IconData icon;
  final Color color;
}

class QuizQuestion {
  const QuizQuestion({
    this.id,
    required this.topic,
    required this.prompt,
    required this.answers,
    required this.correctIndex,
    required this.explanation,
  });

  final String? id;
  final String topic;
  final String prompt;
  final List<String> answers;
  final int correctIndex;
  final String explanation;

  QuizQuestion copyWith({String? id}) => QuizQuestion(
        id: id ?? this.id,
        topic: topic,
        prompt: prompt,
        answers: answers,
        correctIndex: correctIndex,
        explanation: explanation,
      );
}

class LeaderboardEntry {
  const LeaderboardEntry({
    required this.userId,
    required this.displayName,
    required this.xp,
    required this.quizzes,
  });

  final String userId;
  final String displayName;
  final int xp;
  final int quizzes;
}
