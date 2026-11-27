// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../profile/profile_page.dart';
import '../notifications/notifications_page.dart';
import '../auth/login_page.dart';
import 'my_assigned_requests_page.dart';

class MentorDashboard extends StatefulWidget {
  const MentorDashboard({super.key});

  @override
  State<MentorDashboard> createState() =>
      _MentorDashboardState();
}

class _MentorDashboardState
    extends State<MentorDashboard> {
  List<dynamic> requests = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadRequests();
  }

  Future<void> loadRequests() async {
    final data = await Supabase.instance.client
        .from('support_requests')
        .select()
        .eq('status', 'open');

    setState(() {
      requests = data;
      isLoading = false;
    });
  }

  Future<void> acceptRequest(dynamic request) async {
    try {
      final user =
          Supabase.instance.client.auth.currentUser;

      await Supabase.instance.client
          .from('support_requests')
          .update({
        'status': 'accepted',
        'mentor_id': user!.id,
      })
          .eq('id', request['id']);

      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Request accepted successfully',
          ),
        ),
      );

      loadRequests();
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }
  }

  Future<void> logout() async {
    await Supabase.instance.client.auth.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) =>
            const LoginPage(),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mentor Dashboard',
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const NotificationsPage(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      const ProfilePage(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: logout,
          ),
        ],
      ),
      floatingActionButton:
          FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  const MyAssignedRequestsPage(),
            ),
          );
        },
        icon: const Icon(Icons.assignment),
        label: const Text('Assigned'),
      ),
      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : requests.isEmpty
              ? const Center(
                  child: Text(
                    'No open requests',
                  ),
                )
              : ListView.builder(
                  itemCount: requests.length,
                  itemBuilder:
                      (context, index) {
                    final request =
                        requests[index];

                    return Card(
                      margin:
                          const EdgeInsets.all(10),
                      child: ListTile(
                        title: Text(
                          request['title'] ??
                              '',
                        ),
                        subtitle: Text(
                          request['description'] ??
                              '',
                        ),
                        trailing: ElevatedButton(
                          onPressed: () =>
                              acceptRequest(
                            request,
                          ),
                          child: const Text(
                            'Accept',
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}