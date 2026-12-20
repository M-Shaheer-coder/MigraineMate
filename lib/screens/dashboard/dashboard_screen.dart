
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../services/data_service.dart';
import '../../widgets/glass_card.dart';
import '../../widgets/hover_effect.dart';
import '../diary/add_episode_screen.dart';
import '../insights/insights_screen.dart';
import '../profile/profile_screen.dart';
import '../water/water_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  DateTime? _episodeDate(Map<String, dynamic> data) {
    final value = data['date'] ?? data['createdAt'];

    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);

    return null;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date unavailable';
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ThemeController.comfortMode,
      builder: (context, isComfort, child) {
        final Color cyan = isComfort
            ? ComfortColors.primary
            : AppColors.almondSilk;

        final Color violet = isComfort
            ? ComfortColors.secondary
            : AppColors.lilacAsh;

        final Color pink = isComfort
            ? ComfortColors.champagne
            : const Color(0xFFFF70B7);

        final Color muted = isComfort
            ? ComfortColors.muted
            : AppColors.lilacAsh;

        final Color mainText = isComfort
            ? ComfortColors.text
            : AppColors.parchment;

        final Color dividerColor = isComfort
            ? ComfortColors.border
            : Colors.white24;

        final Color profileBackground = isComfort
            ? ComfortColors.secondary
            : const Color(0xFF42366F);

        final Color insightStart = isComfort
            ? const Color(0xFFEADCCB)
            : const Color(0xFF29265C);

        final Color insightMiddle = isComfort
            ? const Color(0xFFF8EBDD)
            : const Color(0xFF183D5B);

        final Color insightEnd = isComfort
            ? const Color(0xFFFFFDF8)
            : const Color(0xFF25204A);

        final Color waterText = isComfort
            ? ComfortColors.muted
            : const Color(0xFFDFDDF4);

        final name = FirebaseAuth.instance.currentUser
                ?.displayName
                ?.split(' ')
                .first ??
            'there';

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 115),
          children: [
            // Welcome header and profile photo.
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'YOUR WELLNESS SPACE',
                        style: TextStyle(
                          letterSpacing: 2,
                          color: cyan,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Welcome back!',
                        style: TextStyle(
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                          color: mainText,
                        ),
                      ),
                      Text(
                        'Small steps. Better understanding.',
                        style: TextStyle(color: muted),
                      ),
                    ],
                  ),
                ),
                HoverEffect(
                  glowColor: violet,
                  child: StreamBuilder<User?>(
                    stream: FirebaseAuth.instance.userChanges(),
                    builder: (context, snapshot) {
                      final user =
                          snapshot.data ?? FirebaseAuth.instance.currentUser;
                      final photoUrl = user?.photoURL;

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const ProfileScreen(),
                            ),
                          );
                        },
                        child: CircleAvatar(
                          radius: 27,
                          backgroundColor: profileBackground,
                          backgroundImage:
                              photoUrl != null && photoUrl.isNotEmpty
                                  ? NetworkImage(photoUrl)
                                  : null,
                          child: photoUrl == null || photoUrl.isEmpty
                              ? const Icon(
                                  Icons.person,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 5),

            Text(
              'Hello, $name!',
              style: TextStyle(color: muted),
            ),

            const SizedBox(height: 24),

            // Insights and Analytics shortcut.
            HoverEffect(
              glowColor: cyan,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const InsightsScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      colors: [
                        insightStart,
                        insightMiddle,
                        insightEnd,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(
                      color: cyan.withValues(alpha: 0.48),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: violet.withValues(alpha: 0.22),
                        blurRadius: 24,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: cyan.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Icon(
                              Icons.auto_graph_rounded,
                              color: cyan,
                              size: 28,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.arrow_outward_rounded,
                            color: cyan,
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'INSIGHTS & ANALYTICS',
                        style: TextStyle(
                          color: cyan,
                          letterSpacing: 2,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        'Understand your patterns.',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: mainText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Explore migraine trends, severity, symptoms '
                        'and your personal tracking statistics.',
                        style: TextStyle(
                          color: muted,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Row(
                        children: [
                          Text(
                            'Explore your insights',
                            style: TextStyle(
                              color: cyan,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Icon(
                            Icons.east_rounded,
                            color: cyan,
                            size: 18,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Tracking statistics.
            HoverEffect(
              glowColor: cyan,
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your tracking snapshot',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: mainText,
                      ),
                    ),
                    const SizedBox(height: 16),
                    StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                      stream: DataService().watch('episodes'),
                      builder: (context, snapshot) {
                        if (snapshot.hasError) {
                          return const Text(
                            'Unable to load your tracking statistics.',
                            style: TextStyle(color: Colors.redAccent),
                          );
                        }

                        if (snapshot.connectionState ==
                                ConnectionState.waiting &&
                            !snapshot.hasData) {
                          return Center(
                            child: CircularProgressIndicator(color: cyan),
                          );
                        }

                        final docs = snapshot.data?.docs ?? [];

                        final severities = docs.map((doc) {
                          final value = doc.data()['severity'];
                          return value is num ? value.toDouble() : 0.0;
                        }).toList();

                        final average = severities.isEmpty
                            ? 0.0
                            : severities.reduce((a, b) => a + b) /
                                severities.length;

                        final now = DateTime.now();
                        final weekStart =
                            now.subtract(const Duration(days: 7));

                        final weeklyEpisodes = docs.where((doc) {
                          final date = _episodeDate(doc.data());

                          return date != null &&
                              !date.isBefore(weekStart) &&
                              !date.isAfter(now);
                        }).length;

                        return Column(
                          children: [
                            Row(
                              children: [
                                _Metric(
                                  value: '${docs.length}',
                                  label: 'Total episodes',
                                  color: cyan,
                                  muted: muted,
                                ),
                                _Metric(
                                  value: average.toStringAsFixed(1),
                                  label: 'Avg. severity',
                                  color: pink,
                                  muted: muted,
                                ),
                                _Metric(
                                  value: '$weeklyEpisodes',
                                  label: 'Last 7 days',
                                  color: violet,
                                  muted: muted,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Divider(color: dividerColor),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(
                                  Icons.history,
                                  color: cyan,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Latest migraine',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: mainText,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  docs.isEmpty
                                      ? 'No records yet'
                                      : _formatDate(
                                          _episodeDate(docs.first.data()),
                                        ),
                                  style: TextStyle(color: muted),
                                ),
                              ],
                            ),
                            if (docs.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Severity: '
                                  '${docs.first.data()['severity'] ?? 'N/A'}/10',
                                  style: TextStyle(color: pink),
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Migraine check-in.
            HoverEffect(
              glowColor: pink,
              child: GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'A gentle check-in',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        color: mainText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Have you experienced a migraine recently? '
                      'Recording details can help you notice patterns over time.',
                      style: TextStyle(
                        color: muted,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddEpisodeScreen(),
                          ),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Log a migraine'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Recent activity',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: mainText,
              ),
            ),

            const SizedBox(height: 10),

            // Recent migraine records.
            StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: DataService().watch('episodes'),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Text(
                    'Could not load recent activity.',
                    style: TextStyle(color: Colors.redAccent),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return Center(
                    child: CircularProgressIndicator(color: cyan),
                  );
                }

                final docs = snapshot.data?.docs ?? [];

                if (docs.isEmpty) {
                  return GlassCard(
                    child: Text(
                      'Your recent migraine records will appear here.',
                      style: TextStyle(color: muted),
                    ),
                  );
                }

                return Column(
                  children: docs.take(3).map((doc) {
                    final data = doc.data();

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: HoverEffect(
                        glowColor: pink,
                        child: GlassCard(
                          child: Row(
                            children: [
                              Icon(
                                Icons.bolt,
                                color: pink,
                                size: 28,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _formatDate(_episodeDate(data)),
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: mainText,
                                      ),
                                    ),
                                    Text(
                                      'Severity: '
                                      '${data['severity'] ?? 'N/A'}/10',
                                      style: TextStyle(color: cyan),
                                    ),
                                    Text(
                                      'Duration: '
                                      '${data['duration'] ?? 'Not set'}',
                                      style: TextStyle(color: muted),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),

            const SizedBox(height: 20),

            Text(
              'Your daily reminder',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: mainText,
              ),
            ),

            const SizedBox(height: 10),

            // Water reminder shortcut.
            HoverEffect(
              glowColor: cyan,
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const WaterScreen(),
                    ),
                  );
                },
                child: GlassCard(
                  child: Row(
                    children: [
                      Icon(
                        Icons.water_drop_rounded,
                        color: cyan,
                        size: 32,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Water Reminder',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: mainText,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              'Track your daily water intake and hydration goal.',
                              style: TextStyle(
                                color: waterText,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: cyan,
                        size: 17,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Metric extends StatelessWidget {
  final String value;
  final String label;
  final Color color;
  final Color muted;

  const _Metric({
    required this.value,
    required this.label,
    required this.color,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 900),
            builder: (context, animationValue, child) {
              return Transform.scale(
                scale: 0.8 + 0.2 * animationValue,
                child: child,
              );
            },
            child: Text(
              value,
              style: TextStyle(
                fontSize: 25,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: muted,
            ),
          ),
        ],
      ),
    );
  }
}
