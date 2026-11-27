// ignore: deprecated_member_use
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
      final user = Supabase.instance.client.auth.currentUser;

      if (user == null) {
        return const HomePage();
      }

      var profile = await Supabase.instance.client
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (profile == null) {
        await Supabase.instance.client
            .from('profiles')
            .insert({
          'id': user.id,
          'email': user.email,
        });

        profile = await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle();
      }

      final role =
          (profile?['role'] ?? '')
              .toString()
              .toLowerCase();

      if (role == 'learner') {
        return const LearnerDashboard();
      }

      if (role == 'mentor') {
        return const MentorDashboard();
      }

      return const HomePage();
    } catch (e) {
      debugPrint('AuthWrapper Error: $e');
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