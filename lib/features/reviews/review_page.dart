// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ReviewPage extends StatefulWidget {
  final String requestId;
  final String mentorId;

  const ReviewPage({
    super.key,
    required this.requestId,
    required this.mentorId,
  });

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  int rating = 5;
  final commentController = TextEditingController();

  Future<void> submitReview() async {
    try {
      final user = Supabase.instance.client.auth.currentUser;

      await Supabase.instance.client.from('reviews').insert({
        'request_id': widget.requestId,
        'reviewer_id': user!.id,
        'mentor_id': widget.mentorId,
        'rating': rating,
        'comment': commentController.text.trim(),
      });

      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Review submitted'),
        ),
      );

      // ignore: use_build_context_synchronously
      Navigator.pop(context);
    } catch (e) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  Widget buildStar(int value) {
    return IconButton(
      onPressed: () {
        setState(() {
          rating = value;
        });
      },
      icon: Icon(
        Icons.star,
        color: value <= rating
            ? Colors.amber
            : Colors.grey,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rate Mentor'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text(
              'Rate your mentor',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                buildStar(1),
                buildStar(2),
                buildStar(3),
                buildStar(4),
                buildStar(5),
              ],
            ),

            const SizedBox(height: 20),

            TextField(
              controller: commentController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Comments',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: submitReview,
                child: const Text(
                  'Submit Review',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}