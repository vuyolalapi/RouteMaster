import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import 'package:routemaster/classes/wallet_class.dart';

class WalletService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final Logger _logger = Logger();

  // Create a new wallet for the user
  Future<void> createWalletForUser(
      String userId, double initialBalance, double highestUpload) async {
    try {
      await _db.collection('myWallets').doc(userId).set({
        'userID': userId,
        'balance': initialBalance, // Changed 'Balance' to 'balance'
        'highestUpload': highestUpload,
      });
      _logger
          .i('Wallet created for user: $userId with balance $initialBalance');
    } catch (e) {
      _logger.e("Error creating wallet: $e");
      rethrow; // Rethrow the exception
    }
  }

  Future<Wallet?> getWallet(String userId) async {
    try {
      final DocumentSnapshot walletDoc =
          await _db.collection('myWallets').doc(userId).get();
      if (walletDoc.exists) {
        return Wallet.fromMap(
            walletDoc.data() as Map<String, dynamic>, walletDoc.id);
      }
      return null;
    } catch (e) {
      _logger.e("Error fetching wallet balance: $e");
      rethrow;
    }
  }

  // Update the wallet balance
  Future<void> updateBalance(String userId, double amount) async {
    try {
      await _db.collection('myWallets').doc(userId).update({
        'balance': amount, // Update the balance directly
      });
    } catch (e) {
      _logger.e("Error updating wallet balance: $e");
      rethrow; // Rethrow the exception
    }
  }

  Future<bool> deductAmount(String userId, double amount) async {
    if (amount <= 0) {
      throw ArgumentError('Amount must be positive');
    }

    try {
      final wallet = await getWallet(userId);
      if (wallet == null || wallet.balance < amount) {
        return false; // Not enough balance or wallet not found
      }

      await updateBalance(userId, wallet.balance - amount);
      return true;
    } catch (e) {
      _logger.e('Error deducting amount: $e');
      rethrow; // Rethrow the exception
    }
  }

  // Record the transaction
  Future<void> recordTransaction({
    required String type,
    required double amount,
    required String description,
    required String userId,
  }) async {
    try {
      await FirebaseFirestore.instance
          .collection('commuters')
          .doc(userId)
          .collection('transactions')
          .add({
        'type': type,
        'amount': amount,
        'date': Timestamp.now(),
        'description': description,
      });
    } catch (e) {
      _logger.e('Error recording transaction: $e');
      rethrow; // Rethrow the exception
    }
  }
}
