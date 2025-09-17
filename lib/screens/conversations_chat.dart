import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:loading_indicator/loading_indicator.dart';
import 'package:logger/logger.dart';
import 'package:intl/intl.dart';

class ChatConversations extends StatefulWidget {
  final String? conversationID;

  const ChatConversations({Key? key, required this.conversationID})
      : super(key: key);

  @override
  State<ChatConversations> createState() => _ChatConversationsState();
}

class _ChatConversationsState extends State<ChatConversations> {
  final TextEditingController messageController = TextEditingController();
  final _logger = Logger();

  Future<void> sendMessage(String message) async {
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser != null && widget.conversationID != null) {
      String userID = currentUser.uid;

      await FirebaseFirestore.instance
          .collection('conversations')
          .doc(widget.conversationID)
          .collection('messages')
          .add({
        'senderID': userID,
        'message': message,
        'timestamp': Timestamp.now(),
      });

      await FirebaseFirestore.instance
          .collection('conversations')
          .doc(widget.conversationID)
          .update({
        'lastMessage': message,
        'lastMessageTimestamp': Timestamp.now(),
      });
    } else {
      _logger.e('Conversation ID is null or user is not logged in.');
    }
  }

  Stream<QuerySnapshot> getConversationMessages() {
    return FirebaseFirestore.instance
        .collection('conversations')
        .doc(widget.conversationID)
        .collection('messages')
        .orderBy('timestamp', descending: false)
        .snapshots();
  }

  String formatDateTime(DateTime dateTime) {
    DateTime currentTime = DateTime.now();
    Duration timeDiff = currentTime.difference(dateTime);

    if (timeDiff.inDays == 0) {
      return 'Today';
    } else if (timeDiff.inDays == 1) {
      return 'Yesterday';
    } else if (timeDiff.inDays < 7) {
      return '${timeDiff.inDays} days ago';
    } else {
      return DateFormat('dd MMM yyyy, hh:mm a').format(dateTime);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.conversationID == null || widget.conversationID!.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Chat with us'),
        ),
        body: const Center(
          child: Text('Error: No valid conversation ID'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat with us'),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: getConversationMessages(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(
                    child: Container(
                      color: Colors.white,
                      width: 100,
                      height: 100,
                      child: const LoadingIndicator(
                        indicatorType: Indicator.ballScale,
                        colors: [Colors.blue],
                        strokeWidth: 2,
                        pathBackgroundColor: Colors.black,
                      ),
                    ),
                  );
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text('No messages yet.'));
                }

                var messages = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    var messageData = messages[index].data() as Map<String, dynamic>;
                    String senderID = messageData['senderID'];
                    String messageText = messageData['message'];
                    DateTime messageTime = messageData['timestamp'].toDate();

                    bool isMe = senderID == FirebaseAuth.instance.currentUser?.uid;

                    return Column(
                      children: [
                        Align(
                          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                            child: Container(
                              decoration: BoxDecoration(
                                color: isMe ? Colors.blueAccent : Colors.grey[300],
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.all(12),
                              child: Text(
                                messageText,
                                style: TextStyle(
                                  color: isMe ? Colors.white : Colors.black,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                        if (index < messages.length - 1)
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              formatDateTime(messageTime),
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(25),
                border: Border.all(style: BorderStyle.solid),
                color: Colors.white,
              ),
              child: Padding(
                padding: const EdgeInsets.only(left: 18),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: messageController,
                        decoration: const InputDecoration(
                          labelText: 'Enter message...',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.send),
                      onPressed: () async {
                        if (messageController.text.trim().isNotEmpty) {
                          await sendMessage(messageController.text);
                          messageController.clear();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}