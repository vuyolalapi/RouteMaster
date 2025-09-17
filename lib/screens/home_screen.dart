// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:loading_indicator/loading_indicator.dart';
// import 'package:routemaster/nav_pages/schedule_page.dart';
// import 'package:routemaster/nav_pages/ticket_page.dart';
// import 'package:routemaster/nav_pages/wallet_page.dart';
// import 'package:routemaster/nav_pages/chats_page.dart';
// import 'package:routemaster/screens/feedback_screen.dart';
// import 'package:routemaster/screens/history_screen.dart';
// import 'package:routemaster/screens/refund_history_screen.dart';
// import 'package:routemaster/screens/selection_screen.dart';
// import 'package:routemaster/services/schedule_service.dart';
// import 'package:logger/logger.dart';
// import 'package:curved_navigation_bar/curved_navigation_bar.dart';

// class HomeScreenNavBar extends StatefulWidget {
//   const HomeScreenNavBar({super.key});

//   @override
//   State<HomeScreenNavBar> createState() => _HomeScreenNavBarState();
// }

// class _HomeScreenNavBarState extends State<HomeScreenNavBar> {
//   final ScheduleService _scheduleService = ScheduleService();
//   final _logger = Logger();
//   final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
//   int pageIndex = 0;
//   bool _isLoading = false;
//   String? _errorMessage;
//   User? currentUserDetails = FirebaseAuth.instance.currentUser;
//   // final String userId;

//   final List<Widget> pages = [
//     const SchedulePage(),
//     const WalletPage(),
//     const PurchasedTicketsPage(
//       commuterID: '',
//       username: '',
//     ),
//     const ChatScreen(),
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _fetchData(); // Call to fetch data initially
//   }

