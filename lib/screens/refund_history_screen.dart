import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:loading_indicator/loading_indicator.dart';

class RefundHistoryPage extends StatefulWidget {
  const RefundHistoryPage({super.key});

  @override
  State<RefundHistoryPage> createState() => _RefundHistoryPageState();
}

class _RefundHistoryPageState extends State<RefundHistoryPage> {
  // Function to fetch the refund requests from Firestore
  Stream<QuerySnapshot> _getRefunds() {
    // Get the current logged-in user
    User? user = FirebaseAuth.instance.currentUser;

    // If the user is not logged in, return an empty stream
    if (user == null) {
      return const Stream.empty();
    }
    String commuterID = user.uid;

    // Fetch refunds where the "commuterID" field matches the logged-in user's ID
    return FirebaseFirestore.instance
        .collection('refunds')
        .where('commuterID', isEqualTo: commuterID) // Corrected field name
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 235, 233, 233),
      appBar: AppBar(
        title: const Text('Refund History'),
      ),
      body: Center(
        child: StreamBuilder<QuerySnapshot>(
          stream: _getRefunds(),
          builder: (context, snapshot) {
            // If still loading data
            if (snapshot.connectionState == ConnectionState.waiting) {
              return
              //  const CircularProgressIndicator()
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
               ;
            }

            // If there's an error
            if (snapshot.hasError) {
              return const Text('Error fetching refund history');
            }

            // If no data or empty refund history
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Text('No refund history found');
            }

            // Get the list of refund documents
            var refunds = snapshot.data!.docs;

            // Display the refund requests in a ListView
            return ListView.builder(
              itemCount: refunds.length,
              itemBuilder: (context, index) {
                var refund = refunds[index].data() as Map<String, dynamic>;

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
                      'Refund for Ticket ID: ${refund['ticketID']}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Status: ${refund['refundStatus']}'),
                        Text('Amount Refunded: R${refund['ticketPrice']}'),
                        Text('Reason: ${refund['refundReason']}'),
                        Text('Requested on: ${refund['timestamp']}'),
                      ],
                    ),
                    onTap: () {
                      // Optionally, navigate to detailed view
                      _showRefundDetailsDialog(context, refund);
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  void _showRefundDetailsDialog(
      BuildContext context, Map<String, dynamic> refund) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: Container(
            height: 200,
            color: Colors.white,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Refund for Ticket ID: ${refund['ticketID']}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text('Status: ${refund['refundStatus']}'),
                  Text('Amount Refunded: R${refund['ticketPrice']}'),
                  Text('Reason: ${refund['refundReason']}'),
                  Text('Requested on: ${refund['timestamp']}'),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }
}
