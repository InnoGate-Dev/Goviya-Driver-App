import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection reference
  CollectionReference get driverCollection => _firestore.collection('driver_data');

  // 2. RETRIEVE SINGLE DRIVER BY DOCUMENT ID
  Future<DriverData?> getDriverById(String documentId) async {
    try {
      DocumentSnapshot doc = await driverCollection.doc(documentId).get();
      if (doc.exists) {
        return DriverData.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to retrieve driver: $e');
    }
  }

}