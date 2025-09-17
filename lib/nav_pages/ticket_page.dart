import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:routemaster/screens/request_refund_screen.dart';

class PurchasedTicketsPage extends StatefulWidget {
  final String commuterID;
  final String username;

  const PurchasedTicketsPage({
    super.key,
    required this.commuterID,
    required this.username,
  });

  @override
  State<PurchasedTicketsPage> createState() => _PurchasedTicketsPageState();
}

class _PurchasedTicketsPageState extends State<PurchasedTicketsPage> {
  // Function to fetch the tickets from Firestore
  Stream<QuerySnapshot> _getTickets() {
    // Get the current logged-in user
    User? user = FirebaseAuth.instance.currentUser;

    // If the user is not logged in, return an empty stream
    if (user == null) {
      return const Stream.empty();
    }

    // Fetch tickets where the "CommuterID" field matches the logged-in user's UID
    return FirebaseFirestore.instance
        .collection('tickets')
        .where('CommuterID', isEqualTo: user.uid) // Corrected comparison
        .snapshots();
  }

  // Function to show ticket details in a dialog
  void _showTicketDetailsDialog(
      BuildContext context, Map<String, dynamic> ticket, String ticketID) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                backgroundColor: Colors.white,
                foregroundColor: Colors.blue,
              ),
              onPressed: () {
                // Pass the ticket ID and price to the refund request form
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RefundRequestForm(
                      ticketID: ticketID, // Correctly passing ticketID
                      ticketPrice: ticket['Price'],
                    ),
                  ),
                );
              },
              child: const Text('Request Refund'),
            ),
            const SizedBox(width: 10),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                backgroundColor: Colors.white,
                foregroundColor: Colors.blue,
              ),
              onPressed: () {
                // Handle download functionality
              },
              child: const Text('Download'),
            ),
          ],
          backgroundColor: Colors.blue,
          title: const Text(
            'Ticket:',
            style: TextStyle(color: Colors.white),
          ),
          content: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(25),
              border: Border.all(style: BorderStyle.solid),
              color: Colors.grey[100],
            ),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const Row(
                    children: [
                      Image(
                        image: AssetImage('assets/rm.png'),
                        width: 100,
                        height: 100,
                      ),
                      SizedBox(height: 5),
                      Text(
                        'RouteMaster',
                      ),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      // border: Border.all(style: BorderStyle.solid),
                      color: Colors.white,
                    ),
                    child: ListTile(
                      title: Text(
                        'From: ${ticket['FromLocation']}\nTo: ${ticket['ToLocation']}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(
                            height: 5,
                            thickness: 1,
                            indent: 1,
                            endIndent: 1,
                            color: Colors.black,
                          ),
                          Text(
                            'Day: ${ticket['Day']}',
                          ),
                          const Divider(
                            height: 5,
                            thickness: 1,
                            indent: 1,
                            endIndent: 1,
                            color: Colors.black,
                          ),
                          Text(
                            'Time: ${ticket['Time']}',
                          ),
                          const Divider(
                            height: 5,
                            thickness: 1,
                            indent: 1,
                            endIndent: 1,
                            color: Colors.black,
                          ),
                          Text(
                            'Price: R${ticket['Price'].toString()}',
                          ),
                          const Divider(
                            height: 5,
                            thickness: 1,
                            indent: 1,
                            endIndent: 1,
                            color: Colors.black,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Center(
        child: StreamBuilder<QuerySnapshot>(
          stream: _getTickets(),
          builder: (context, snapshot) {
            // If the connection is still loading
            if (snapshot.connectionState == ConnectionState.waiting) {
              return 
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
                      );
            }

            // If there's an error
            if (snapshot.hasError) {
              return const Text('Error fetching tickets');
            }

            // If no data or empty tickets
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Text('No tickets found');
            }

            // Get the list of ticket documents
            var tickets = snapshot.data!.docs;

            // Display the tickets in a ListView
            return ListView.builder(
              itemCount: tickets.length,
              itemBuilder: (context, index) {
                var ticket = tickets[index].data() as Map<String, dynamic>;
                var ticketID = tickets[index].id; // Get the ticket document ID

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
                    onTap: () =>
                        _showTicketDetailsDialog(context, ticket, ticketID),
                    title: Text(
                      '${ticket['FromLocation']} to ${ticket['ToLocation']}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(
                          height: 5,
                          thickness: 1,
                          indent: 1,
                          endIndent: 1,
                          color: Colors.black,
                        ),
                        Text('Day: ${ticket['Day']}'),
                        Text('Time: ${ticket['Time']}'),
                        Text('Price: R${ticket['Price'].toString()}'),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
