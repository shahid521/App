import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/ui_helpers.dart';

class RanksScreen extends StatelessWidget {
  const RanksScreen({super.key});

  static const _players = [
    ('AM', 'Ahmad M.', '2,840 XP'),
    ('FS', 'Fatima S.', '2,460 XP'),
    ('NK', 'Nasir K.', '2,125 XP'),
    ('SK', 'Sk Hussainkhil', '0 XP'),
    ('ZH', 'Zahra H.', '1,790 XP'),
    ('MR', 'Maryam R.', '1,540 XP'),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        const Eyebrow('Keep learning, keep climbing', color: violet),
        const SizedBox(height: 8),
        Text('Ranks',
            style: Theme.of(context)
                .textTheme
                .headlineLarge
                ?.copyWith(fontWeight: FontWeight.w900)),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF7040DA), Color(0xFF9A6BFF)]),
            borderRadius: BorderRadius.circular(22),
          ),
          child: const Row(
            children: [
              Icon(Icons.emoji_events_rounded,
                  size: 38, color: Color(0xFFFFD166)),
              SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Your current rank',
                        style: TextStyle(
                            color: Color(0xFFE5D9FF),
                            fontWeight: FontWeight.w700)),
                    SizedBox(height: 4),
                    Text('#4 this week',
                        style: TextStyle(
                            fontSize: 22,
                            color: Colors.white,
                            fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
              Icon(Icons.bolt_rounded, color: Colors.white),
              SizedBox(width: 3),
              Text('0 XP',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
        const SizedBox(height: 25),
        const Eyebrow('This week'),
        const SizedBox(height: 12),
        ...List.generate(_players.length, (index) {
          final player = _players[index];
          final isCurrentUser = index == 3;
          final medalColor = switch (index) {
            0 => const Color(0xFFFFD166),
            1 => const Color(0xFFC9CBD6),
            2 => const Color(0xFFCD8A5A),
            _ => muted,
          };
          return Card(
            color: isCurrentUser ? const Color(0xFF29213B) : panel,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              child: Row(
                children: [
                  SizedBox(
                    width: 28,
                    child: Text('${index + 1}',
                        style: TextStyle(
                            color: medalColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w900)),
                  ),
                  CircleAvatar(
                    radius: 21,
                    backgroundColor: index == 0
                        ? const Color(0xFFFFD166)
                        : violet.withValues(alpha: 0.2),
                    child: Text(player.$1,
                        style: TextStyle(
                            color: index == 0 ? ink : violet,
                            fontSize: 12,
                            fontWeight: FontWeight.w900)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(player.$2,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                  ),
                  Text(player.$3,
                      style: TextStyle(
                          color: isCurrentUser ? violet : muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w800)),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 10),
        const Text(
          'Rankings are sample data for now.',
          textAlign: TextAlign.center,
          style: TextStyle(color: muted, fontSize: 12),
        ),
      ],
    );
  }
}
