// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_page_shell.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int _totalRequests = 0;
  int _openRequests = 0;
  int _acceptedRequests = 0;
  int _completedRequests = 0;
  int _totalReviews = 0;
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final client = Supabase.instance.client;
      final results = await Future.wait([
        client.from('support_requests').select('status'),
        client.from('reviews').select('id'),
      ]);

      final requests = List<Map<String, dynamic>>.from(results[0]);
      if (!mounted) return;
      setState(() {
        _totalRequests = requests.length;
        _openRequests =
            requests.where((request) => request['status'] == 'open').length;
        _acceptedRequests =
            requests.where((request) => request['status'] == 'accepted').length;
        _completedRequests = requests
            .where((request) => request['status'] == 'completed')
            .length;
        _totalReviews = results[1].length;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      maxWidth: 1120,
      appBar: AppBar(
        title: const Text('Admin dashboard'),
        actions: [
          IconButton(
            tooltip: 'Refresh dashboard',
            onPressed: _isLoading ? null : _loadStats,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppPageHeading(
            icon: Icons.space_dashboard_outlined,
            title: 'Platform overview',
            subtitle: 'A clear view of activity across Day1Connect.',
          ),
          const SizedBox(height: 24),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadStats,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 90),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_loadError != null)
                    AppEmptyState(
                      icon: Icons.cloud_off_outlined,
                      title: 'Could not load platform statistics',
                      message: _loadError!,
                      action: FilledButton.icon(
                        onPressed: _loadStats,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Try again'),
                      ),
                    )
                  else
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final cardWidth = constraints.maxWidth < 390
                            ? constraints.maxWidth
                            : (constraints.maxWidth - 20) / 2;
                        return Wrap(
                          spacing: 20,
                          runSpacing: 20,
                          children: [
                            SizedBox(
                              width: cardWidth,
                              child: _AdminStatCard(
                                title: 'Total requests',
                                value: _totalRequests,
                                icon: Icons.inbox_outlined,
                                color: AppColors.primary,
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: _AdminStatCard(
                                title: 'Open requests',
                                value: _openRequests,
                                icon: Icons.mark_email_unread_outlined,
                                color: AppColors.warning,
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: _AdminStatCard(
                                title: 'Accepted requests',
                                value: _acceptedRequests,
                                icon: Icons.handshake_outlined,
                                color: const Color(0xFF7C3AED),
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: _AdminStatCard(
                                title: 'Completed requests',
                                value: _completedRequests,
                                icon: Icons.task_alt_rounded,
                                color: AppColors.success,
                              ),
                            ),
                            SizedBox(
                              width: cardWidth,
                              child: _AdminStatCard(
                                title: 'Community reviews',
                                value: _totalReviews,
                                icon: Icons.rate_review_outlined,
                                color: AppColors.accent,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminStatCard extends StatelessWidget {
  const _AdminStatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String title;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppSurface(
      padding: const EdgeInsets.all(22),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$value',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: color,
                      ),
                ),
                const SizedBox(height: 4),
                Text(title, style: Theme.of(context).textTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
