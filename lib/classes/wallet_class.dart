// class Wallet {
  
  
//   final double balance; 

//   Wallet( { required this.balance, });

//   // Convert a Firestore document to a Wallet object
//   factory Wallet.fromMap(Map<String, dynamic> map) {
//     return Wallet(
     
//       balance: map['Balance'] ?? '0.00', // Default to '0.00' if null
//     );
//   }

//   // Convert a Wallet object to a Firestore document
//   Map<String, dynamic> toMap() {
//     return {
//             'Balance': balance, 
//     };
//   }
// }
class Wallet {
  final String id;
  final double balance;
  final double highestUpload;

  Wallet( {required this.id, required this.balance, required this.highestUpload});

  // Convert a Firestore document to a Wallet object
  factory Wallet.fromMap(Map<String, dynamic> map, String id) {
    return Wallet(
      id: id,
      balance: map['balance'] ?? '0.00',
      highestUpload: map['highestUpload'] ?? '0.00'
    );
  }

  // Convert a Wallet object to a Firestore document
  Map<String, dynamic> toMap() {
    return {
      'balance': balance,
      'highestUpload': highestUpload,
    };
  }
}