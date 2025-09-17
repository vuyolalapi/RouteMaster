import 'package:cloud_firestore/cloud_firestore.dart';

class WalletService{
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  //Add funds to wallet
  Future<void> addFunds(String commuterId, double amount){
    return _db.collection('wallets').doc(commuterId).update({'balance': FieldValue.increment(amount),});
  }

  //Withdraw funds from wallet
  Future<void> withdrawFunds(String commuterId, double amount){
    return _db.collection('wallets').doc(commuterId).update({'balance': FieldValue.increment(-amount),});
  }

  //Get wallet balance
  Future<double?> getWalletBalance(String commuterId) async {
    DocumentSnapshot doc = await _db.collection('wallets').doc(commuterId).get();
    if (doc.exists) {
      return doc['balance'];
    }
    return null;
  }

  getWallet(String userId) {}
}