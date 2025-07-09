import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:developer' as developer;

class StateManager {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Available status states
  static const String statusOnTheWay = 'on_the_way';
  static const String statusPickup = 'pickup';
  static const String statusDelivered = 'delivered';
  static const String statusCancelled = 'cancelled';

  Future<bool> updateToOnTheWayHarvestNotification(
    String notificationId,
  ) async {
    if (notificationId.isEmpty) {
      developer.log('Error: notificationId cannot be empty', level: 1000);
      return false;
    }

    try {
      developer.log('Updating harvest notification state to on the way');

      // Check if document exists first
      final docSnapshot =
          await _db
              .collection("harvest_notification")
              .doc(notificationId)
              .get();

      if (!docSnapshot.exists) {
        developer.log(
          'Error: Harvest notification document not found',
          level: 1000,
        );
        return false;
      }

      await _db.collection("harvest_notification").doc(notificationId).update({
        "status": statusOnTheWay,
        "updated_at": FieldValue.serverTimestamp(),
      });

      developer.log('Successfully updated harvest notification to on_the_way');
      return true;
    } catch (e) {
      developer.log('Error updating harvest notification: $e', level: 1000);
      return false;
    }
  }

  Future<bool> updateToOnTheWayDriverAllocation(String allocationId) async {
    if (allocationId.isEmpty) {
      developer.log('Error: allocationId cannot be empty', level: 1000);
      return false;
    }

    try {
      developer.log('Updating driver allocation state to on the way');

      // Check if document exists first
      final docSnapshot =
          await _db.collection("driver_allocation").doc(allocationId).get();

      if (!docSnapshot.exists) {
        developer.log(
          'Error: Driver allocation document not found',
          level: 1000,
        );
        return false;
      }

      await _db.collection("driver_allocation").doc(allocationId).update({
        "status": statusOnTheWay,
        "updated_at": FieldValue.serverTimestamp(),
      });

      developer.log('Successfully updated driver allocation to on_the_way');
      return true;
    } catch (e) {
      developer.log('Error updating driver allocation: $e', level: 1000);
      return false;
    }
  }

  Future<bool> updateToPickupDriverAllocation(String allocationId) async {
    if (allocationId.isEmpty) {
      developer.log('Error: allocationId cannot be empty', level: 1000);
      return false;
    }

    try {
      developer.log('Updating driver allocation state to pickup');

      // Check if document exists first
      final docSnapshot =
          await _db.collection("driver_allocation").doc(allocationId).get();

      if (!docSnapshot.exists) {
        developer.log(
          'Error: Driver allocation document not found',
          level: 1000,
        );
        return false;
      }

      await _db.collection("driver_allocation").doc(allocationId).update({
        "status": statusPickup,
        "updated_at": FieldValue.serverTimestamp(),
      });

      developer.log('Successfully updated driver allocation to pickup');
      return true;
    } catch (e) {
      developer.log('Error updating driver allocation: $e', level: 1000);
      return false;
    }
  }

  Future<bool> updateToPickupHarvestNotification(String notificationId) async {
    if (notificationId.isEmpty) {
      developer.log('Error: notificationId cannot be empty', level: 1000);
      return false;
    }

    try {
      developer.log('Updating harvest notification state to pickup');

      // Check if document exists first
      final docSnapshot =
          await _db
              .collection("harvest_notification")
              .doc(notificationId)
              .get();

      if (!docSnapshot.exists) {
        developer.log(
          'Error: Harvest notification document not found',
          level: 1000,
        );
        return false;
      }

      await _db.collection("harvest_notification").doc(notificationId).update({
        "status": statusPickup,
        "updated_at": FieldValue.serverTimestamp(),
      });

      developer.log('Successfully updated harvest notification to pickup');
      return true;
    } catch (e) {
      developer.log('Error updating harvest notification: $e', level: 1000);
      return false;
    }
  }

