import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class FireNotificationService {
  final FirebaseFirestore _firestore;

  FireNotificationService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  /// Adds a notification to Firestore and returns the document ID.
  Future<String> addNotification(Map<String, dynamic> notificationData) async {
    try {
      if (kDebugMode) {
        print('Attempting to add notification with data: $notificationData');
      }

      if (notificationData['driver_id'] == null ||
          notificationData['title'] == null ||
          notificationData['body'] == null ||
          (notificationData['title'] is! String ||
              (notificationData['title'] as String).isEmpty) ||
          (notificationData['body'] is! String ||
              (notificationData['body'] as String).isEmpty)) {
        final errorMessage =
            'Required fields (driver_id, title, body) are missing or empty or of incorrect type. Data received: $notificationData';
        if (kDebugMode) {
          print('Validation Error: $errorMessage');
        }
        throw ArgumentError(errorMessage);
      }

      if (notificationData['timestamp'] == null) {
        notificationData['timestamp'] = FieldValue.serverTimestamp();
        if (kDebugMode) {
          print('Timestamp added: ${notificationData['timestamp']}');
        }
      }

      notificationData['isRead'] ??= false;

      if (kDebugMode) {
        print('Final notification data before adding: $notificationData');
      }

      final docRef = await _firestore
          .collection('driver_notification')
          .add(notificationData);

      if (kDebugMode) {
        print('Notification successfully added with ID: ${docRef.id}');
      }

      return docRef.id;
    } on FirebaseException catch (e) {
      if (kDebugMode) {
        print(
          'Firebase Exception during addNotification: ${e.code} - ${e.message}',
        );
      }
      throw Exception(
        'Failed to add notification (Firebase Error): ${e.message}',
      );
    } catch (e) {
      if (kDebugMode) {
        print('Unexpected error while adding notification: $e');
      }
      throw Exception('Unexpected error while adding notification: $e');
    }
  }

  /// Retrieves a stream of notifications for a specific driver.
  /// Option 1: Without orderBy (avoids index requirement)
  Stream<QuerySnapshot> getNotificationsForDriver(String driverId) {
    if (driverId.isEmpty) {
      throw ArgumentError('driverId cannot be empty');
    }

    return _firestore
        .collection('driver_notification')
        .where('driver_id', isEqualTo: driverId)
        .snapshots();
  }

  /// Option 2: Get notifications with client-side sorting
  Stream<List<QueryDocumentSnapshot>> getNotificationsForDriverSorted(
    String driverId,
  ) {
    if (driverId.isEmpty) {
      throw ArgumentError('driverId cannot be empty');
    }

    return _firestore
        .collection('driver_notification')
        .where('driver_id', isEqualTo: driverId)
        .snapshots()
        .map((snapshot) {
          final docs = snapshot.docs;
          // Sort on client side by timestamp (descending)
          docs.sort((a, b) {
            final aTimestamp = a.data()['timestamp'] as Timestamp?;
            final bTimestamp = b.data()['timestamp'] as Timestamp?;

            if (aTimestamp == null && bTimestamp == null) return 0;
            if (aTimestamp == null) return 1;
            if (bTimestamp == null) return -1;

            return bTimestamp.compareTo(aTimestamp);
          });
          return docs;
        });
  }

  /// Option 3: Get notifications with server-side sorting (requires index)
  Stream<QuerySnapshot> getNotificationsForDriverWithIndex(String driverId) {
    if (driverId.isEmpty) {
      throw ArgumentError('driverId cannot be empty');
    }

    return _firestore
        .collection('driver_notification')
        .where('driver_id', isEqualTo: driverId)
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  /// Marks a notification as read.
  Future<void> markNotificationAsRead(String notificationId) async {
    try {
      final docRef = _firestore
          .collection('driver_notification')
          .doc(notificationId);

      final doc = await docRef.get();
      if (!doc.exists) {
        throw Exception('Notification with ID $notificationId does not exist');
      }

      await docRef.update({'isRead': true});
    } on FirebaseException catch (e) {
      throw Exception('Failed to mark notification as read: ${e.message}');
    } catch (e) {
      throw Exception(
        'Unexpected error while marking notification as read: $e',
      );
    }
  }

  /// Get unread notification count
  Future<int> getUnreadNotificationCount(String driverId) async {
    try {
      final querySnapshot =
          await _firestore
              .collection('driver_notification')
              .where('driver_id', isEqualTo: driverId)
              .where('isRead', isEqualTo: false)
              .get();

      return querySnapshot.docs.length;
    } catch (e) {
      print('Error getting unread notification count: $e');
      return 0;
    }
  }

  /// Get notifications with pagination (requires index for orderBy)
  Future<QuerySnapshot> getNotificationsPage({
    required String driverId,
    DocumentSnapshot? lastDocument,
    int limit = 20,
  }) async {
    Query query = _firestore
        .collection('driver_notification')
        .where('driver_id', isEqualTo: driverId)
        .orderBy('timestamp', descending: true)
        .limit(limit);

    if (lastDocument != null) {
      query = query.startAfterDocument(lastDocument);
    }

    return await query.get();
  }
}
