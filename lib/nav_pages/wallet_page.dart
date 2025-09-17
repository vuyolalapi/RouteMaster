import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:routemaster/screens/upload_wallet_screen.dart';

class WalletPage extends StatefulWidget {
  const WalletPage({Key? key}) : super(key: key);

  @override
  State<WalletPage> createState() => _WalletPageState();
}

class _WalletPageState extends State<WalletPage> {
  double? _walletBalance;
  String? _errorMessage;
  double? _highestUpload;

  @override
  void initState() {
    super.initState();
    fetchWalletForUser();
  }

  Future<void> fetchWalletForUser() async {
    try {
      User? currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser != null) {
        String userID = currentUser.uid;
        CollectionReference myWalletsCollection =
            FirebaseFirestore.instance.collection('myWallets');

        QuerySnapshot walletSnapshot = await myWalletsCollection
            .where('userID', isEqualTo: userID)
            .limit(1)
            .get();

        if (walletSnapshot.docs.isNotEmpty) {
          DocumentSnapshot walletDoc = walletSnapshot.docs.first;
          double currentBalance = (walletDoc['balance'] as num).toDouble();
          double highestUpload = (walletDoc['highestUpload'] as num).toDouble();

          setState(() {
            _walletBalance = currentBalance;
            _highestUpload = highestUpload;
          });
        } else {
          setState(() {
            _errorMessage = 'No wallet found for this user.';
          });
        }
      } else {
        setState(() {
          _errorMessage = 'User not logged in.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to fetch wallet: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.white,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_walletBalance != null)
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.account_balance_wallet,
                            size: 50,
                            color: Colors.blueAccent,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'myWallet Balance',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[700],
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            'R$_walletBalance',
                            style: const TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                              color: Colors.blueAccent,
                            ),
                          ),
                          const SizedBox(height: 20),
                          CircularPercentIndicator(
                            radius: 60.0,
                            lineWidth: 13.0,
                            animation: true,
                            percent:
                                (_walletBalance! / _highestUpload!).clamp(0, 1),
                            center: Text(
                              "${(_walletBalance! / _highestUpload! * 100).clamp(0, 100).toStringAsFixed(1)}%",
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 20.0),
                            ),
                            circularStrokeCap: CircularStrokeCap.round,
                            progressColor: Colors.blueAccent,
                            backgroundColor: Colors.grey[200]!,
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                    builder: (context) =>
                                        const UploadFundsPage()),
                              );
                            },
                            icon: const Icon(Icons.upload),
                            label: const Text("Upload Funds"),
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 32, vertical: 12),
                              backgroundColor: Colors.blueAccent,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (_walletBalance == null && _errorMessage == null)
                  Container(
                    color: Colors.white,
                    width: 100,
                    height: 100,
                    child: const LoadingIndicator(
                      indicatorType: Indicator.ballScale,
                      colors: [Colors.blue],
                      strokeWidth: 2,
                    ),
                  ),
                if (_errorMessage != null)
                  Column(
                    children: [
                      Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => const UploadFundsPage()),
                          );
                        },
                        icon: const Icon(Icons.upload),
                        label: const Text("Upload Funds"),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 12),
                          backgroundColor: Colors.blueAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
