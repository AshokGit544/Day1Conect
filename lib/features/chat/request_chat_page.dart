// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_page_shell.dart';

class RequestChatPage extends StatefulWidget {
  const RequestChatPage({
    super.key,
    required this.requestId,
  });

  final String requestId;

  @override
  State<RequestChatPage> createState() => _RequestChatPageState();
}

class _RequestChatPageState extends State<RequestChatPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  bool _isSending = false;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _loadMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMessages({bool showLoading = true}) async {
    if (showLoading) {
      setState(() {
        _isLoading = true;
        _loadError = null;
      });
    }

    try {
      final data = await Supabase.instance.client
          .from('request_messages')
          .select()
          .eq('request_id', widget.requestId)
          .order('created_at', ascending: true);

      if (!mounted) return;
      setState(() {
        _messages = List<Map<String, dynamic>>.from(data);
        _loadError = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_scrollController.hasClients) return;
        _scrollController.jumpTo(_scrollController.position.maxScrollExtent);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = error.toString());
    } finally {
      if (mounted && showLoading) setState(() => _isLoading = false);
    }
  }

  Future<void> _sendMessage() async {
    final message = _messageController.text.trim();
    if (message.isEmpty || _isSending) return;

    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) {
      _showMessage('Your session has expired. Please sign in again.');
      return;
    }
    if (widget.requestId.isEmpty) {
      _showMessage('This conversation is missing its request ID.');
      return;
    }

    setState(() => _isSending = true);
    try {
      await Supabase.instance.client.from('request_messages').insert({
        'request_id': widget.requestId,
        'sender_id': user.id,
        'message': message,
      });

      if (!mounted) return;
      _messageController.clear();
      await _loadMessages(showLoading: false);
    } on PostgrestException catch (error) {
      if (!mounted) return;
      _showMessage('Could not send your message: ${error.message}');
    } catch (error) {
      if (!mounted) return;
      _showMessage(error.toString());
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String _formatTime(dynamic rawValue) {
    if (rawValue == null) return '';
    final date = DateTime.tryParse(rawValue.toString())?.toLocal();
    if (date == null) return '';
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour < 12 ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = Supabase.instance.client.auth.currentUser?.id;

    return AppPageShell(
      maxWidth: 900,
      padding: const EdgeInsets.all(16),
      appBar: AppBar(
        title: const Text('Request conversation'),
        actions: [
          IconButton(
            tooltip: 'Refresh conversation',
            onPressed: _isLoading ? null : _loadMessages,
            icon: const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadMessages,
              child: _isLoading
                  ? ListView(
                      physics: AlwaysScrollableScrollPhysics(),
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(vertical: 120),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      ],
                    )
                  : _loadError != null
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 32),
                              child: AppEmptyState(
                                icon: Icons.cloud_off_outlined,
                                title: 'Could not load conversation',
                                message: _loadError!,
                                action: FilledButton.icon(
                                  onPressed: _loadMessages,
                                  icon: const Icon(Icons.refresh_rounded),
                                  label: const Text('Try again'),
                                ),
                              ),
                            ),
                          ],
                        )
                      : _messages.isEmpty
                          ? ListView(
                              physics: const AlwaysScrollableScrollPhysics(),
                              children: const [
                                Padding(
                                  padding: EdgeInsets.only(top: 45),
                                  child: AppEmptyState(
                                    icon: Icons.forum_outlined,
                                    title: 'Start the conversation',
                                    message:
                                        'Send a message to continue working on this request together.',
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 18,
                              ),
                              itemCount: _messages.length,
                              itemBuilder: (context, index) {
                                final message = _messages[index];
                                final isMine =
                                    message['sender_id'] == currentUserId;
                                return _MessageBubble(
                                  text: (message['message'] ?? '').toString(),
                                  time: _formatTime(message['created_at']),
                                  isMine: isMine,
                                );
                              },
                            ),
            ),
          ),
          const SizedBox(height: 12),
          AppSurface(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            borderRadius: 18,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    textCapitalization: TextCapitalization.sentences,
                    minLines: 1,
                    maxLines: 4,
                    onChanged: (_) => setState(() {}),
                    onSubmitted: (_) => _sendMessage(),
                    decoration: const InputDecoration(
                      hintText: 'Write a message...',
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      contentPadding:
                          EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Send message',
                  onPressed: _isSending ||
                          _messageController.text.trim().isEmpty
                      ? null
                      : _sendMessage,
                  icon: _isSending
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.text,
    required this.time,
    required this.isMine,
  });

  final String text;
  final String time;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final background = isMine ? AppColors.primary : AppColors.surface;
    final foreground = isMine ? Colors.white : AppColors.textPrimary;

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(18),
              topRight: const Radius.circular(18),
              bottomLeft: Radius.circular(isMine ? 18 : 5),
              bottomRight: Radius.circular(isMine ? 5 : 18),
            ),
            border: isMine ? null : Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  text,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: foreground,
                      ),
                ),
              ),
              if (time.isNotEmpty) ...[
                const SizedBox(height: 5),
                Text(
                  time,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: isMine
                            ? Colors.white.withValues(alpha: 0.75)
                            : AppColors.textMuted,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
