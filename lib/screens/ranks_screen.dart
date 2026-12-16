import 'package:flutter/material.dart';

import '../models.dart';
import '../services/firebase_backend.dart';
import '../theme.dart';
import '../widgets/ui_helpers.dart';

class RanksScreen extends StatefulWidget {
  const RanksScreen({required this.backend, super.key});

  final FirebaseBackend backend;

  @override
  State<RanksScreen> createState() => _RanksScreenState();
}

class _RanksScreenState extends State<RanksScreen> {
  List<SubjectProgress> _progress = const [];
  bool _loading = false;
  String? _error;
  int _loadGeneration = 0;

  @override
  void initState() {
    super.initState();
    widget.backend.addListener(_backendChanged);
    _loadProgress();
  }

  @override
  void dispose() {
    widget.backend.removeListener(_backendChanged);
    super.dispose();
  }

  void _backendChanged() {
    if (!widget.backend.isSignedIn) {
      _loadGeneration++;
      setState(() {
        _progress = const [];
        _error = null;
        _loading = false;
      });
      return;
    }
    _loadProgress();
  }

  Future<void> _loadProgress() async {
    if (!widget.backend.isConfigured || !widget.backend.isSignedIn) return;
    final generation = ++_loadGeneration;
    final userId = widget.backend.currentUser!.id;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final progress = await widget.backend.loadPersonalProgress();
      if (mounted &&
          generation == _loadGeneration &&
          widget.backend.currentUser?.id == userId) {
        setState(() => _progress = progress);
      }
    } on FirebaseBackendException catch (error) {
      if (mounted &&
          generation == _loadGeneration &&
          widget.backend.currentUser?.id == userId) {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted && generation == _loadGeneration) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalCorrect = _progress.fold<int>(
      0,
      (sum, item) => sum + item.correct,
    );
    final totalQuestions = _progress.fold<int>(
      0,
      (sum, item) => sum + item.total,
    );
    final overallMastery = totalQuestions == 0
        ? 0
        : (totalCorrect / totalQuestions * 100).round();
    final isSignedIn = widget.backend.isSignedIn;

    return RefreshIndicator(
      onRefresh: _loadProgress,
      color: violet,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Eyebrow('Your learning journey', color: violet),
                    SizedBox(height: 8),
                    Text(
                      'My progress',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Refresh progress',
                onPressed: _loading ? null : _loadProgress,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _OverviewCard(
            mastery: overallMastery,
            quizzes: _progress.fold<int>(0, (sum, item) => sum + item.quizzes),
            questions: totalQuestions,
            signedIn: isSignedIn,
          ),
          if (_loading) ...[
            const SizedBox(height: 16),
            const LinearProgressIndicator(color: violet),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  _error!,
                  style: const TextStyle(color: Color(0xFFE4A9B7)),
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          const Eyebrow('Subject mastery'),
          const SizedBox(height: 12),
          if (!isSignedIn)
            const _EmptyProgressCard(
              icon: Icons.lock_outline_rounded,
              title: 'Your progress is private',
              message:
                  'Sign in and complete quizzes to build your personal mastery profile.',
            )
          else if (!_loading && _progress.isEmpty && _error == null)
            const _EmptyProgressCard(
              icon: Icons.auto_awesome_rounded,
              title: 'A fresh start',
              message:
                  'Complete a quiz and your subject strengths will appear here.',
            )
          else
            ...List.generate(
              _progress.length,
              (index) => _SubjectProgressCard(
                rank: index + 1,
                progress: _progress[index],
              ),
            ),
          const SizedBox(height: 14),
          const Text(
            'In-app progress is private; Drive backups may be visible to folder members.',
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({
    required this.mastery,
    required this.quizzes,
    required this.questions,
    required this.signedIn,
  });

  final int mastery;
  final int quizzes;
  final int questions;
  final bool signedIn;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF40334F), Color(0xFF292633)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: violet.withValues(alpha: 0.22)),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 76,
            height: 76,
            child: Stack(
              alignment: Alignment.center,
              children: [
                CircularProgressIndicator(
                  value: mastery / 100,
                  strokeWidth: 7,
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  color: const Color(0xFFC5ADEE),
                ),
                Text(
                  signedIn ? '$mastery%' : '—',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 17),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Overall mastery',
                  style: TextStyle(
                    color: Color(0xFFE2D9EF),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  signedIn
                      ? '$quizzes quizzes · $questions questions'
                      : 'Keep growing at your pace',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  mastery >= 80
                      ? 'You’re building a strong foundation.'
                      : mastery >= 50
                      ? 'Steady practice is paying off.'
                      : 'Every question is a chance to improve.',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectProgressCard extends StatelessWidget {
  const _SubjectProgressCard({required this.rank, required this.progress});

  final int rank;
  final SubjectProgress progress;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      color: panel,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: violet.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$rank',
                    style: const TextStyle(
                      color: Color(0xFFC5ADEE),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    progress.subject,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${progress.masteryPercent}%',
                  style: const TextStyle(
                    color: Color(0xFFC5ADEE),
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: LinearProgressIndicator(
                value: progress.accuracy.clamp(0, 1),
                minHeight: 8,
                backgroundColor: panelRaised,
                color: const Color(0xFFB4DDC9),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${progress.correct}/${progress.total} correct  ·  '
              '${progress.quizzes} ${progress.quizzes == 1 ? 'quiz' : 'quizzes'}  ·  '
              '${progress.xp} learning points',
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyProgressCard extends StatelessWidget {
  const _EmptyProgressCard({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: panel,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(icon, color: violet, size: 32),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: muted, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }
}
