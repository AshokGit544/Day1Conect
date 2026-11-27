import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_page_shell.dart';
import '../learner/learner_dashboard.dart';
import '../mentor/mentor_dashboard.dart';

class RoleSelectionPage extends StatefulWidget {
  const RoleSelectionPage({super.key});

  @override
  State<RoleSelectionPage> createState() => _RoleSelectionPageState();
}

class _RoleSelectionPageState extends State<RoleSelectionPage> {
  String? _savingRole;

  Future<void> _selectRole(String role) async {
    if (_savingRole != null) return;
    setState(() => _savingRole = role);

    try {
      final client = Supabase.instance.client;
      final user = client.auth.currentUser;
      if (user == null) {
        throw StateError('Your session has expired. Please sign in again.');
      }

      await client.from('profiles').update({'role': role}).eq('id', user.id);
      if (!mounted) return;

      final destination = role == 'learner'
          ? const LearnerDashboard()
          : const MentorDashboard();
      unawaited(
        Navigator.of(context).pushReplacement<void, void>(
          MaterialPageRoute<void>(builder: (_) => destination),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save your role: $error')),
      );
    } finally {
      if (mounted) setState(() => _savingRole = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final cardWidth =
              constraints.maxWidth < 640 ? constraints.maxWidth : 340.0;
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.diversity_3_outlined,
                      color: AppColors.primary,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Choose your path',
                    style: Theme.of(context).textTheme.headlineLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Select how you would like to take part in Day1Connect.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: 36),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 20,
                    runSpacing: 20,
                    children: [
                      _RoleCard(
                        width: cardWidth,
                        title: 'I am a learner',
                        subtitle:
                            'Get practical guidance for your work and career.',
                        icon: Icons.school_outlined,
                        isLoading: _savingRole == 'learner',
                        isDisabled: _savingRole != null,
                        onTap: () => _selectRole('learner'),
                      ),
                      _RoleCard(
                        width: cardWidth,
                        title: 'I am a mentor',
                        subtitle:
                            'Share your experience and help someone grow.',
                        icon: Icons.people_outline_rounded,
                        isLoading: _savingRole == 'mentor',
                        isDisabled: _savingRole != null,
                        onTap: () => _selectRole('mentor'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.width,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isLoading,
    required this.isDisabled,
    required this.onTap,
  });

  final double width;
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isLoading;
  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: isDisabled ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 32, color: AppColors.primary),
                    const Spacer(),
                    if (isLoading)
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      const Icon(
                        Icons.arrow_outward_rounded,
                        color: AppColors.textMuted,
                      ),
                  ],
                ),
                const SizedBox(height: 28),
                Text(title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
