import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../home/home_page.dart';
import '../learner/learner_dashboard.dart';
import '../mentor/mentor_dashboard.dart';

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  Future<Widget> determineStartPage() async {
    try {
      final session =
          Supabase.instance.client.auth.currentSession;

      print('SESSION: $session');

      final user =
          Supabase.instance.client.auth.currentUser;

      print('USER: ${user?.id}');

      if (user == null) {
        print('NO USER FOUND');
        return const HomePage();
      }

      final profile = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      print('PROFILE: $profile');

      if (profile == null) {
        print('PROFILE NOT FOUND');
        return const HomePage();
      }

      final role =
          (profile['role'] ?? '').toString().toLowerCase();

      print('ROLE: $role');

      if (role == 'learner') {
        return const LearnerDashboard();
      }

      if (role == 'mentor') {
        return const MentorDashboard();
      }

      return const HomePage();
    } catch (e) {
      print('AUTH WRAPPER ERROR: $e');
      return const HomePage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Widget>(
      future: determineStartPage(),
      builder: (context, snapshot) {
        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        return snapshot.data ?? const HomePage();
      },
    );
  }
}