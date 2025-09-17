import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:routemaster/classes/commuter_class.dart';

class CommuterService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  //Register new commuter
  Future<void> registerCommuter(Commuter commuter) {
    return _db.collection('commuters').doc(commuter.id).set(commuter.toMap());
  }

  //Update commuter info
  Future<void> updateCommuter(Commuter commuter) {
    return _db
        .collection('commuters')
        .doc(commuter.id)
        .update(commuter.toMap());
  }

  //Get commuter info
  Future<Commuter?> getCommuterInfo(String commuterId) async {
    DocumentSnapshot doc =
        await _db.collection('commuters').doc(commuterId).get();
    if (doc.exists) {
      return Commuter.fromMap(doc.data() as Map<String, dynamic>);
    } else {
      return null;
    }
  }
}
