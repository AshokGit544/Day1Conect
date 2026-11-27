import 'dart:async';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../chat/request_chat_page.dart';

class MyAssignedRequestsPage extends StatefulWidget {
  const MyAssignedRequestsPage({super.key});

  @override
  State<MyAssignedRequestsPage> createState() =>
      _MyAssignedRequestsPageState();
}

class _MyAssignedRequestsPageState extends State<MyAssignedRequestsPage> {
  List<dynamic> _requests = [];
  bool _isLoading = true;
  String? _loadError;
  String? _completingRequestId;

  @override
  void initState() {
    super.initState();
    unawaited(_loadRequests());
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
          .eq('mentor_id', user.id)
          .order('created_at', ascending: false);

      if (!mounted) return;
      setState(() => _requests = data);
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error.toString());
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _markCompleted(dynamic request) async {
    final requestId = request['id'];
    if (requestId == null) {
      _showMessage('This request cannot be updated because it has no ID.');
      return;
    }

    final requestIdString = requestId.toString();
    setState(() => _completingRequestId = requestIdString);

    try {
      await Supabase.instance.client
          .from('support_requests')
          .update({'status': 'completed'})
          .eq('id', requestId);

      if (!mounted) return;
      _showMessage('Request marked as completed.');
      await _loadRequests();
    } catch (error) {
      if (!mounted) return;
      _showMessage('Could not complete the request: $error');
    } finally {
      if (mounted) {
        setState(() => _completingRequestId = null);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return const Color(0xFF15803D);
      case 'accepted':
        return const Color(0xFFB45309);
      default:
        return const Color(0xFF2563EB);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assigned requests'),
        actions: [
          IconButton(
            tooltip: 'Refresh requests',
            onPressed: _isLoading ? null : _loadRequests,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF8FAFC), Color(0xFFEAF2FF)],
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Your mentorship queue',
                              style: TextStyle(
                                color: Color(0xFF0F172A),
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _isLoading
                                  ? 'Loading your assigned requests...'
                                  : '${_requests.length} '
                                      '${_requests.length == 1 ? 'request' : 'requests'} '
                                      'assigned to you',
                              style: const TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (!_isLoading && _loadError == null)
                        _CountBadge(count: _requests.length),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: RefreshIndicator(
                      onRefresh: _loadRequests,
                      child: ListView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.only(bottom: 24),
                        children: [
                          if (_isLoading)
                            const _LoadingPanel()
                          else if (_loadError != null)
                            _ErrorPanel(
                              message: _loadError!,
                              onRetry: _loadRequests,
                            )
                          else if (_requests.isEmpty)
                            const _EmptyPanel()
                          else
                            ..._requests.map(
                              (request) => _AssignedRequestCard(
                                request: request,
                                statusColor: _statusColor(
                                  (request['status'] ?? 'open').toString(),
                                ),
                                isCompleting:
                                    _completingRequestId ==
                                    request['id']?.toString(),
                                onOpenChat: () {
                                  final requestId = request['id'];
                                  if (requestId == null) {
                                    _showMessage(
                                      'This request cannot be opened because it has no ID.',
                                    );
                                    return;
                                  }
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => RequestChatPage(
                                        requestId: requestId.toString(),
                                      ),
                                    ),
                                  );
                                },
                                onComplete: () => _markCompleted(request),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        '$count ${count == 1 ? 'assigned request' : 'assigned requests'}',
        style: const TextStyle(
          color: Color(0xFF334155),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _AssignedRequestCard extends StatelessWidget {
  const _AssignedRequestCard({
    required this.request,
    required this.statusColor,
    required this.isCompleting,
    required this.onOpenChat,
    required this.onComplete,
  });

  final dynamic request;
  final Color statusColor;
  final bool isCompleting;
  final VoidCallback onOpenChat;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final status = (request['status'] ?? 'open').toString();
    final isCompleted = status.toLowerCase() == 'completed';
    final title = (request['title'] ?? 'Untitled request').toString();
    final description = (request['description'] ?? '').toString();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      child: Padding(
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
                    style: const TextStyle(
                      color: Color(0xFF0F172A),
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _StatusBadge(status: status, color: statusColor),
              ],
            ),
            if (description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                description,
                style: const TextStyle(
                  color: Color(0xFF475569),
                  height: 1.55,
                ),
              ),
            ],
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: onOpenChat,
                  icon: const Icon(Icons.forum_outlined, size: 18),
                  label: const Text('Open conversation'),
                ),
                ElevatedButton.icon(
                  onPressed: isCompleted || isCompleting ? null : onComplete,
                  icon: isCompleting
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check_rounded, size: 18),
                  label: Text(isCompleted ? 'Completed' : 'Mark complete'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF15803D),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status, required this.color});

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
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _LoadingPanel extends StatelessWidget {
  const _LoadingPanel();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 80),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _ErrorPanel extends StatelessWidget {
  const _ErrorPanel({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _StatePanel(
      icon: Icons.cloud_off_outlined,
      title: 'Could not load your requests',
      message: message,
      action: ElevatedButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh_rounded),
        label: const Text('Try again'),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel();

  @override
  Widget build(BuildContext context) {
    return const _StatePanel(
      icon: Icons.inbox_outlined,
      title: 'No requests assigned yet',
      message:
          'Requests you accept will appear here. You can refresh this page to check for updates.',
    );
  }
}

class _StatePanel extends StatelessWidget {
  const _StatePanel({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 28),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        children: [
          Icon(icon, size: 42, color: const Color(0xFF64748B)),
          const SizedBox(height: 14),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF64748B),
              height: 1.5,
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: 18),
            action!,
          ],
        ],
      ),
    );
  }
}
