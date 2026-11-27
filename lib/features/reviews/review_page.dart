// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_page_shell.dart';

class ReviewPage extends StatefulWidget {
  const ReviewPage({
    super.key,
    required this.requestId,
    required this.mentorId,
  });

  final String requestId;
  final String mentorId;

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  final _commentController = TextEditingController();
  int _rating = 0;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a rating before submitting.')),
      );
      return;
    }
    if (widget.requestId.isEmpty || widget.mentorId.isEmpty || _isSubmitting) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This review is missing its request or mentor.'),
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final user = Supabase.instance.client.auth.currentUser;
      if (user == null) {
        throw StateError('Your session has expired. Please sign in again.');
      }

      await Supabase.instance.client.from('reviews').insert({
        'request_id': widget.requestId,
        'reviewer_id': user.id,
        'mentor_id': widget.mentorId,
        'rating': _rating,
        'comment': _commentController.text.trim(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thank you for sharing your feedback.')),
      );
      Navigator.of(context).pop();
    } on PostgrestException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not submit your review: ${error.message}'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  String get _ratingLabel {
    switch (_rating) {
      case 1:
        return 'Needs improvement';
      case 2:
        return 'Below expectations';
      case 3:
        return 'A helpful experience';
      case 4:
        return 'A very good experience';
      case 5:
        return 'An excellent experience';
      default:
        return 'Select a rating';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPageShell(
      maxWidth: 720,
      appBar: AppBar(title: const Text('Review your mentor')),
      body: ListView(
        children: [
          const AppPageHeading(
            icon: Icons.rate_review_outlined,
            title: 'Share your experience',
            subtitle: 'Your thoughtful feedback helps mentors keep improving.',
          ),
          const SizedBox(height: 24),
          AppSurface(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'How was your conversation?',
                  style: Theme.of(context).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final value = index + 1;
                    return IconButton(
                      tooltip: '$value star${value == 1 ? '' : 's'}',
                      onPressed: _isSubmitting
                          ? null
                          : () => setState(() => _rating = value),
                      iconSize: 38,
                      color: value <= _rating
                          ? const Color(0xFFF59E0B)
                          : AppColors.border,
                      icon: Icon(
                        value <= _rating
                            ? Icons.star_rounded
                            : Icons.star_outline_rounded,
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 4),
                Text(
                  _ratingLabel,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _commentController,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 4,
                  maxLines: 7,
                  maxLength: 1000,
                  decoration: const InputDecoration(
                    alignLabelWithHint: true,
                    labelText: 'Additional comments (optional)',
                    hintText: 'What was especially helpful?',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 52,
                  child: ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : _submitReview,
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Icon(Icons.send_rounded, size: 18),
                    label: Text(
                      _isSubmitting ? 'Submitting...' : 'Submit review',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
