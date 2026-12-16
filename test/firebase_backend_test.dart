import 'package:flutter_test/flutter_test.dart';
import 'package:kankor_pro/services/firebase_backend.dart';

void main() {
  test(
    'unconfigured Firebase reports setup instructions before networking',
    () async {
      final backend = FirebaseBackend(apiKey: '', projectId: '');
      addTearDown(backend.dispose);

      expect(backend.isConfigured, isFalse);
      await expectLater(
        backend.signIn(email: 'student@example.com', password: 'password123'),
        throwsA(
          isA<FirebaseBackendException>().having(
            (error) => error.message,
            'message',
            contains('FIREBASE_API_KEY'),
          ),
        ),
      );
    },
  );

  test(
    'unconfigured Firebase rejects Google sign-in before networking',
    () async {
      final backend = FirebaseBackend(apiKey: '', projectId: '');
      addTearDown(backend.dispose);

      await expectLater(
        backend.signInWithGoogle(idToken: 'google-id-token'),
        throwsA(
          isA<FirebaseBackendException>().having(
            (error) => error.message,
            'message',
            contains('FIREBASE_API_KEY'),
          ),
        ),
      );
    },
  );

  test(
    'unconfigured Firebase rejects rank uploads before networking',
    () async {
      final backend = FirebaseBackend(apiKey: '', projectId: '');
      addTearDown(backend.dispose);

      await expectLater(
        backend.uploadRankResult(subject: 'Math', correct: 3, total: 5),
        throwsA(
          isA<FirebaseBackendException>().having(
            (error) => error.message,
            'message',
            contains('FIREBASE_API_KEY'),
          ),
        ),
      );
    },
  );

  test(
    'personal progress aggregates scores per subject and skips invalid rows',
    () {
      final backend = FirebaseBackend(apiKey: '', projectId: '');
      addTearDown(backend.dispose);

      final progress = backend.summarizeScoreDocuments([
        _score('Math', correct: 3, total: 4),
        _score('Math', correct: 1, total: 2),
        _score('Science', correct: 4, total: 5),
        _score('Invalid', correct: 8, total: 2),
      ]);

      expect(progress, hasLength(2));
      expect(progress.first.subject, 'Science');
      expect(progress.first.masteryPercent, 80);
      expect(progress.first.quizzes, 1);
      expect(progress.last.subject, 'Math');
      expect(progress.last.correct, 4);
      expect(progress.last.total, 6);
      expect(progress.last.xp, 40);
    },
  );
}

Map<String, dynamic> _score(
  String subject, {
  required int correct,
  required int total,
}) => {
  'fields': {
    'subject': {'stringValue': subject},
    'correct': {'integerValue': '$correct'},
    'total': {'integerValue': '$total'},
  },
};
