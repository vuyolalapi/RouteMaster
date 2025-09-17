import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:routemaster/classes/wallet_class.dart';
import 'package:routemaster/services/wallet_service.dart'; // Import WalletService

class UploadFundsPage extends StatefulWidget {
  const UploadFundsPage({Key? key}) : super(key: key);

  @override
  State<UploadFundsPage> createState() => _UploadFundsPageState();
}

class _UploadFundsPageState extends State<UploadFundsPage> {
  final TextEditingController _amountController = TextEditingController();
  final WalletService _walletService = WalletService();
  bool _isLoading = false;
  String? _errorMessage;
  String _username = 'Unknown user';
  
  


  @override
  void initState() {
    super.initState();
    _getUsername();
  }

  Future<void> _getUsername() async {
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null && currentUser.displayName != null) {
      setState(() {
        _username = currentUser.displayName!;
      });
    }
  }

  Future<void> _uploadFunds() async {
    double amount = double.tryParse(_amountController.text) ?? 0;

    if (amount <= 0) {
      setState(() {
        _errorMessage = 'Please enter a valid amount';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      User? currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        setState(() {
          _errorMessage = 'User not logged in.';
        });
        return;
      }

      String userID = currentUser.uid;

      Wallet? wallet = await _walletService.getWallet(userID);

      if (wallet == null) {
        await _walletService.createWalletForUser(
            userID, amount, amount); // Pass highestUpload
      } else {
        await _walletService.updateBalance(userID, amount);
        double currentBalance = wallet.balance;
        double newBalance = currentBalance + amount;
        await FirebaseFirestore.instance
            .collection('myWallets')
            .doc(wallet.id)
            .update({'balance': newBalance});
      }

      DocumentSnapshot walletDoc = await FirebaseFirestore.instance
          .collection('myWallets')
          .where('userID', isEqualTo: userID)
          .limit(1)
          .get()
          .then((value) => value.docs.first);

      if (walletDoc.exists) {
        await walletDoc.reference.update({
          'highestUpload':
              max((walletDoc['highestUpload'] ?? 0) as double, amount),
        });
      }

      await FirebaseFirestore.instance
          .collection('commuters')
          .doc(userID)
          .collection('transactions')
          .add({
        'type': 'Add Funds',
        'amount': amount,
        'date': Timestamp.now(),
        'description': 'Added R$amount to wallet',
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Successfully uploaded R$amount')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to upload funds: $e';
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
        title: const Text('Upload Funds to Wallet'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Username: $_username',
              style: const TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Enter Amount',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _isLoading ? null : _uploadFunds,
              child: _isLoading
                  ?
                  // const CircularProgressIndicator()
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
                    )
                  : const Text("Upload Funds"),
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
    );
  }
}
