import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class FeedbackForm extends StatefulWidget {
  const FeedbackForm({super.key});

  @override
  State<FeedbackForm> createState() => _FeedbackFormState();
}

class _FeedbackFormState extends State<FeedbackForm> {
  final _feedbackController = TextEditingController();
  int _selectedRating = 5; // Default rating
  String? _errorMessage;

  @override
  void dispose() {
    _feedbackController.dispose();
    super.dispose();
  }

  Future<void> _submitFeedback() async {
    // Get the current logged-in user
    User? user = FirebaseAuth.instance.currentUser;

    // If user is not logged in, show an error
    if (user == null) {
      setState(() {
        _errorMessage = 'Please log in to submit feedback.';
      });
      return;
    }

    String feedbackText = _feedbackController.text.trim();

    // Validate the feedback form
    if (feedbackText.isEmpty) {
      setState(() {
        _errorMessage = 'Feedback cannot be empty.';
      });
      return;
    }

    try {
      // Add feedback to Firestore under "feedbacks" collection
      await FirebaseFirestore.instance.collection('feedbacks').add({
        'userID': user.uid,
        'feedback': feedbackText,
        'rating': _selectedRating, // Add rating
        'submittedAt': Timestamp.now(),
      });

      // Clear the feedback form and reset rating
      _feedbackController.clear();
      setState(() {
        _selectedRating = 5; // Reset rating to default
        _errorMessage = null;
      });
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Feedback submitted successfully!')),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to submit feedback: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Submit Feedback'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Rating Dropdown
            Row(
              children: [
                const Text('Rating: ', style: TextStyle(fontSize: 18)),
                DropdownButton<int>(
                  value: _selectedRating,
                  items: List.generate(5, (index) {
                    return DropdownMenuItem<int>(
                      value: index + 1,
                      child: Text((index + 1).toString()),
                    );
                  }),
                  onChanged: (newRating) {
                    setState(() {
                      _selectedRating = newRating!;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Feedback Text Field
            TextField(
              controller: _feedbackController,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'Your Feedback',
                hintText: 'Enter your feedback here...',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            // Submit Button
            ElevatedButton(
              onPressed: _submitFeedback,
              child: const Text('Submit Feedback'),
            ),
            if (_errorMessage != null) ...[
              const SizedBox(height: 10),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
