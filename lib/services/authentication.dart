import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Register new user
  Future<User?> registerUser(String email, String password, String username, String contactNr) async {
    try {
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      User? user = userCredential.user;

      if (user != null) {
        // Save user info in Firestore
        await _db.collection('commuters').doc(user.uid).set({
          'username': username,
          'email': email,
          'contactNr': contactNr,
          'userId': user.uid,
        });
      }
      return user;
    } catch (e) {
      rethrow;
    }
  }

  //Login User
  Future<User?> loginUser(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return userCredential.user;
    } catch (e) {
      rethrow;
    }
  }
  
}
