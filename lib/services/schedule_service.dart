import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:logger/logger.dart';
import 'package:routemaster/classes/schedule_class.dart';

class ScheduleService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final _logger = Logger();

  Future<List<String>> getUniqueFromAreas() async {
    QuerySnapshot querySnapshot = await _db.collection('schedules').get();
    return querySnapshot.docs
        .map((doc) => doc['FromArea'] as String)
        .toSet()
        .toList();
  }

  Future<List<String>> getUniqueToAreas() async {
    QuerySnapshot querySnapshot = await _db.collection('schedules').get();
    return querySnapshot.docs
        .map((doc) => doc['ToArea'] as String)
        .toSet()
        .toList();
  }

  Future<List<String>> getUniqueDays() async {
    QuerySnapshot querySnapshot = await _db.collection('schedules').get();
    return querySnapshot.docs
        .map((doc) => doc['Day'] as String)
        .toSet()
        .toList();
  }

  // Future<List<Schedule>> getSchedules(
  //     String fromArea, String toArea, String day) async {
  //   try {
  //     QuerySnapshot querySnapshot = await _db
  //         .collection('schedules')
  //         .where('FromArea', isEqualTo: fromArea)
  //         .where('ToArea', isEqualTo: toArea)
  //         .where('Day', isEqualTo: day)
  //         .get();

  //     if (querySnapshot.docs.isEmpty) {
  //       _logger.e('No schedules found for selected criteria.');
  //       return [];
  //     }

  //     return querySnapshot.docs
  //         .map((doc) => Schedule.fromMap(doc.data() as Map<String, dynamic>, doc.id))
  //         .toList();
  //   } catch (e) {
  //     throw Exception('Error fetching schedules: $e');
  //   }
  // }
  Future<List<Schedule>> getSchedules(
    String fromArea, String toArea, String day) async {
  _logger.i('Querying schedules with: FromArea=$fromArea, ToArea=$toArea, Day=$day');
  
  try {
    QuerySnapshot querySnapshot = await _db
        .collection('schedules')
        .where('FromArea', isEqualTo: fromArea)
        .where('ToArea', isEqualTo: toArea)
        .where('Day', isEqualTo: day)
        .get();

    if (querySnapshot.docs.isEmpty) {
      _logger.e('No schedules found for selected criteria.');
      return [];
    }

    return querySnapshot.docs
        .map((doc) => Schedule.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  } catch (e) {
    throw Exception('Error fetching schedules: $e');
  }
}

}

