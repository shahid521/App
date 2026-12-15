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
    required this.topic,
    required this.prompt,
    required this.answers,
    required this.correctIndex,
    required this.explanation,
  });

  final String topic;
  final String prompt;
  final List<String> answers;
  final int correctIndex;
  final String explanation;
}
