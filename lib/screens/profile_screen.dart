import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/ui_helpers.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 20, 18, 30),
      children: [
        Row(
          children: [
            const Expanded(
              child: Text('Your profile',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
            ),
            IconButton(
              tooltip: 'Settings',
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings will be available later.')),
              ),
              icon: const Icon(Icons.settings_outlined, color: muted),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(19),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
                colors: [Color(0xFF7451C8), Color(0xFF9A75E4)]),
            borderRadius: BorderRadius.circular(22),
            boxShadow: const [
              BoxShadow(
                  color: Color(0x443C2370),
                  offset: Offset(0, 6),
                  blurRadius: 0),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white54, width: 3),
                  color: Colors.white.withValues(alpha: 0.15),
                ),
                alignment: Alignment.center,
                child: const Text('S',
                    style:
                        TextStyle(fontSize: 28, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 15),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Sk Hussainkhil',
                        style: TextStyle(
                            fontSize: 20, fontWeight: FontWeight.w900)),
                    SizedBox(height: 4),
                    Text('Joined October 2026 · Best streak 0 days',
                        style: TextStyle(fontSize: 12)),
                    SizedBox(height: 6),
                    Text('Finish a quiz today to start a streak.',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 19),
        const Row(
          children: [
            Expanded(
                child: MetricCard(
                    icon: Icons.local_fire_department_rounded,
                    value: '0',
                    label: 'Day streak',
                    color: Color(0xFFFF792F))),
            SizedBox(width: 10),
            Expanded(
                child: MetricCard(
                    icon: Icons.bolt_rounded,
                    value: '0',
                    label: 'Total XP',
                    color: violet)),
          ],
        ),
        const Row(
          children: [
            Expanded(
                child: MetricCard(
                    icon: Icons.track_changes_rounded,
                    value: '—',
                    label: 'Accuracy',
                    color: Color(0xFF19C995))),
            SizedBox(width: 10),
            Expanded(
                child: MetricCard(
                    icon: Icons.emoji_events_rounded,
                    value: '0',
                    label: 'Quizzes',
                    color: Color(0xFFFFB423))),
          ],
        ),
        const SizedBox(height: 13),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Expanded(
                        child: Text('This week',
                            style: TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w900))),
                    Text('0 XP',
                        style: TextStyle(
                            color: muted, fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 100,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(7, (index) {
                      final heights = [20.0, 30.0, 16.0, 42.0, 24.0, 34.0, 19.0];
                      final labels = ['W', 'T', 'F', 'S', 'S', 'M', 'T'];
                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: heights[index],
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              decoration: BoxDecoration(
                                color: index == 6
                                    ? violet
                                    : const Color(0xFF393746),
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 9),
                            Text(labels[index],
                                style: TextStyle(
                                    color: index == 6 ? violet : muted,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800)),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 5),
                const Divider(color: Color(0xFF393746)),
                const Text('Practice activity will appear here.',
                    style: TextStyle(color: muted, fontSize: 12)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.flag_outlined, color: violet),
            title: const Text('My learning goal',
                style: TextStyle(fontWeight: FontWeight.w800)),
            subtitle: const Text('Set a daily quiz target'),
            trailing: const Icon(Icons.chevron_right_rounded, color: muted),
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Learning goals will be added later.')),
            ),
          ),
        ),
      ],
    );
  }
}
