import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:routemaster/screens/ticket_confirmation_screen.dart';

class BankingDetailsPage extends StatefulWidget {
  final String ticketID;
  final double price;

  final String scheduleID;
  final String fromLocation;
  final String toLocation;
  final String day;
  final String time;

  const BankingDetailsPage({
    Key? key,
    required this.ticketID,
    required this.price,
    required this.scheduleID,
    required this.fromLocation,
    required this.toLocation,
    required this.day,
    required this.time,
  }) : super(key: key);

  @override
  State<BankingDetailsPage> createState() => _BankingDetailsPageState();
}

class _BankingDetailsPageState extends State<BankingDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _expiryDateController = TextEditingController();
  final TextEditingController _cvvController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  Future<void> recordTransaction({
    required String type, // "Add Funds" or "Purchase"
    required double amount,
    required String description,
  }) async {
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      String userID = currentUser.uid;

      // Save the transaction in Firestore under the user's transaction history
      await FirebaseFirestore.instance.collection('transactions').add({
        'userID': userID, // Associate transaction with the user
        'type': type, // Transaction type: "Add Funds" or "Purchase"
        'amount': amount, // Transaction amount
        'date': DateTime.now(), // Date of transaction
        'description': description, // e.g., "Added funds" or "Bought ticket"
      });
    }
  }

  Future<void> _processPayment() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Retrieve the current user ID and username from Firebase Authentication
      String? userId = FirebaseAuth.instance.currentUser?.uid;

      if (userId == null) {
        setState(() {
          _errorMessage = 'User not logged in.';
        });
        return;
      }

      // Create a ticket in Firestore
      await FirebaseFirestore.instance.collection('tickets').add({
        'CommuterID': userId, // Store the user ID
        'ScheduleID': widget.scheduleID, // Store schedule ID
        'FromLocation': widget.fromLocation, // Store actual data
        'ToLocation': widget.toLocation, // Store actual data
        'Day': widget.day, // Store actual day
        'Time': widget.time, // Store actual time
        'Price': widget.price, // Store the price
        'PurchaseDate': Timestamp.now(),
      });

      if (!mounted) return;

      // Navigate to a confirmation page after ticket creation
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => TicketConfirmationPage(
            fromLocation: widget.fromLocation,
            toLocation: widget.toLocation,
            day: widget.day,
            time: widget.time,
            price: widget.price,
          ),
        ),
      );

      await FirebaseFirestore.instance
          .collection('commuters')
          .doc(userId)
          .collection('transactions')
          .add({
        'type': 'Purchase',
        'amount': widget.price,
        'date': Timestamp.now(),
        'description':
            'Purchased ticket from ${widget.fromLocation} to ${widget.toLocation}',
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to create ticket: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Enter Banking Details"),
      ),
      body: _isLoading
          ? Center(
              child:
                  // CircularProgressIndicator(),
                  Container(
                color: Colors.white,
                width: 100,
                height: 100,
                child: const LoadingIndicator(
                    indicatorType: Indicator.ballScale,

                    /// Required, The loading type of the widget
                    colors: [Colors.blue],

                    /// Optional, The color collections
                    strokeWidth: 2,

                    /// Optional, The stroke of the line, only applicable to widget which contains line
                    // backgroundColor: Colors.black,

                    /// Optional, Background of the widget
                    pathBackgroundColor: Colors.black

                    /// Optional, the stroke backgroundColor
                    ),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _cardNumberController,
                      decoration:
                          const InputDecoration(labelText: 'Card Number'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter your card number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _expiryDateController,
                      decoration: const InputDecoration(
                          labelText: 'Expiry Date (MM/YY)'),
                      keyboardType: TextInputType.datetime,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter expiry date';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _cvvController,
                      decoration: const InputDecoration(labelText: 'CVV'),
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter CVV';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _processPayment,
                      child: const Text("Submit Payment"),
                    ),
                    if (_errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}
