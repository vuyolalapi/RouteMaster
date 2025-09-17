import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:routemaster/classes/feedback_class.dart';

class FeedbackService{
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  //Submit feedback
  Future<void> submitFeeback(Feedback feedback){
    return _db.collection('feedback').add(feedback.toMap());
  }
}