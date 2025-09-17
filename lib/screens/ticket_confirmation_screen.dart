import 'package:flutter/material.dart';

class TicketConfirmationPage extends StatelessWidget {
  final String fromLocation;
  final String toLocation;
  final String day;
  final String time;
  final double price;

  const TicketConfirmationPage({
    Key? key,
    required this.fromLocation,
    required this.toLocation,
    required this.day,
    required this.time,
    required this.price,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Ticket Confirmation"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              "Your Ticket has been successfully purchased!",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text("From: $fromLocation", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text("To: $toLocation", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text("Day: $day", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text("Time: $time", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text("Price Paid: R${price.toStringAsFixed(2)}", style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text("Return to Home"),
            ),
          ],
        ),
      ),
    );
  }
}
