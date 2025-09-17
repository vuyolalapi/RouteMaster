import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class RefundRequestForm extends StatefulWidget {
  final String ticketID;
  final double ticketPrice;

  const RefundRequestForm(
      {super.key, required this.ticketID, required this.ticketPrice});

  @override
  State<RefundRequestForm> createState() => _RefundRequestFormState();
}

class _RefundRequestFormState extends State<RefundRequestForm> {
  final _formKey = GlobalKey<FormState>();
  String _refundReason = '';
  String _refundMethod = 'myWallet'; // Default refund method is 'myWallet'
  String? _bankAccountNumber;
  String? _bankName;
  String? _accountHolderName;
  bool _isBankMethod = false; // To toggle between wallet and bank method

  Future<void> _submitRefundRequest() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      try {
        // Create a new refund document in the refunds collection
        await FirebaseFirestore.instance.collection('refunds').add({
          'ticketID': widget.ticketID,
          'ticketPrice': widget.ticketPrice,
          'commuterID': FirebaseAuth.instance.currentUser!.uid,
          'refundMethod': _refundMethod,
          'refundReason': _refundReason,
          'refundStatus': 'Pending', // Initial status
          'timestamp': FieldValue.serverTimestamp(),
          if (_isBankMethod)
            'bankDetails': {
              'bankAccountNumber': _bankAccountNumber,
              'bankName': _bankName,
              'accountHolderName': _accountHolderName,
            }
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Refund request submitted!'),
          ));
          Navigator.pop(context);
        }
        // Show success message and pop the screen
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error submitting refund request: $e'),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Request Refund')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const Text('Refund'),
                const SizedBox(
                  height: 30,
                ),
                TextFormField(
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30.0),
                    ),
                    // labelText: 'Reason for refund',
                    label: const Text('Enter reason for refund'),
                  ),
                  maxLines: 3,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter a reason for the refund';
                    }
                    return null;
                  },
                  onSaved: (value) {
                    _refundReason = value!;
                  },
                ),
                const SizedBox(
                  height: 10,
                ),
                DropdownButtonFormField<String>(
                  value: _refundMethod,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(30.0),
                    ),
                    labelText: 'Refund Method',
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: 'myWallet',
                      child: Text('Refund to MyWallet'),
                    ),
                    DropdownMenuItem(
                      value: 'bankCard',
                      child: Text('Refund to Bank Card'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _refundMethod = value!;
                      _isBankMethod = value == 'bankCard';
                    });
                  },
                ),
                const SizedBox(
                  height: 20,
                ),
                if (_isBankMethod) ...[
                  const Text("Bank Account Details"),
                  const SizedBox(
                    height: 10,
                  ),
                  TextFormField(
                    decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30.0),
                        ),
                        labelText: 'Bank Name'),
                    validator: (value) {
                      if (_isBankMethod && (value == null || value.isEmpty)) {
                        return 'Please enter a valid bank name';
                      }
                      return null;
                    },
                    onSaved: (value) {
                      _bankName = value;
                    },
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  TextFormField(
                    decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30.0),
                        ),
                        labelText: 'Account Holder Name '),
                    validator: (value) {
                      if (_isBankMethod && (value == null || value.isEmpty)) {
                        return 'Please enter account holder name';
                      }
                      return null;
                    },
                    onSaved: (value) {
                      _accountHolderName = value;
                    },
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  TextFormField(
                    decoration: InputDecoration(
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30.0),
                        ),
                        labelText: 'Bank Account Number'),
                    validator: (value) {
                      if (_isBankMethod && (value == null || value.isEmpty)) {
                        return 'Please enter a valid bank account number';
                      }
                      return null;
                    },
                    onSaved: (value) {
                      _bankAccountNumber = value;
                    },
                  ),
                ],
                const SizedBox(height: 20),
                ElevatedButton(
                  onPressed: _submitRefundRequest,
                  child: const Text('Submit Refund Request'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
