// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:logger/logger.dart';
// import 'package:routemaster/screens/conversations_chat.dart';

// class ChatScreen extends StatefulWidget {
//   const ChatScreen({Key? key}) : super(key: key);

//   @override
//   State<ChatScreen> createState() => _ChatScreenState();
// }

// class _ChatScreenState extends State<ChatScreen> {
//   final TextEditingController messageController = TextEditingController();
//   final _logger = Logger();

//   // Start or resume a conversation with admins when the chat icon is tapped
//   Future<void> startConversationWithAdmins(BuildContext context) async {
//     User? currentUser = FirebaseAuth.instance.currentUser;

//     if (currentUser != null) {
//       String userID = currentUser.uid;

//       try {
//         // Check if a conversation already exists
//         QuerySnapshot existingConversations = await FirebaseFirestore.instance
//             .collection('conversations')
//             .where('userID', isEqualTo: userID)
//             .limit(1)
//             .get();

//         if (existingConversations.docs.isEmpty) {
//           // Create a new conversation if none exists
//           DocumentReference conversationRef =
//               await FirebaseFirestore.instance.collection('conversations').add({
//             'userID': userID,
//             'admins': [], // Admin IDs can be added later
//             'lastMessage': 'Hello Admin!',
//             'lastMessageTimestamp': Timestamp.now(),
//           });

//           // Navigate to ChatConversations with the new conversationID
//           if (mounted) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => ChatConversations(
//                   conversationID: conversationRef.id,
//                 ),
//               ),
//             );
//           }
//         } else {
//           // If the conversation exists, navigate to it
//           String conversationID = existingConversations.docs.first.id;
//           if (mounted) {
//             Navigator.push(
//               context,
//               MaterialPageRoute(
//                 builder: (context) => ChatConversations(
//                   conversationID: conversationID,
//                 ),
//               ),
//             );
//           }
//         }
//       } catch (e) {
//         _logger.e('Error starting conversation: $e');
//       }
//     } else {
//       _logger.e('User is not logged in');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: Colors.white,
//       child: Center(
//         child: Column(
//           children: [
//             const Text('Chat with us'),
//             ElevatedButton(
//               onPressed: () {
//                 startConversationWithAdmins(context);
//               },
//               child: const Text('Have a conversation'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:routemaster/screens/conversations_chat.dart';
import 'package:animate_gradient/animate_gradient.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController messageController = TextEditingController();
  final _logger = Logger();
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // Start or resume a conversation with admins
  Future<void> startConversationWithAdmins(BuildContext context) async {
    User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      String userID = currentUser.uid;
      try {
        QuerySnapshot existingConversations = await FirebaseFirestore.instance
            .collection('conversations')
            .where('userID', isEqualTo: userID)
            .limit(1)
            .get();

        if (existingConversations.docs.isEmpty) {
          DocumentReference conversationRef =
              await FirebaseFirestore.instance.collection('conversations').add({
            'userID': userID,
            'admins': [],
            'lastMessage': 'Hello Admin!',
            'lastMessageTimestamp': Timestamp.now(),
          });
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChatConversations(
                  conversationID: conversationRef.id,
                ),
              ),
            );
          }
        } else {
          String conversationID = existingConversations.docs.first.id;
          if (mounted) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ChatConversations(
                  conversationID: conversationID,
                ),
              ),
            );
          }
        }
      } catch (e) {
        _logger.e('Error starting conversation: $e');
      }
    } else {
      _logger.e('User is not logged in');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: double.infinity,
      width: double.infinity,
      
      padding: const EdgeInsets.all(9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        
      ),
      child: AnimateGradient(
        primaryBegin: Alignment.topLeft,
        primaryEnd: Alignment.bottomLeft,
        secondaryBegin: Alignment.bottomLeft,
        secondaryEnd: Alignment.topRight,
        primaryColors: const [
          Colors.blue,
          Colors.blueAccent,
          Colors.purple,
        ],
        secondaryColors: const [
          Colors.deepPurple,
          Colors.deepPurpleAccent,
          Colors.purple,
        ],
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: Colors.white,
                child: Icon(Icons.support_agent,
                    color: Colors.blueAccent, size: 40),
              ),
              const SizedBox(height: 20),
              FadeTransition(
                opacity: _animationController,
                child: const Text(
                  'Chat with us',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                icon: const Icon(Icons.chat_bubble_outline),
                label: const Text('Start Conversation'),
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  backgroundColor: Colors.blueAccent,
                ),
                onPressed: () {
                  startConversationWithAdmins(context);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
