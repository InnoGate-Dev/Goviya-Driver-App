import 'package:goviya_driver/util/stateManager.dart';
import 'dart:developer' as developer;

class ManagePickupState {
  final StateManager _stateManager = StateManager();

  Future<bool> onTheWayToPickup(
    String notificationId,
    String allocationId,
  ) async {
    // Input validation
    if (notificationId.isEmpty) {
      developer.log('Error: notificationId cannot be empty', level: 1000);
      return false;
    }

    if (allocationId.isEmpty) {
      developer.log('Error: allocationId cannot be empty', level: 1000);
      return false;
    }

    try {
      developer.log('Starting onTheWayToPickup process');

      // Update harvest notification first
      final harvestNotificationResult = await _stateManager
          .updateToOnTheWayHarvestNotification(notificationId);

      if (!harvestNotificationResult) {
        developer.log(
          'Failed to update harvest notification to on_the_way',
          level: 1000,
        );
        return false;
      }

      // Update driver allocation
      final driverAllocationResult = await _stateManager
          .updateToOnTheWayDriverAllocation(allocationId);

      if (!driverAllocationResult) {
        developer.log(
          'Failed to update driver allocation to on_the_way',
          level: 1000,
        );
        // Consider rollback strategy here if needed
        return false;
      }

      developer.log('Successfully completed onTheWayToPickup process');
      return true;
    } catch (e) {
      developer.log('Error in onTheWayToPickup: $e', level: 1000);
      return false;
    }
  }

  Future<bool> pickUpHarvest(String notificationId, String allocationId) async {
    // Input validation
    if (notificationId.isEmpty) {
      developer.log('Error: notificationId cannot be empty', level: 1000);
      return false;
    }

    if (allocationId.isEmpty) {
      developer.log('Error: allocationId cannot be empty', level: 1000);
      return false;
    }

    try {
      developer.log('Starting pickUpHarvest process');

      // Update harvest notification first
      final harvestNotificationResult = await _stateManager
          .updateToPickupHarvestNotification(notificationId);

      if (!harvestNotificationResult) {
        developer.log(
          'Failed to update harvest notification to pickup',
          level: 1000,
        );
        return false;
      }

      // Update driver allocation
      final driverAllocationResult = await _stateManager
          .updateToPickupDriverAllocation(allocationId);

      if (!driverAllocationResult) {
        developer.log(
          'Failed to update driver allocation to pickup',
          level: 1000,
        );
        // Consider rollback strategy here if needed
        return false;
      }

      developer.log('Successfully completed pickUpHarvest process');
      return true;
    } catch (e) {
      developer.log('Error in pickUpHarvest: $e', level: 1000);
      return false;
    }
  }
}
