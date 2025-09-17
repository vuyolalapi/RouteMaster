import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:routemaster/classes/wallet_class.dart';
import 'package:routemaster/screens/ticket_confirmation_screen.dart';
import 'package:routemaster/services/wallet_service.dart';
import 'package:routemaster/screens/banking_details_screen.dart';

class BuyTicketPage extends StatefulWidget {
  
  final String scheduleID;
  final String fromLocation;
  final String toLocation;
  final String day;
  final String time;
  final double price;

  const BuyTicketPage({
    Key? key,
    
    required this.scheduleID,
    required this.fromLocation,
    required this.toLocation,
    required this.day,
    required this.time,
    required this.price,
  }) : super(key: key);

  @override
  State<BuyTicketPage> createState() => _BuyTicketPageState();
}

class _BuyTicketPageState extends State<BuyTicketPage> {
  final WalletService _walletService = WalletService();
  bool _isLoading = false;
  String? _errorMessage;
  double _walletBalance = 0.0;

  @override
  void initState() {
    super.initState();
    _getWalletBalance();
  }
  Future<void> _getWalletBalance() async {
  try {
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null) {
      String userID = currentUser.uid;

      // Reference to Firestore myWallets collection
      CollectionReference myWalletsCollection =
          FirebaseFirestore.instance.collection('myWallets');

      // Get the user's wallet by userID
      QuerySnapshot walletSnapshot = await myWalletsCollection
          .where('userID', isEqualTo: userID)
          .limit(1)
          .get();

      // Check if the wallet exists
      if (walletSnapshot.docs.isNotEmpty) {
        DocumentSnapshot walletDoc = walletSnapshot.docs.first;

        // Assuming 'balance' is a field in the Firestore document
        double currentBalance = (walletDoc['balance'] as num).toDouble();

        setState(() {
          _walletBalance = currentBalance; // Update the UI with the balance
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
//   Future<void> _confirmPurchase() async {
//   setState(() {
//     _isLoading = true;
//     _errorMessage = null;
//   });

//   User? currentUser = FirebaseAuth.instance.currentUser;

//   if (currentUser == null) {
//     setState(() {
//       _errorMessage = 'User not logged in.';
//       _isLoading = false;
//     });
//     return;
//   }

//   String userID = currentUser.uid;

//   // // Fetch latest wallet balance
//   // double walletBalance = await _walletService.getWallet(userID);
//   Wallet? wallet = await _walletService.getWallet(userID);
// double walletBalance = wallet?.balance ?? 0;

//   if (walletBalance < widget.price) {
//     setState(() {
//       _errorMessage = 'Insufficient balance.';
//       _isLoading = false;
//     });
//     return;
//   }

//   try {
//     bool success = await _walletService.deductAmount(userID, widget.price);

//     if (success) {
//       // Record transaction and navigate to confirmation page
//       await _recordTransaction(userID);
//       _navigateToConfirmationPage();
//     } else {
//       setState(() {
//         _errorMessage = 'Deduction failed.';
//         _isLoading = false;
//       });
//     }
//   } catch (e) {
//     setState(() {
//       _errorMessage = 'Error: $e';
//       _isLoading = false;
//     });
//   }
// }

Future<void> _confirmPurchase() async {
  setState(() {
    _isLoading = true;
    _errorMessage = null;
  });

  User? currentUser = FirebaseAuth.instance.currentUser;

  if (currentUser == null) {
    setState(() {
      _errorMessage = 'User not logged in.';
      _isLoading = false;
    });
    return;
  }

  String userID = currentUser.uid;

  // Fetch latest wallet balance
  //  double walletBalance = await _walletService.getWallet(userID);
  Wallet? wallet = await _walletService.getWallet(userID);
  double walletBalance = wallet?.balance ?? 0;

  if (walletBalance < widget.price) {
    setState(() {
      _errorMessage = 'Insufficient balance.';
      _isLoading = false;
    });
    return;
  }

  try {
    bool success = await _walletService.deductAmount(userID, widget.price);

    if (success) {
      // Record transaction, generate ticket, and navigate to confirmation page
      await _recordTransaction(userID);
      await _generateTicket(userID); // New ticket generation step
      _navigateToConfirmationPage();
    } else {
      setState(() {
        _errorMessage = 'Deduction failed.';
        _isLoading = false;
      });
    }
  } catch (e) {
    setState(() {
      _errorMessage = 'Error: $e';
      _isLoading = false;
    });
  }
}

Future<void> _generateTicket(String userId) async {
  await FirebaseFirestore.instance
      .collection('tickets')
      .add({
        'CommuterID': userId,
        'ScheduleID': widget.scheduleID,
        'FromLocation': widget.fromLocation,
        'ToLocation': widget.toLocation,
        'Day': widget.day,
        'Time': widget.time,
        'Price': widget.price,
        'PurchaseDate': Timestamp.now(),
      });
}


Future<void> _recordTransaction(String userID) async {
  await FirebaseFirestore.instance
      .collection('commuters')
      .doc(userID)
      .collection('transactions')
      .add({
    'type': 'Purchase',
    'amount': widget.price,
    'date': Timestamp.now(),
    'description':
        'Purchased ticket from ${widget.fromLocation} to ${widget.toLocation}',
  });
}

Future<void> _navigateToConfirmationPage() async {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => TicketConfirmationPage(
        price: widget.price,
        fromLocation: widget.fromLocation,
        toLocation: widget.toLocation,
        day: widget.day,
        time: widget.time,
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Buy Ticket"),
      ),
      body: _isLoading
          ?  Center(child: 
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "From: ${widget.fromLocation}",
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "To: ${widget.toLocation}",
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Day: ${widget.day}",
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Time: ${widget.time}",
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Price: R${widget.price.toStringAsFixed(2)}",
                    style: const TextStyle(fontSize: 18),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Wallet Balance: R${_walletBalance.toStringAsFixed(2)}",
                    style: const TextStyle(fontSize: 18, color: Colors.green),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _confirmPurchase,
                    child: const Text("Pay with myWallet"),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => BankingDetailsPage(
                            ticketID: '', // Pass relevant ticket ID
                            price: widget.price,
                            
                            scheduleID: widget.scheduleID,
                            fromLocation: widget.fromLocation,
                            toLocation: widget.toLocation,
                            day: widget.day,
                            time: widget.time,
                          ),
                        ),
                      );
                    },
                    child: const Text("Pay with Bank Card"),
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
