
import 'package:flutter/material.dart';
import '../auth/auth_gate.dart';

import '../../services/auth_service.dart';
import '../../widgets/glass_card.dart';
import '../insights/insights_screen.dart';
import '../medication/medication_screen.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_screen.dart';
import '../water/water_screen.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  bool _signingOut = false;

  Future<void> _signOut() async {
    if (_signingOut) return;

    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sign out?'),
          content: const Text(
            'Are you sure you want to sign out of MigraineMate?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Sign out'),
            ),
          ],
        );
      },
    );

    if (shouldSignOut != true || !mounted) return;

    setState(() {
      _signingOut = true;
    });

    try {
      await AuthService().logout();

      if (!mounted) return;

      Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const AuthGate(),
        ),
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Sign out failed: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _signingOut = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
      children: [
        const Text(
          'More Tools',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Manage your wellness tools and preferences.',
          style: TextStyle(color: Color(0xFFB8B8D2)),
        ),
        const SizedBox(height: 22),

        // Profile
        _Tile(
          icon: Icons.person_outline,
          title: 'My Profile',
          subtitle: 'Manage your personal information',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProfileScreen(),
              ),
            );
          },
        ),

        // Medication Tracker
        _Tile(
          icon: Icons.medication_outlined,
          title: 'Medication Tracker',
          subtitle: 'Manage your medication records',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const MedicationScreen(),
              ),
            );
          },
        ),

        // Insights and Statistics
        _Tile(
          icon: Icons.insights_rounded,
          title: 'Insights & Statistics',
          subtitle: 'Explore your migraine patterns and trends',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const InsightsScreen(),
              ),
            );
          },
        ),

        // Water Reminder
        _Tile(
          icon: Icons.water_drop_outlined,
          title: 'Water Reminder',
          subtitle: 'Track your daily hydration',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const WaterScreen(),
              ),
            );
          },
        ),

        // Settings
        _Tile(
          icon: Icons.settings_outlined,
          title: 'Settings & Comfort Mode',
          subtitle: 'Customize your app experience',
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SettingsScreen(),
              ),
            );
          },
        ),

        const SizedBox(height: 14),

        const GlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'A gentle reminder',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'MigraineMate helps you record patterns and '
                'manage wellness information. It does not replace '
                'professional medical advice.',
                style: TextStyle(
                  color: Color(0xFFB8B8D2),
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // Sign Out
        _Tile(
          icon: Icons.logout_rounded,
          title: _signingOut ? 'Signing Out...' : 'Sign Out',
          subtitle: _signingOut
              ? 'Please wait'
              : 'Sign out of your account',
          onTap: _signingOut ? null : _signOut,
        ),

        if (_signingOut) ...[
          const SizedBox(height: 12),
          const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF39D9E8),
            ),
          ),
        ],
      ],
    );
  }
}

class _Tile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback? onTap;

  const _Tile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        onTap: onTap,
        child: GlassCard(
          child: Row(
            children: [
              Icon(
                icon,
                color: const Color(0xFF39D9E8),
                size: 27,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: Color(0xFFB8B8D2),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: Color(0xFF39D9E8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
