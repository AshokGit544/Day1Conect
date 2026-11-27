// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() =>
      _AdminDashboardState();
}

class _AdminDashboardState
    extends State<AdminDashboard> {
  int totalRequests = 0;
  int openRequests = 0;
  int acceptedRequests = 0;
  int completedRequests = 0;
  int totalReviews = 0;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadStats();
  }

  Future<void> loadStats() async {
    try {
      final requests = await Supabase.instance.client
          .from('support_requests')
          .select();

      final reviews = await Supabase.instance.client
          .from('reviews')
          .select();

      setState(() {
        totalRequests = requests.length;

        openRequests = requests
            .where((r) => r['status'] == 'open')
            .length;

        acceptedRequests = requests
            .where(
                (r) => r['status'] == 'accepted')
            .length;

        completedRequests = requests
            .where(
                (r) => r['status'] == 'completed')
            .length;

        totalReviews = reviews.length;

        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });

      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  Widget statCard(
      String title,
      String value,
      Color color) {
    return Card(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style:
                  const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text('Admin Dashboard'),
      ),
      body: isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(),
            )
          : ListView(
              padding:
                  const EdgeInsets.all(16),
              children: [
                statCard(
                  'Total Requests',
                  totalRequests.toString(),
                  Colors.blue,
                ),
                statCard(
                  'Open Requests',
                  openRequests.toString(),
                  Colors.orange,
                ),
                statCard(
                  'Accepted Requests',
                  acceptedRequests
                      .toString(),
                  Colors.purple,
                ),
                statCard(
                  'Completed Requests',
                  completedRequests
                      .toString(),
                  Colors.green,
                ),
                statCard(
                  'Total Reviews',
                  totalReviews.toString(),
                  Colors.red,
                ),
              ],
            ),
    );
  }
}