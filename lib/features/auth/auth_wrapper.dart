// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/widgets/app_page_shell.dart';
import '../admin/admin_dashboard.dart';
import '../home/home_page.dart';
import '../learner/learner_dashboard.dart';
import '../mentor/mentor_dashboard.dart';
import '../role_selection/role_selection_page.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  late Future<Widget> _startPage;

  @override
  void initState() {
    super.initState();
    _startPage = _determineStartPage();
  }

  Future<Widget> _determineStartPage() async {
    final client = Supabase.instance.client;
    final user = client.auth.currentUser;

    if (user == null) return const HomePage();

    var profile = await client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (profile == null) {
      await client.from('profiles').insert({
        'id': user.id,
        'email': user.email,
      });
      profile = await client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();
    }

    switch ((profile?['role'] ?? '').toString().toLowerCase()) {
      case 'learner':
        return const LearnerDashboard();
      case 'mentor':
        return const MentorDashboard();
      case 'admin':
        return const AdminDashboard();
      default:
        return const RoleSelectionPage();
    }
  }

  void _retry() {
    setState(() => _startPage = _determineStartPage());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: _startPage,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: AppEmptyState(
                    icon: Icons.cloud_off_outlined,
                    title: 'Unable to load your workspace',
                    message:
                        'Check your connection and try again. ${snapshot.error}',
                    action: FilledButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Try again'),
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return snapshot.data ?? const HomePage();
      },
    );
  }
}
