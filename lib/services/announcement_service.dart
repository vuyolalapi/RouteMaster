// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:logger/logger.dart';
// import 'package:routemaster/classes/announcements_class.dart';

// class AnnouncementService {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
// final Logger _logger = Logger();
//   Future<List<Announcement>> getAnnouncements() async {
//     try {
//       QuerySnapshot snapshot = await _firestore.collection('announcements').get();
//       List<Announcement> announcements = snapshot.docs.map((doc) {
//         return Announcement.fromFirestore(doc.data() as Map<String, dynamic>);
//       }).toList();
//       return announcements;
//     } catch (e) {
//       _logger.e('Error fetching announcements: $e');
//       return [];
//     }
//   }
// }
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import 'package:routemaster/classes/announcements_class.dart';

class AnnouncementService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Logger _logger = Logger();

  Future<List<Announcement>> getAnnouncements() async {
    try {
      QuerySnapshot snapshot = await _firestore.collection('announcements').get();
      List<Announcement> announcements = snapshot.docs.map((doc) {
        return Announcement.fromFirestore(doc.data() as Map<String, dynamic>);
      }).toList();
      return announcements;
    } catch (e) {
      _logger.e('Error fetching announcements: $e');
      return [];
    }
  }
}
