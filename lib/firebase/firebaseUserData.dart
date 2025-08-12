import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:goviya_driver/models/user_model.dart';

class FirestoreUserService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<dynamic> CheckIsDriverActive(String DriverId) async {
    try {
      final querySnapshot =
          await FirebaseFirestore.instance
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

  Future<Map<String, dynamic>> GetUserDetailById(String DriverId) async {
    try {
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection("driver_data")
              .where("uid", isEqualTo: DriverId)
              .get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception("User data not Found");
      }

      final doc = querySnapshot.docs.first;
      final userData = doc.data();

      // Add the document ID to the returned data
      userData['id'] = doc.id;

      return userData;
    } catch (e) {
      rethrow;
    }
  }

  // New method to get DriverData object
  Future<DriverData> GetDriverDataById(String DriverId) async {
    try {
      final querySnapshot =
          await FirebaseFirestore.instance
              .collection("driver_data")
              .where("uid", isEqualTo: DriverId)
              .get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception("User data not Found");
      }

      final doc = querySnapshot.docs.first;
      return DriverData.fromFirestore(doc);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateUserName(String driverId, String newName) async {
    try {
      final querySnapshot =
          await _db
              .collection("driver_data")
              .where("uid", isEqualTo: driverId)
              .get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception("User data not found");
      }

      final docId = querySnapshot.docs.first.id;
      await _db.collection("driver_data").doc(docId).update({
        'name': newName,
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateUserPhone(String driverId, String newPhone) async {
    try {
      final querySnapshot =
          await _db
              .collection("driver_data")
              .where("uid", isEqualTo: driverId)
              .get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception("User data not found");
      }

      final docId = querySnapshot.docs.first.id;
      await _db.collection("driver_data").doc(docId).update({
        'phone': newPhone,
        'updated_at': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateUserPassword(
    String currentPassword,
    String newPassword,
  ) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        throw Exception("No user is currently signed in");
      }

      // Re-authenticate user before changing password
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
    } catch (e) {
      if (e is FirebaseAuthException) {
        switch (e.code) {
          case 'wrong-password':
            throw Exception("Current password is incorrect");
          case 'weak-password':
            throw Exception("New password is too weak");
          case 'requires-recent-login':
            throw Exception("Please log in again before changing password");
          default:
            throw Exception("Failed to update password: ${e.message}");
        }
      }
      rethrow;
    }
  }

  // Update multiple fields at once
  Future<void> updateUserDetails(
    String driverId, {
    String? name,
    String? phone,
  }) async {
    try {
      final querySnapshot =
          await _db
              .collection("driver_data")
              .where("uid", isEqualTo: driverId)
              .get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception("User data not found");
      }

      final docId = querySnapshot.docs.first.id;
      final updateData = <String, dynamic>{
        'updated_at': FieldValue.serverTimestamp(),
      };

      if (name != null && name.isNotEmpty) {
        updateData['name'] = name;
      }
      if (phone != null && phone.isNotEmpty) {
        updateData['phone'] = phone;
      }

      if (updateData.length > 1) {
        // More than just the timestamp
        await _db.collection("driver_data").doc(docId).update(updateData);
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> saveFCMToken(String driverId, String FMCtoken) async {
    try {
      print("Call function to save FCM Token");
      final querySnapshot =
          await _db
              .collection("driver_data")
              .where("uid", isEqualTo: driverId)
              .get();

      if (querySnapshot.docs.isEmpty) {
        throw Exception("User data not found");
      }
      print("FCM token : ${FMCtoken}");
      final docId = querySnapshot.docs.first.id;
      final updateData = <String, dynamic>{'FCM_token': FMCtoken};

      await _db.collection("driver_data").doc(docId).update(updateData);

      print("FCM token saved successfully");
    } catch (e) {
      rethrow;
    }
  }

  // Get current user ID
  String? getCurrentUserId() {
    return _auth.currentUser?.uid;
  }

  // Validate phone number format
  bool isValidPhoneNumber(String phone) {
    // Basic validation - adjust regex based on your requirements
    final phoneRegex = RegExp(r'^\+?[\d\s\-\(\)]{10,15}$');
    return phoneRegex.hasMatch(phone);
  }

  // Validate name
  bool isValidName(String name) {
    return name.trim().length >= 2 && name.trim().length <= 50;
  }

  // Validate password strength
  bool isValidPassword(String password) {
    // At least 8 characters, contains letters and numbers
    final passwordRegex = RegExp(
      r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d@$!%*#?&]{8,}$',
    );
    return passwordRegex.hasMatch(password);
  }
}
