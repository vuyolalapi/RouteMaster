import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:logger/logger.dart';

Future<void> createWalletForUser(double initialBalance) async {
  User? currentUser = FirebaseAuth.instance.currentUser;
final logger = Logger();
  if (currentUser != null) {
    String userID = currentUser.uid; // Get the user ID

    // Reference to Firestore myWallets collection
    CollectionReference myWalletsCollection =
        FirebaseFirestore.instance.collection('myWallets');

    // Check if the user already has a wallet
    QuerySnapshot walletSnapshot = await myWalletsCollection
        .where('userID', isEqualTo: userID)
        .limit(1)
        .get();

    // If wallet doesn't exist, create one
    if (walletSnapshot.docs.isEmpty) {
      // Auto-generate the wallet ID using the add() method
      await myWalletsCollection.add({
        'userID': userID,        // Associate wallet with userID
        'balance': initialBalance, // Store balance as a double
      });
      logger.e('Wallet created successfully with balance $initialBalance');
    } else {
     logger.e('Wallet already exists for user.');
    }
  } else {
    logger.e('No user logged in.');
  }
}