//   Future<void> _fetchData() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     try {
//       // Perform the necessary service calls
//       await _scheduleService.getAreas();
//       await _scheduleService.getDays();
//     } catch (e) {
//       _logger.e('Error fetching data: $e');
//       setState(() {
//         _errorMessage = 'Error fetching data: $e';
//       });
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _refreshData() async {
//     await _fetchData();
//   }

//   Future<Map<String, dynamic>?> _getCommuterDetails() async {
//     User? currentUser = FirebaseAuth.instance.currentUser;
//     String userId = currentUser!.uid;
//     DocumentSnapshot doc = await FirebaseFirestore.instance
//         .collection('commuters')
//         .doc(userId)
//         .get();

//     // Check if the document exists and return the data, otherwise return null
//     return doc.exists ? doc.data() as Map<String, dynamic> : null;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//         key: _scaffoldKey,
//         backgroundColor: Colors.white,
//         appBar: AppBar(
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20),
//           ),
//           title: const Text('RouteMaster'),
//           actions: [
//             IconButton(
//               onPressed: _refreshData,
//               icon: const Icon(Icons.refresh),
//               tooltip: 'Refresh Data',
//             ),
//             IconButton(
//               onPressed: () {
//                 _scaffoldKey.currentState?.openEndDrawer();
//               },
//               icon: const Icon(Icons.account_circle_rounded),
//             ),
//           ],
//         ),
//         drawer: Drawer(
//           child: Padding(
//             padding: const EdgeInsets.all(10),
//             child: SingleChildScrollView(
//               scrollDirection: Axis.vertical,
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   const Image(
//                     image: AssetImage('assets/logo.png'),
//                   ),
//                   const Divider(
//                     height: 5,
//                     thickness: 1,
//                     indent: 15,
//                     endIndent: 15,
//                     color: Colors.black,
//                   ),
//                   const Center(
//                       child: Text('Streamline bus rides at your fingertips.')),
//                   const Divider(
//                     height: 5,
//                     thickness: 1,
//                     indent: 15,
//                     endIndent: 15,
//                     color: Colors.black,
//                   ),
//                   // Center(
//                   //   child: Text(
//                   //       '${currentUserDetails?.displayName ?? 'User ||'} ${currentUserDetails?.email}'),
//                   // ),
//               Center(
//                 child: SingleChildScrollView(
//                   scrollDirection: Axis.horizontal,
//                       child: FutureBuilder<Map<String, dynamic>?>(
//                         future: _getCommuterDetails(),
//                         builder: (context, snapshot) {
//                           if (snapshot.connectionState == ConnectionState.waiting) {
//                             return const CircularProgressIndicator(); // Display loading spinner while waiting
//                           } else if (snapshot.hasError) {
//                             return const Text('Error fetching commuter data');
//                           } else if (!snapshot.hasData || snapshot.data == null) {
//                             return const Text('Commuter not found');
//                           }
                    
//                           // Extract commuter details
//                           final commuter = snapshot.data!;
//                           String name = commuter['username'] ?? 'Username Unknown';
//                           // String contactNr = commuter['contactNr'] ?? 'Contact Unknown';
//                           String email = commuter['email'] ?? 'Email Unknown';
                    
//                           return Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text('$name || $email'),
//                             ],
//                           );
//                         },
//                       ),
//                     ),
//               ),
//                   const Divider(
//                     height: 5,
//                     thickness: 1,
//                     indent: 15,
//                     endIndent: 15,
//                     color: Colors.black,
//                   ),
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                     ),
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => const TransactionHistoryPage(),
//                         ),
//                       );
//                     },
//                     child: const Text('History'),
//                   ),
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                     ),
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => const RefundHistoryPage(),
//                         ),
//                       );
//                     },
//                     child: const Text('Refunds'),
//                   ),
//                   const Divider(
//                     height: 5,
//                     thickness: 1,
//                     indent: 15,
//                     endIndent: 15,
//                     color: Colors.black,
//                   ),
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                     ),
//                     onPressed: () {
//                       Navigator.push(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => const FeedbackForm(),
//                         ),
//                       );
//                     },
//                     child: const Text('Feedback'),
//                   ),
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                     ),
//                     onPressed: () {
//                       setState(() {
//                         pageIndex = 3;
//                       });
//                       Navigator.pop(context);
//                     },
//                     child: const Text('Chat with Us'),
//                   ),
//                   const Divider(
//                     height: 5,
//                     thickness: 1,
//                     indent: 15,
//                     endIndent: 15,
//                     color: Colors.black,
//                   ),
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                     ),
//                     onPressed: () {},
//                     child: const Text('Delete Account'),
//                   ),
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                     ),
//                     onPressed: () {},
//                     child: const Text('Log Out'),
//                   ),
//                   const Divider(
//                     height: 5,
//                     thickness: 1,
//                     indent: 15,
//                     endIndent: 15,
//                     color: Colors.black,
//                   ),
//                   ElevatedButton(
//                     style: ElevatedButton.styleFrom(
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(20),
//                       ),
//                     ),
//                     onPressed: () {
//                       Navigator.pop(context);
//                     },
//                     child: const Text('Back'),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//         endDrawer: Drawer(
//           child: Center(
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 const Image(
//                   image: AssetImage('assets/logo.png'),
//                 ),
//                 const Divider(
//                   height: 5,
//                   thickness: 1,
//                   indent: 15,
//                   endIndent: 15,
//                   color: Colors.black,
//                 ),
//                 const Text('Streamline bus rides at your fingertips.'),
//                 const Divider(
//                   height: 5,
//                   thickness: 1,
//                   indent: 15,
//                   endIndent: 15,
//                   color: Colors.black,
//                 ),
//                 FutureBuilder<Map<String, dynamic>?>(
//                   future: _getCommuterDetails(),
//                   builder: (context, snapshot) {
//                     if (snapshot.connectionState == ConnectionState.waiting) {
//                       return const CircularProgressIndicator(); // Display loading spinner while waiting
//                     } else if (snapshot.hasError) {
//                       return const Text('Error fetching commuter data');
//                     } else if (!snapshot.hasData || snapshot.data == null) {
//                       return const Text('Commuter not found');
//                     }

//                     // Extract commuter details
//                     final commuter = snapshot.data!;
//                     String name = commuter['username'] ?? 'Username Unknown';
//                     String contactNr =
//                         commuter['contactNr'] ?? 'Contact Unknown';
//                     String email = commuter['email'] ?? 'Email Unknown';

//                     return Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const Text('Name:'),
//                         Container(
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(25),
//                             border: Border.all(style: BorderStyle.solid),
//                             color: Colors.white,
//                           ),
//                           child: Padding(
//                             padding: const EdgeInsets.all(8.0),
//                             child: Text(name),
//                           ),
//                         ),
//                         const Text('Contact Number:'),
//                         Container(
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(25),
//                             border: Border.all(style: BorderStyle.solid),
//                             color: Colors.white,
//                           ),
//                           child: Padding(
//                             padding: const EdgeInsets.all(8.0),
//                             child: Text(contactNr),
//                           ),
//                         ),
//                         const Text('Email:'),
//                         Container(
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(25),
//                             border: Border.all(style: BorderStyle.solid),
//                             color: Colors.white,
//                           ),
//                           child: Padding(
//                             padding: const EdgeInsets.all(8.0),
//                             child: Text(email),
//                           ),
//                         ),
//                       ],
//                     );
//                   },
//                 ),
//                 const Divider(
//                   height: 5,
//                   thickness: 1,
//                   indent: 15,
//                   endIndent: 15,
//                   color: Colors.black,
//                 ),
//                 ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                   ),
//                   onPressed: () {},
//                   child: const Text('Update Profile'),
//                 ),
//                 ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                   ),
//                   onPressed: () async {
//                     await FirebaseAuth.instance.signOut();
//                     if (mounted) {
//                       Navigator.pushReplacement(
//                         context,
//                         MaterialPageRoute(
//                           builder: (context) => const SelectionScreen(),
//                         ),
//                       );
//                     }
//                   },
//                   child: const Text("Log Out"),
//                 ),
//                 const Divider(
//                   height: 5,
//                   thickness: 1,
//                   indent: 15,
//                   endIndent: 15,
//                   color: Colors.black,
//                 ),
//                 ElevatedButton(
//                   onPressed: () {
//                     Navigator.pop(context);
//                   },
//                   child: const Text('Back'),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         bottomNavigationBar: CurvedNavigationBar(
//           backgroundColor: Colors.white,
//           color: Colors.blue,
//           index: pageIndex,
//           onTap: (index) {
//             _refreshData();
//             setState(() {
//               pageIndex = index;
//             });
//           },
//           items: const [
//             Icon(Icons.home_rounded, color: Colors.white),
//             Icon(Icons.wallet_rounded, color: Colors.white),
//             Icon(Icons.airplane_ticket_rounded, color: Colors.white),
//             Icon(Icons.chat_rounded, color: Colors.white),
//           ],
//         ),
//         body: _isLoading
//             ? Center(
//                 child:
//                     // CircularProgressIndicator(),
//                     Container(
//                   color: Colors.white,
//                   width: 100,
//                   height: 100,
//                   child: const LoadingIndicator(
//                       indicatorType: Indicator.ballScale,

//                       /// Required, The loading type of the widget
//                       colors: [Colors.blue],

//                       /// Optional, The color collections
//                       strokeWidth: 2,

//                       /// Optional, The stroke of the line, only applicable to widget which contains line
//                       // backgroundColor: Colors.black,

//                       /// Optional, Background of the widget
//                       pathBackgroundColor: Colors.black

//                       /// Optional, the stroke backgroundColor
//                       ),
//                 ),
//               ) // Show loading indicator
//             : _errorMessage != null
//                 ? Center(child: Text(_errorMessage!)) // Show error message
//                 : pages[pageIndex]);
//   }
// }
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:routemaster/nav_pages/schedule_page.dart';
import 'package:routemaster/nav_pages/ticket_page.dart';
import 'package:routemaster/nav_pages/wallet_page.dart';
import 'package:routemaster/nav_pages/chats_page.dart';
import 'package:routemaster/screens/feedback_screen.dart';
import 'package:routemaster/screens/history_screen.dart';
import 'package:routemaster/screens/refund_history_screen.dart';
import 'package:routemaster/screens/selection_screen.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';

class HomeScreenNavBar extends StatefulWidget {
  const HomeScreenNavBar({super.key});

  @override
  State<HomeScreenNavBar> createState() => _HomeScreenNavBarState();
}

class _HomeScreenNavBarState extends State<HomeScreenNavBar> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int pageIndex = 0;
  final bool _isLoading = false;
  String? _errorMessage;
  User? currentUserDetails = FirebaseAuth.instance.currentUser;

  final List<Widget> pages = [
    const SchedulePage(),
    const WalletPage(),
    const PurchasedTicketsPage(commuterID: '', username: ''),
    const ChatScreen(),
  ];

  @override
  void initState() {
    super.initState();
  }

  Future<Map<String, dynamic>?> _getCommuterDetails() async {
    User? currentUser = FirebaseAuth.instance.currentUser;
    String userId = currentUser!.uid;
    DocumentSnapshot doc = await FirebaseFirestore.instance
        .collection('commuters')
        .doc(userId)
        .get();
    return doc.exists ? doc.data() as Map<String, dynamic> : null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      appBar: AppBar(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text('RouteMaster'),
        actions: [
          IconButton(
            onPressed: () {
              _scaffoldKey.currentState?.openEndDrawer();
            },
            icon: const Icon(Icons.account_circle_rounded),
          ),
        ],
      ),
      drawer: Drawer(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              const Image(image: AssetImage('assets/logo.png')),
              const Divider(height: 5, thickness: 1, indent: 15, endIndent: 15),
              const Center(child: Text('Streamline bus rides at your fingertips.')),
              FutureBuilder<Map<String, dynamic>?>(
                future: _getCommuterDetails(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    return const Text('Error fetching commuter data');
                  } else if (!snapshot.hasData || snapshot.data == null) {
                    return const Text('Commuter not found');
                  }
                  final commuter = snapshot.data!;
                  String name = commuter['username'] ?? 'Username Unknown';
                  String email = commuter['email'] ?? 'Email Unknown';

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('$name || $email'),
                    ],
                  );
                },
              ),
              const Divider(height: 5, thickness: 1, indent: 15, endIndent: 15),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const TransactionHistoryPage()));
                },
                child: const Text('History'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const RefundHistoryPage()));
                },
                child: const Text('Refunds'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const FeedbackForm()));
                },
                child: const Text('Feedback'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  setState(() {
                    pageIndex = 3;
                  });
                  Navigator.pop(context);
                },
                child: const Text('Chat with Us'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  if (mounted) {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const SelectionScreen()));
                  }
                },
                child: const Text("Log Out"),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Back'),
              ),
            ],
          ),
        ),
      ),
      endDrawer: Drawer(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              const Image(image: AssetImage('assets/logo.png')),
              FutureBuilder<Map<String, dynamic>?>(
                future: _getCommuterDetails(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const CircularProgressIndicator();
                  } else if (snapshot.hasError) {
                    return const Text('Error fetching commuter data');
                  } else if (!snapshot.hasData || snapshot.data == null) {
                    return const Text('Commuter not found');
                  }

                  final commuter = snapshot.data!;
                  String name = commuter['username'] ?? 'Username Unknown';
                  String contactNr = commuter['contactNr'] ?? 'Contact Unknown';
                  String email = commuter['email'] ?? 'Email Unknown';

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Name: $name'),
                      Text('Contact Number: $contactNr'),
                      Text('Email: $email'),
                    ],
                  );
                },
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () async {
                  await FirebaseAuth.instance.signOut();
                  if (mounted) {
                    Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const SelectionScreen()));
                  }
                },
                child: const Text("Log Out"),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Back'),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: CurvedNavigationBar(
        backgroundColor: Colors.white,
        color: Colors.blue,
        index: pageIndex,
        onTap: (index) {
          setState(() {
            pageIndex = index;
          });
        },
        items: const [
          Icon(Icons.home_rounded, color: Colors.white),
          Icon(Icons.wallet_rounded, color: Colors.white),
          Icon(Icons.airplane_ticket_rounded, color: Colors.white),
          Icon(Icons.chat_rounded, color: Colors.white),
        ],
      ),
      body: _isLoading
          ? Center(
              child: Container(
                color: Colors.white,
                width: 100,
                height: 100,
                child: const LoadingIndicator(
                  indicatorType: Indicator.ballScale,
                  colors: [Colors.blue],
                  strokeWidth: 2,
                ),
              ),
            )
          : _errorMessage != null
              ? Center(child: Text(_errorMessage!))
              : pages[pageIndex],
    );
  }
}
