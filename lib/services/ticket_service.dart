import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';

class TicketService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _logger = Logger();

  // Fetch purchased tickets for a specific commuter (user)
  Future<List<Map<String, dynamic>>> getPurchasedTickets(
      String commuterID) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('tickets')
          .where('commuterID', isEqualTo: commuterID)
          .get();

      // Transform snapshot data to a list of ticket maps
      return snapshot.docs
          .map((doc) => doc.data() as Map<String, dynamic>)
          .toList();
    } catch (e) {
      _logger.e("Error fetching tickets: $e");
      return [];
    }
  }

  Future<void> createTicket(
      String commuterID, String scheduleID, double price) async {
    CollectionReference tickets =
        FirebaseFirestore.instance.collection('tickets');

    try {
      await tickets.add({
        'CommuterID': FirebaseFirestore.instance.doc('commuters/$commuterID'),
        'ScheduleID': FirebaseFirestore.instance.doc('schedules/$scheduleID'),
        'Price': price,
      });
      _logger.e("Ticket created successfully!");
    } catch (e) {
      _logger.e("Error creating ticket: $e");
    }
  }
}
