import 'package:cloud_firestore/cloud_firestore.dart';

// import '../models/user_model.dart';
// import '../models/pickup_item_model.dart';

class FirebaseDataService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<List<Map<String, dynamic>>> GetAllocatedPickupsFlattened(
    String userId,
  ) async {
    try {
      print("Function called to get Allocation");

      // Get driver allocations
      QuerySnapshot querySnapshot =
          await _db
              .collection('driver_allocation')
              .where("driverId", isEqualTo: userId)
              .get();

      List<Map<String, dynamic>> enrichedPickups = [];
      // Process each allocation document
      for (QueryDocumentSnapshot doc in querySnapshot.docs) {
        Map<String, dynamic> allocation = doc.data() as Map<String, dynamic>;
        allocation['id'] = doc.id; // Include document ID
        print(allocation);
        try {
          // Get notification details using notificationId
          String notificationId = allocation['notificationId'];
          DocumentSnapshot notificationDoc =
              await _db
                  .collection('harvest_notification')
                  .doc(notificationId)
                  .get();

          if (notificationDoc.exists) {
            Map<String, dynamic> notificationData =
                notificationDoc.data() as Map<String, dynamic>;

            // Get farmer details using farmer_id from notification
            String farmerId = notificationData['farmer_id'];
            DocumentSnapshot farmerDoc =
                await _db.collection('user_data').doc(farmerId).get();

            Map<String, dynamic> farmerData = {};
            if (farmerDoc.exists) {
              farmerData = farmerDoc.data() as Map<String, dynamic>;
            }

            // Create flattened structure with prefixes
            Map<String, dynamic> enrichedPickup = {
              // Allocation data
              'allocation_id': allocation['id'],
              'allocation_driverId': allocation['driverId'],
              'allocation_notificationId': allocation['notificationId'],
              'allocation_status': allocation['status'],

              // Notification data
              'notification_approvedAt': notificationData['approvedAt'],
              'notification_created_at': notificationData['created_at'],
              'notification_farmer_id': notificationData['farmer_id'],
              'notification_isActive': notificationData['isActive'],
              'notification_isComplete': notificationData['isComplete'],
              'notification_notes': notificationData['notes'],
              'notification_pickup_location':
                  notificationData['pickup_location'],
              'notification_price': notificationData['price'],
              'notification_products': notificationData['products'],
              'notification_referenceNumber':
                  notificationData['referenceNumber'],
              'notification_status': notificationData['status'],
              'notification_totalPrice': notificationData['totalPrice'],

              // Farmer data
              'farmer_address': farmerData['address'],
              'farmer_auth_provider': farmerData['auth_provider'],
              'farmer_contact_number': farmerData['contact_number'],
              'farmer_created_at': farmerData['created_at'],
              'farmer_district': farmerData['district'],
              'farmer_dob': farmerData['dob'],
              'farmer_email': farmerData['email'],
              'farmer_is_active': farmerData['is_active'],
              'farmer_name': farmerData['name'],
              'farmer_nic': farmerData['nic'],
              'farmer_pickup_location': farmerData['pickup_location'],
              'farmer_province': farmerData['province'],
              'farmer_uid': farmerData['uid'],
              'farmer_updated_at': farmerData['updated_at'],
            };

            enrichedPickups.add(enrichedPickup);
            print('Enriched pickup: ${allocation}');
            print('Enriched Notification pickup: ${notificationData}');
          } else {
            print('Notification document not found for ID: $notificationId');
          }
        } catch (e) {
          print('Error processing allocation ${doc.id}: $e');
        }
      }

      return enrichedPickups;
    } catch (err) {
      print('Error fetching allocated pickups: $err');
      throw err;
    }
  }
}
