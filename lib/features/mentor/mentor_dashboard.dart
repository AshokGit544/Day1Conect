// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_page_shell.dart';
import '../auth/login_page.dart';
import '../notifications/notifications_page.dart';
import '../profile/profile_page.dart';
import 'my_assigned_requests_page.dart';

class MentorDashboard extends StatefulWidget {
  const MentorDashboard({super.key});

  @override
  State<MentorDashboard> createState() => _MentorDashboardState();
}

class _MentorDashboardState extends State<MentorDashboard> {
  List<dynamic> _requests = [];
  bool _isLoading = true;
  String? _loadError;
  String? _acceptingRequestId;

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
      final data = await Supabase.instance.client
          .from('support_requests')
          .select()
          .eq('status', 'open')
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

  Future<void> _acceptRequest(dynamic request) async {
    final requestId = request['id'];
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      _showMessage('Your session has expired. Please sign in again.');
      return;
    }
    if (requestId == null) {
      _showMessage('This request cannot be accepted because it has no ID.');
      return;
    }
    if (_acceptingRequestId != null) return;

    setState(() => _acceptingRequestId = requestId.toString());
    try {
      final updated = await Supabase.instance.client
          .from('support_requests')
          .update({
            'status': 'accepted',
            'mentor_id': user.id,
          })
          .eq('id', requestId)
          .eq('status', 'open')
          .select('id');

      if (!mounted) return;
      if (updated.isEmpty) {
        _showMessage('This request is no longer available.');
      } else {
        _showMessage('Request accepted. It is now in your assigned list.');
      }
      await _loadRequests();
    } catch (error) {
      if (!mounted) return;
      _showMessage('Could not accept the request: $error');
    } finally {
      if (mounted) setState(() => _acceptingRequestId = null);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _logout() async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => const LoginPage()),
        (_) => false,
      );
    } on AuthException catch (error) {
      if (mounted) _showMessage(error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      appBar: AppBar(
        title: const Text('Day1Connect'),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationsPage(),
              ),
            ),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
          IconButton(
            tooltip: 'My profile',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const ProfilePage(),
              ),
            ),
            icon: const Icon(Icons.account_circle_outlined),
          ),
          IconButton(
            tooltip: 'Sign out',
            onPressed: _logout,
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => const MyAssignedRequestsPage(),
          ),
        ),
        icon: const Icon(Icons.assignment_outlined),
        label: const Text('Assigned requests'),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppPageHeading(
            icon: Icons.volunteer_activism_outlined,
            title: 'Make your experience count.',
            subtitle:
                'Explore open requests and offer practical professional guidance.',
          ),
          const SizedBox(height: 26),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadRequests,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 88),
                children: [
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 80),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (_loadError != null)
                    AppEmptyState(
                      icon: Icons.cloud_off_outlined,
                      title: 'Open requests are unavailable',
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
                      title: 'No open requests right now',
                      message:
                          'New learner requests will appear here. Pull down to refresh.',
                    )
                  else
                    ..._requests.map(
                      (request) => _OpenRequestCard(
                        request: request,
                        isAccepting:
                            _acceptingRequestId == request['id']?.toString(),
                        onAccept: () => _acceptRequest(request),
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

class _OpenRequestCard extends StatelessWidget {
  const _OpenRequestCard({
    required this.request,
    required this.isAccepting,
    required this.onAccept,
  });

  final dynamic request;
  final bool isAccepting;
  final VoidCallback onAccept;

  @override
  Widget build(BuildContext context) {
    final title = (request['title'] ?? 'Untitled request').toString();
    final description = (request['description'] ?? '').toString();

    return AppSurface(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.chat_bubble_outline_rounded,
                color: AppColors.primary,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const Chip(label: Text('OPEN')),
            ],
          ),
          if (description.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(description),
          ],
          const SizedBox(height: 18),
          Align(
            alignment: Alignment.centerRight,
            child: ElevatedButton.icon(
              onPressed: isAccepting ? null : onAccept,
              icon: isAccepting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.handshake_outlined, size: 19),
              label: Text(isAccepting ? 'Accepting...' : 'Accept request'),
            ),
          ),
        ],
      ),
    );
  }
}
