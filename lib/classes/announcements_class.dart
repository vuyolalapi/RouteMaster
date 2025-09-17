import 'package:cloud_firestore/cloud_firestore.dart';

class Announcement {
  final String announcementText;
  final DateTime? announcementDateTime;

  Announcement({
    required this.announcementText,
    required this.announcementDateTime,
  });

  // Factory method to create an Announcement object from Firestore data
  factory Announcement.fromFirestore(Map<String, dynamic> data) {
    return Announcement(
      announcementText: data['AnnouncementText'] ?? '',
      announcementDateTime: (data['AnnouncementDateTime'] as Timestamp?)?.toDate(),
    );
  }
}