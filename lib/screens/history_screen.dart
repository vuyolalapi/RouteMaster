import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:routemaster/classes/transactions_area.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  Stream<QuerySnapshot> _getTransactionHistory() {
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      return const Stream.empty(); // Return empty if user is not logged in
    }

    // Access the transactions subcollection under each commuter's document
    return FirebaseFirestore.instance
        .collection('commuters') // Parent collection
        .doc(currentUser.uid) // Current user's document
        .collection('transactions') // Subcollection for transactions
        .orderBy('date', descending: true) // Order by most recent transactions
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getTransactionHistory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return  Center(child:
            //  CircularProgressIndicator(),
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
             );
          }

          if (snapshot.hasError) {
            return const Center(child: Text('Error loading transactions.'));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No transactions found.'));
          }

          try {
            var transactions = snapshot.data!.docs.map((doc) {
              return Transactions.fromMap(doc.data() as Map<String, dynamic>);
            }).toList();

            return ListView.builder(
              itemCount: transactions.length,
              itemBuilder: (context, index) {
                var transaction = transactions[index];

                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                        15.0), // Adjust the border radius as needed
                    side: const BorderSide(
                      color: Colors.blue, // Set the border color here
                      width: 2.0, // Set the border width here
                    ),
                  ),
                  elevation: 0.1,
                  shadowColor: Colors.black,
                  child: ListTile(
                    title: Text(
                        '${transaction.type} - R${transaction.amount.toStringAsFixed(2)}'),
                    subtitle: Text(
                      '${transaction.description}\nDate: ${transaction.date}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    isThreeLine: true,
                  ),
                );
              },
            );
          } catch (e) {
            return const Center(child: Text('Error mapping transactions.'));
          }
        },
      ),
    );
  }
}
