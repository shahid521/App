import 'package:flutter_test/flutter_test.dart';
import 'package:kankor_pro/models.dart';
import 'package:kankor_pro/services/google_drive_backup.dart';

void main() {
  test('backup payload contains question data and a stable export time', () {
    final payload = GoogleDriveBackupService.createBackupPayload(
      {
        'Math': [
          const QuizQuestion(
            id: 'q1',
            topic: 'Algebra',
            prompt: 'What is 2 + 2?',
            answers: ['3', '4'],
            correctIndex: 1,
            explanation: 'Add the two numbers.',
          ),
        ],
      },
      exportedAt: DateTime.utc(2026, 12, 16),
    );

    expect(payload['formatVersion'], 1);
    expect(payload['exportedAt'], '2026-12-16T00:00:00.000Z');
    expect(payload['questions'], [
      {
        'subject': 'Math',
        'id': 'q1',
        'topic': 'Algebra',
        'prompt': 'What is 2 + 2?',
        'answers': ['3', '4'],
        'correctIndex': 1,
        'explanation': 'Add the two numbers.',
      },
    ]);
  });
}