  Future<bool> updateToDeliveredDriverAllocation(String allocationId) async {
    if (allocationId.isEmpty) {
      developer.log('Error: allocationId cannot be empty', level: 1000);
      return false;
    }

    try {
      developer.log('Updating driver allocation state to delivered');

      // Check if document exists first
      final docSnapshot =
          await _db.collection("driver_allocation").doc(allocationId).get();

      if (!docSnapshot.exists) {
        developer.log(
          'Error: Driver allocation document not found',
          level: 1000,
        );
        return false;
      }

      await _db.collection("driver_allocation").doc(allocationId).update({
        "status": statusDelivered,
        "delivered_at": FieldValue.serverTimestamp(),
        "updated_at": FieldValue.serverTimestamp(),
      });

      developer.log('Successfully updated driver allocation to delivered');
      return true;
    } catch (e) {
      developer.log('Error updating driver allocation: $e', level: 1000);
      return false;
    }
  }

  Future<bool> updateToDeliveredHarvestNotification(
    String notificationId,
  ) async {
    if (notificationId.isEmpty) {
      developer.log('Error: notificationId cannot be empty', level: 1000);
      return false;
    }

    try {
      developer.log('Updating harvest notification state to delivered');

      // Check if document exists first
      final docSnapshot =
          await _db
              .collection("harvest_notification")
              .doc(notificationId)
              .get();

      if (!docSnapshot.exists) {
        developer.log(
          'Error: Harvest notification document not found',
          level: 1000,
        );
        return false;
      }

      await _db.collection("harvest_notification").doc(notificationId).update({
        "status": statusDelivered,
        "delivered_at": FieldValue.serverTimestamp(),
        "updated_at": FieldValue.serverTimestamp(),
      });

      developer.log('Successfully updated harvest notification to delivered');
      return true;
    } catch (e) {
      developer.log('Error updating harvest notification: $e', level: 1000);
      return false;
    }
  }

  Future<bool> updateToCancelledDriverAllocation(String allocationId) async {
    if (allocationId.isEmpty) {
      developer.log('Error: allocationId cannot be empty', level: 1000);
      return false;
    }

    try {
      developer.log('Updating driver allocation state to cancelled');

      // Check if document exists first
      final docSnapshot =
          await _db.collection("driver_allocation").doc(allocationId).get();

      if (!docSnapshot.exists) {
        developer.log(
          'Error: Driver allocation document not found',
          level: 1000,
        );
        return false;
      }

      await _db.collection("driver_allocation").doc(allocationId).update({
        "status": statusCancelled,
        "cancelled_at": FieldValue.serverTimestamp(),
        "updated_at": FieldValue.serverTimestamp(),
      });

      developer.log('Successfully updated driver allocation to cancelled');
      return true;
    } catch (e) {
      developer.log('Error updating driver allocation: $e', level: 1000);
      return false;
    }
  }

  Future<bool> updateToCancelledHarvestNotification(
    String notificationId,
  ) async {
    if (notificationId.isEmpty) {
      developer.log('Error: notificationId cannot be empty', level: 1000);
      return false;
    }

    try {
      developer.log('Updating harvest notification state to cancelled');

      // Check if document exists first
      final docSnapshot =
          await _db
              .collection("harvest_notification")
              .doc(notificationId)
              .get();

      if (!docSnapshot.exists) {
        developer.log(
          'Error: Harvest notification document not found',
          level: 1000,
        );
        return false;
      }

      await _db.collection("harvest_notification").doc(notificationId).update({
        "status": statusCancelled,
        "cancelled_at": FieldValue.serverTimestamp(),
        "updated_at": FieldValue.serverTimestamp(),
      });

      developer.log('Successfully updated harvest notification to cancelled');
      return true;
    } catch (e) {
      developer.log('Error updating harvest notification: $e', level: 1000);
      return false;
    }
  }

  Future<Map<String, dynamic>?> getDocumentStatus(
    String collection,
    String documentId,
  ) async {
    if (documentId.isEmpty || collection.isEmpty) {
      developer.log(
        'Error: collection and documentId cannot be empty',
        level: 1000,
      );
      return null;
    }

    try {
      final docSnapshot =
          await _db.collection(collection).doc(documentId).get();

      if (!docSnapshot.exists) {
        developer.log('Error: Document not found in $collection', level: 1000);
        return null;
      }

      return docSnapshot.data();
    } catch (e) {
      developer.log('Error getting document status: $e', level: 1000);
      return null;
    }
  }
}
