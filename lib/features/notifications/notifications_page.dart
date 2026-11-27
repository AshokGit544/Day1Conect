// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() =>
      _NotificationsPageState();
}

class _NotificationsPageState
    extends State<NotificationsPage> {
  List<dynamic> notifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadNotifications();
  }

  Future<void> loadNotifications() async {
    try {
      final data = await Supabase.instance.client
          .from('notifications')
          .select()
          .order(
            'created_at',
            ascending: false,
          );

      setState(() {
        notifications = data;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Notifications',
        ),
      ),
      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : notifications.isEmpty
              ? const Center(
                  child: Text(
                    'No notifications',
                  ),
                )
              : ListView.builder(
                  itemCount:
                      notifications.length,
                  itemBuilder:
                      (context, index) {
                    final notification =
                        notifications[index];

                    return Card(
                      margin:
                          const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        leading: Icon(
                          notification['is_read']
                                  == true
                              ? Icons
                                  .notifications_none
                              : Icons
                                  .notifications_active,
                          color: Colors.blue,
                        ),
                        title: Text(
                          notification['title'] ??
                              '',
                        ),
                        subtitle: Text(
                          notification['message'] ??
                              '',
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}