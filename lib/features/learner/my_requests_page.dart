// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/widgets/app_page_shell.dart';
import '../chat/request_chat_page.dart';
import '../reviews/review_page.dart';

class MyRequestsPage extends StatefulWidget {
  const MyRequestsPage({super.key});

  @override
  State<MyRequestsPage> createState() => _MyRequestsPageState();
}

class _MyRequestsPageState extends State<MyRequestsPage> {
  List<dynamic> _requests = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });

    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        throw StateError('Your session has expired. Please sign in again.');
      }

      final data = await Supabase.instance.client
          .from('support_requests')
          .select()
          .eq('learner_id', user.id)
          .order('created_at', ascending: false);

      if (!mounted) return;
      setState(() => _requests = data);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF15803D);
      case 'accepted':
        return const Color(0xFFB45309);
      case 'open':
        return const Color(0xFF2563EB);
      default:
        return const Color(0xFF64748B);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      maxWidth: 1120,
      appBar: AppBar(
        title: const Text('My requests'),
        actions: [
          IconButton(
            tooltip: 'Refresh requests',
            onPressed: _isLoading ? null : _loadRequests,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppPageHeading(
            icon: Icons.inbox_outlined,
            title: 'Your support requests',
            subtitle: _isLoading
                ? 'Loading your requests...'
                : '${_requests.length} '
                    '${_requests.length == 1 ? 'request' : 'requests'} in your workspace.',
          ),
          const SizedBox(height: 22),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadRequests,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 80),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_loadError != null)
                    AppEmptyState(
                      icon: Icons.cloud_off_outlined,
                      title: 'Could not load your requests',
                      message: _loadError!,
                      action: FilledButton.icon(
                        onPressed: _loadRequests,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Try again'),
                      ),
                    )
                  else if (_requests.isEmpty)
                    const AppEmptyState(
                      icon: Icons.inbox_outlined,
                      title: 'Your list is clear',
                      message:
                          'When you submit a support request, its status and conversation will appear here.',
                    )
                  else
                    ..._requests.map(
                      (request) => _LearnerRequestCard(
                        request: request,
                        statusColor: _statusColor(
                          (request['status'] ?? 'open').toString(),
                        ),
                        onOpenChat: () {
                          final id = request['id'];
                          if (id == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'This request cannot be opened because it has no ID.',
                                ),
                              ),
                            );
                            return;
                          }
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => RequestChatPage(
                                requestId: id.toString(),
                              ),
                            ),
                          );
                        },
                        onReview: request['status'] == 'completed'
                            ? () {
                                final requestId = request['id'];
                                final mentorId = request['mentor_id'];
                                if (requestId == null ||
                                    mentorId == null ||
                                    mentorId.toString().isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'A mentor must be assigned before you can review this request.',
                                      ),
                                    ),
                                  );
                                  return;
                                }
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) => ReviewPage(
                                      requestId: requestId.toString(),
                                      mentorId: mentorId.toString(),
                                    ),
                                  ),
                                );
                              }
                            : null,
                      ),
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

class _LearnerRequestCard extends StatelessWidget {
  const _LearnerRequestCard({
    required this.request,
    required this.statusColor,
    required this.onOpenChat,
    required this.onReview,
  });

  final dynamic request;
  final Color statusColor;
  final VoidCallback onOpenChat;
  final VoidCallback? onReview;

  @override
  Widget build(BuildContext context) {
    final title = (request['title'] ?? 'Untitled request').toString();
    final description = (request['description'] ?? '').toString();
    final status = (request['status'] ?? 'open').toString();
    final category = request['category']?.toString();

    return AppSurface(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const SizedBox(width: 12),
              _RequestStatus(status: status, color: statusColor),
            ],
          ),
          if (category != null && category.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              category,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
          if (description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(description),
          ],
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              OutlinedButton.icon(
                onPressed: onOpenChat,
                icon: const Icon(Icons.forum_outlined, size: 18),
                label: const Text('Open conversation'),
              ),
              if (onReview != null)
                ElevatedButton.icon(
                  onPressed: onReview,
                  icon: const Icon(Icons.star_outline_rounded, size: 18),
                  label: const Text('Review mentor'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RequestStatus extends StatelessWidget {
  const _RequestStatus({required this.status, required this.color});

  final String status;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
