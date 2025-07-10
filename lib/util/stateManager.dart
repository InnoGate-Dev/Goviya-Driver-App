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
}
