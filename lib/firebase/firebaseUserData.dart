
//check is user active
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:goviya_driver/models/user_model.dart';

class FirestoreUserService{

  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<dynamic> CheckIsDriverActive(String DriverId) async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection("driver_data")
          .where("uid", isEqualTo: DriverId)
          .get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception("User data not Found");
      }

      final driverData = querySnapshot.docs.first.data();
      if (driverData['status'] == "active") {
        return true;
      } else {
        return "User is disabled";
      }
    } catch (e) {
      rethrow;
    }
  }

}



//edit user details