// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../support/support_request_page.dart';
import 'my_requests_page.dart';

class LearnerDashboard extends StatelessWidget {
  const LearnerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Day1Connect'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Welcome to Day1Connect',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'What do you need help with today?',
              style: TextStyle(
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 30),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: const [
                Chip(label: Text('IBM Maximo')),
                Chip(label: Text('SAP')),
                Chip(label: Text('Salesforce')),
                Chip(label: Text('Project Management')),
                Chip(label: Text('Data Analytics')),
              ],
            ),

            const SizedBox(height: 40),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const SupportRequestPage(),
                    ),
                  );
                },
                child: const Text(
                  'Submit Support Request',
                ),
              ),
            ),

            const SizedBox(height: 15),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          const MyRequestsPage(),
                    ),
                  );
                },
                child: const Text(
                  'My Requests',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}