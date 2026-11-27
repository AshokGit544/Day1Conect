// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_page_shell.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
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
          .from('notifications')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false);

      if (!mounted) return;
      setState(() => _notifications = List<Map<String, dynamic>>.from(data));
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _markAsRead(Map<String, dynamic> notification) async {
    final id = notification['id'];
    if (notification['is_read'] == true || id == null) return;

    try {
      await Supabase.instance.client
          .from('notifications')
          .update({'is_read': true})
          .eq('id', id);

      if (!mounted) return;
      setState(() => notification['is_read'] = true);
    } on PostgrestException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update notification: ${error.message}'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update notification: $error')),
      );
    }
  }

  int get _unreadCount =>
      _notifications.where((item) => item['is_read'] != true).length;

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      maxWidth: 920,
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          IconButton(
            tooltip: 'Refresh notifications',
            onPressed: _isLoading ? null : _loadNotifications,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppPageHeading(
            icon: Icons.notifications_none_rounded,
            title: 'Stay in the loop',
            subtitle: _isLoading
                ? 'Loading your updates...'
                : _unreadCount == 0
                ? 'You are all caught up.'
                : '$_unreadCount unread '
                      '${_unreadCount == 1 ? 'update' : 'updates'}',
          ),
          const SizedBox(height: 22),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadNotifications,
              child: ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: _isLoading || _loadError != null
                    ? 1
                    : _notifications.isEmpty
                    ? 1
                    : _notifications.length,
                separatorBuilder: (_, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  if (_isLoading) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 80),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (_loadError != null) {
                    return AppEmptyState(
                      icon: Icons.cloud_off_outlined,
                      title: 'Could not load notifications',
                      message: _loadError!,
                      action: FilledButton.icon(
                        onPressed: _loadNotifications,
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Try again'),
                      ),
                    );
                  }
                  if (_notifications.isEmpty) {
                    return const AppEmptyState(
                      icon: Icons.notifications_none_rounded,
                      title: 'Nothing new',
                      message: 'Updates about your requests and conversations will show up here.',
                    );
                  }

                  final notification = _notifications[index];
                  final isRead = notification['is_read'] == true;
                  return AppSurface(
                    padding: const EdgeInsets.all(18),
                    child: InkWell(
                      onTap: isRead ? null : () => _markAsRead(notification),
                      borderRadius: BorderRadius.circular(14),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: isRead
                                  ? AppColors.background
                                  : AppColors.primary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(
                              isRead
                                  ? Icons.notifications_none_rounded
                                  : Icons.notifications_active_outlined,
                              color: isRead
                                  ? AppColors.textMuted
                                  : AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        (notification['title'] ?? 'Update')
                                            .toString(),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: isRead
                                                  ? FontWeight.w600
                                                  : FontWeight.w700,
                                            ),
                                      ),
                                    ),
                                    if (!isRead)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        decoration: const BoxDecoration(
                                          color: AppColors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  (notification['message'] ?? '').toString(),
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
